import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_shell.dart';
import '../../authentication/application/auth_state.dart';
import '../../onboarding/data/onboarding_providers.dart';
import '../../onboarding/domain/onboarding_application.dart';
import '../../../l10n/l10n.dart';
import '../data/assistant_repository.dart';
import 'chat_bubble.dart';

/// Sakhi: quick answers to common questions, plus a way to reach the
/// Surgam Capital team (callback or advisor chat).
class SakhiScreen extends ConsumerStatefulWidget {
  const SakhiScreen({super.key});

  @override
  ConsumerState<SakhiScreen> createState() => _SakhiScreenState();
}

class _SakhiScreenState extends ConsumerState<SakhiScreen> {
  /// Quick questions: translated label, and the topic sent to Sakhi.
  List<(String, String)> _quickQuestions(AppLocalizations l10n) => [
    (l10n.sakhiAskKyc, 'KYC status'),
    (l10n.sakhiAskSip, 'How do I start a SIP?'),
    (l10n.sakhiAskPause, 'Pause or stop a SIP'),
    (l10n.sakhiAskRedeem, 'Redeem my money'),
    (l10n.sakhiAskNav, 'NAV cut-off time'),
    (l10n.sakhiAskTax, 'Tax statement'),
    (l10n.sakhiAskCharges, 'Charges'),
  ];

  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <SakhiMessage>[];
  bool _typing = false;

  /// A callback or advisor request is in flight.
  bool _contacting = false;

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _add(SakhiMessage message) {
    if (!mounted) return;
    setState(() => _messages.add(message));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final duration = AppMotion.of(context, AppMotion.medium);
      if (duration == Duration.zero) {
        _scroll.jumpTo(_scroll.position.maxScrollExtent);
      } else {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: duration,
          curve: AppMotion.easeOut,
        );
      }
    });
  }

  /// Shows [question]; sends [topic] (the English quick-question topic)
  /// when given, else the question itself.
  Future<void> _ask(String question, {String? topic}) async {
    final text = question.trim();
    if (text.isEmpty || _typing) return;
    _input.clear();
    _add(SakhiMessage(text: text, fromUser: true));
    setState(() => _typing = true);
    try {
      _add(
        await ref
            .read(assistantRepositoryProvider)
            .reply(
              topic ?? text,
              kycStatus: await _kycLine(),
              language: ref.read(localeProvider).languageCode,
            ),
      );
    } catch (error) {
      _add(
        SakhiMessage(
          text: friendlyError(
            error,
            "Sakhi couldn't answer just now. Please try again.",
          ),
          fromUser: false,
          offerTeam: true,
        ),
      );
    } finally {
      if (mounted) setState(() => _typing = false);
    }
  }

  /// "Your KYC: …" for signed-in investors, so answers can be specific.
  Future<String?> _kycLine() async {
    if (!ref.read(authenticatedProvider)) {
      return 'Sign in to see your KYC status.';
    }
    try {
      final application = await ref.read(kycApplicationProvider.future);
      final status = switch (application.status) {
        KycStatus.notStarted => 'not started yet',
        KycStatus.underReview => 'under review',
        KycStatus.completed => 'complete',
        KycStatus.rejected => 'needs attention',
        _ => 'in progress',
      };
      return 'Your KYC is $status.';
    } catch (_) {
      return null;
    }
  }

  Future<void> _requestCallback() async {
    if (_contacting) return;
    setState(() => _contacting = true);
    try {
      final signedIn = ref.read(authenticatedProvider);
      final booking = await showModalBottomSheet<(String, String, String?)>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        sheetAnimationStyle: const AnimationStyle(
          duration: AppMotion.sheetIn,
          reverseDuration: AppMotion.sheetOut,
          curve: AppMotion.easeOut,
          reverseCurve: AppMotion.exit,
        ),
        builder: (_) => _CallbackSheet(
          askMobile: !signedIn,
          slots: callbackSlots(DateTime.now()),
        ),
      );
      if (booking == null || !mounted) return;
      final (topic, slot, mobile) = booking;
      _add(SakhiMessage(text: 'Request a callback: $topic', fromUser: true));
      final reference = await ref
          .read(assistantRepositoryProvider)
          .requestCallback(topic: topic, slot: slot, mobile: mobile);
      _add(
        SakhiMessage(
          fromUser: false,
          text:
              'Booked. The Surgam Capital team will call you on $slot about '
              '“$topic”. Reference: $reference.',
        ),
      );
    } catch (error) {
      _add(
        SakhiMessage(
          text: friendlyError(
            error,
            "We couldn't book the callback. Please try again.",
          ),
          fromUser: false,
        ),
      );
    } finally {
      if (mounted) setState(() => _contacting = false);
    }
  }

  Future<void> _chatWithAdvisor() async {
    if (_contacting) return;
    setState(() => _contacting = true);
    final lastQuestion = _messages.lastWhere(
      (message) => message.fromUser,
      orElse: () => const SakhiMessage(text: '', fromUser: true),
    );
    _add(const SakhiMessage(text: 'Chat with my advisor', fromUser: true));
    try {
      final advisor = await ref
          .read(assistantRepositoryProvider)
          .connectAdvisor(lastQuestion.text);
      _add(
        SakhiMessage(
          fromUser: false,
          // TODO(owner): confirm advisor reply hours before release.
          text:
              'I’ve passed this chat to $advisor. Our team will get back to '
              'you on your registered mobile number, usually within 2 working '
              'hours (Mon–Sat, 9 AM–6 PM).',
        ),
      );
    } catch (error) {
      _add(
        SakhiMessage(
          text: friendlyError(
            error,
            "We couldn't reach your advisor. Please try again.",
          ),
          fromUser: false,
        ),
      );
    } finally {
      if (mounted) setState(() => _contacting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final intro = SakhiMessage(
      fromUser: false,
      offerTeam: true,
      text: context.l10n.sakhiIntro,
    );
    final all = [intro, ..._messages];
    // Team buttons only under the latest reply that offers them.
    final teamIndex = all.lastIndexWhere((message) => message.offerTeam);
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const _SakhiAvatar(size: 32),
            const SizedBox(width: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.sakhiName),
                  Text(
                    context.l10n.sakhiSubtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: AppAdaptiveBody(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.all(16),
                children: [
                  for (final (index, message) in all.indexed)
                    _Appear(
                      key: ObjectKey(message),
                      // The intro is already there when the screen opens.
                      animate: index > 0,
                      child: _bubble(message, showTeam: index == teamIndex),
                    ),
                  if (_typing)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Row(
                        children: [
                          const _SakhiAvatar(size: 24),
                          const SizedBox(width: 8),
                          _TypingDots(label: context.l10n.sakhiTyping),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 4,
                ),
                children: [
                  for (final (label, topic) in _quickQuestions(
                    context.l10n,
                  )) ...[
                    ActionChip(
                      label: Text(label),
                      backgroundColor: Colors.transparent,
                      side: BorderSide(color: AppColors.border),
                      shape: const StadiumBorder(),
                      onPressed: _typing
                          ? null
                          : () => _ask(label, topic: topic),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const ValueKey('sakhi-input'),
                        controller: _input,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _ask,
                        decoration: InputDecoration(
                          hintText: context.l10n.sakhiHint,
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('sakhi-send'),
                      tooltip: 'Send',
                      onPressed: _typing ? null : () => _ask(_input.text),
                      icon: Icon(
                        Icons.send_rounded,
                        color: _typing ? null : AppColors.blue,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                context.l10n.sakhiDisclaimer,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bubble(SakhiMessage message, {required bool showTeam}) {
    final user = message.fromUser;
    const round = Radius.circular(16);
    const tail = Radius.circular(4);
    final bubble = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: user ? AppColors.blue : AppColors.surfaceRaised,
        borderRadius: BorderRadius.only(
          topLeft: round,
          topRight: round,
          bottomLeft: user ? round : tail,
          bottomRight: user ? tail : round,
        ),
      ),
      child: Text(
        message.text,
        style: TextStyle(color: user ? AppColors.onBlue : null),
      ),
    );
    final hasButtons =
        message.actions.isNotEmpty || (message.offerTeam && showTeam);
    final content = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 320),
      child: Column(
        crossAxisAlignment: user
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          bubble,
          if (hasButtons)
            Wrap(
              spacing: 4,
              children: [
                for (final action in message.actions)
                  TextButton(
                    onPressed: () => context.push(action.route),
                    child: Text(action.label),
                  ),
                if (message.offerTeam && showTeam) ...[
                  TextButton.icon(
                    key: const ValueKey('sakhi-callback'),
                    onPressed: _contacting ? null : _requestCallback,
                    icon: const Icon(Icons.call_outlined, size: 18),
                    label: Text(context.l10n.sakhiCallback),
                  ),
                  TextButton.icon(
                    key: const ValueKey('sakhi-advisor'),
                    onPressed: _contacting ? null : _chatWithAdvisor,
                    icon: const Icon(Icons.forum_outlined, size: 18),
                    label: Text(context.l10n.sakhiAdvisor),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: user
          ? Align(alignment: Alignment.centerRight, child: content)
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: _SakhiAvatar(size: 24),
                ),
                const SizedBox(width: 8),
                Flexible(child: content),
              ],
            ),
    );
  }
}

/// Callback slots in business hours, starting from [now]: today's slot is
/// skipped after 3 PM, and Sundays are skipped. Labels read
/// "Mon 15 Dec, 10 AM–12 PM".
// TODO(owner): confirm the callback hours (10 AM–12 PM and 4–6 PM, Mon–Sat).
List<String> callbackSlots(DateTime now, {int count = 3}) {
  const windows = [(10, '10 AM–12 PM'), (16, '4–6 PM')];
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final slots = <String>[];
  for (var offset = 0; slots.length < count && offset < 14; offset++) {
    final day = DateTime(now.year, now.month, now.day + offset);
    if (day.weekday == DateTime.sunday) continue;
    for (final (startHour, label) in windows) {
      if (offset == 0 && (now.hour >= 15 || now.hour >= startHour - 1)) {
        continue;
      }
      if (slots.length == count) break;
      slots.add(
        '${weekdays[day.weekday - 1]} ${day.day} ${months[day.month - 1]}, '
        '$label',
      );
    }
  }
  return slots;
}

/// Sakhi's small saffron avatar.
class _SakhiAvatar extends StatelessWidget {
  const _SakhiAvatar({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppColors.assistantGradient,
        ),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.chat_bubble_outline_rounded,
        color: AppColors.onAssistant,
        size: size * .53,
      ),
    ),
  );
}

/// Fades a new bubble in and lifts it 8 px; a short fade when motion is
/// reduced.
class _Appear extends StatelessWidget {
  const _Appear({super.key, required this.animate, required this.child});

  final bool animate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!animate) return child;
    final reduced = AppMotion.reduced(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.fadeOf(context, const Duration(milliseconds: 200)),
      curve: AppMotion.easeOut,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, reduced ? 0 : 8 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// Three dots that pulse in turn while Sakhi is typing; still dots when
/// motion is reduced.
class _TypingDots extends StatefulWidget {
  const _TypingDots({required this.label});

  final String label;

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.label,
    liveRegion: true,
    child: ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceRaised,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var dot = 0; dot < 3; dot++) ...[
                if (dot > 0) const SizedBox(width: 4),
                Opacity(
                  opacity: _opacity(dot),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: AppColors.secondaryText,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );

  double _opacity(int dot) {
    if (!_controller.isAnimating) return .6;
    final phase = (_controller.value - dot / 3) % 1;
    return .3 + .7 * (phase < .5 ? phase * 2 : (1 - phase) * 2);
  }
}

/// Topic, time slot and (when signed out) mobile number for a callback.
class _CallbackSheet extends StatefulWidget {
  const _CallbackSheet({required this.askMobile, required this.slots});

  final bool askMobile;
  final List<String> slots;

  @override
  State<_CallbackSheet> createState() => _CallbackSheetState();
}

class _CallbackSheetState extends State<_CallbackSheet> {
  static const _topics = [
    'Start investing',
    'My portfolio',
    'KYC help',
    'Something else',
  ];

  final _mobile = TextEditingController();
  String _topic = _topics.first;
  late String _slot = widget.slots.first;
  String? _error;

  @override
  void dispose() {
    _mobile.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      16,
      0,
      16,
      16 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.callbackTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.callbackAbout,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final topic in _topics)
              AppPillTab(
                label: topic,
                selected: topic == _topic,
                onTap: () => setState(() => _topic = topic),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          context.l10n.callbackWhen,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final slot in widget.slots)
              AppPillTab(
                label: slot,
                selected: slot == _slot,
                onTap: () => setState(() => _slot = slot),
              ),
          ],
        ),
        if (widget.askMobile) ...[
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('callback-mobile'),
            controller: _mobile,
            keyboardType: TextInputType.phone,
            autofillHints: const [AutofillHints.telephoneNumberNational],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            decoration: InputDecoration(
              labelText: context.l10n.mobileNumber,
              prefixText: '+91 ',
              errorText: _error,
            ),
          ),
        ],
        const SizedBox(height: 16),
        ElevatedButton(
          key: const ValueKey('callback-confirm'),
          onPressed: () {
            if (widget.askMobile) {
              final error = Validators.indianMobile(_mobile.text);
              if (error != null) return setState(() => _error = error);
            }
            Navigator.pop(context, (
              _topic,
              _slot,
              widget.askMobile ? '+91${_mobile.text}' : null,
            ));
          },
          child: Text(context.l10n.callbackBook),
        ),
      ],
    ),
  );
}
