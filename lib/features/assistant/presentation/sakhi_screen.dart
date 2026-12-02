import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_shell.dart';
import '../../authentication/application/auth_state.dart';
import '../../onboarding/data/onboarding_providers.dart';
import '../../onboarding/domain/onboarding_application.dart';
import '../../../l10n/l10n.dart';
import '../data/assistant_repository.dart';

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

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _add(SakhiMessage message) {
    setState(() => _messages.add(message));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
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
    } on AppException catch (error) {
      _add(SakhiMessage(text: error.message, fromUser: false, offerTeam: true));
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
    final signedIn = ref.read(authenticatedProvider);
    final booking = await showModalBottomSheet<(String, String, String?)>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _CallbackSheet(askMobile: !signedIn),
    );
    if (booking == null || !mounted) return;
    final (topic, slot, mobile) = booking;
    _add(SakhiMessage(text: 'Request a callback: $topic', fromUser: true));
    try {
      final reference = await ref
          .read(assistantRepositoryProvider)
          .requestCallback(topic: topic, slot: slot, mobile: mobile);
      _add(
        SakhiMessage(
          fromUser: false,
          text:
              'Done! The Surgam Capital team will call you $slot about '
              '“$topic”. Reference: $reference.',
        ),
      );
    } on AppException catch (error) {
      _add(SakhiMessage(text: error.message, fromUser: false));
    }
  }

  Future<void> _chatWithAdvisor() async {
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
          text:
              'I’ve passed this chat to $advisor. Advisors usually reply '
              'within 2 working hours (Mon–Sat, 9 AM–6 PM), right here in '
              'this chat.',
        ),
      );
    } on AppException catch (error) {
      _add(SakhiMessage(text: error.message, fromUser: false));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              gradient: sakhiGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.chat_bubble_outline_rounded,
              color: Colors.white,
              size: 17,
            ),
          ),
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
                _bubble(
                  SakhiMessage(
                    fromUser: false,
                    offerTeam: true,
                    text: context.l10n.sakhiIntro,
                  ),
                ),
                for (final message in _messages) _bubble(message),
                if (_typing)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      context.l10n.sakhiTyping,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                for (final (label, topic) in _quickQuestions(context.l10n)) ...[
                  AppPillTab(
                    label: label,
                    selected: false,
                    onTap: () => _ask(label, topic: topic),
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
                    onPressed: () => _ask(_input.text),
                    icon: const Icon(Icons.send_rounded, color: AppColors.blue),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              context.l10n.sakhiDisclaimer,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _bubble(SakhiMessage message) {
    final user = message.fromUser;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          crossAxisAlignment: user
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: user ? AppColors.blue : AppColors.surface,
                border: user ? null : Border.all(color: AppColors.border),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                message.text,
                style: TextStyle(color: user ? Colors.white : null),
              ),
            ),
            if (message.actions.isNotEmpty || message.offerTeam)
              Wrap(
                spacing: 4,
                children: [
                  for (final action in message.actions)
                    TextButton(
                      onPressed: () => context.push(action.route),
                      child: Text(action.label),
                    ),
                  if (message.offerTeam) ...[
                    TextButton.icon(
                      key: const ValueKey('sakhi-callback'),
                      onPressed: _requestCallback,
                      icon: const Icon(Icons.call_outlined, size: 18),
                      label: Text(context.l10n.sakhiCallback),
                    ),
                    TextButton.icon(
                      key: const ValueKey('sakhi-advisor'),
                      onPressed: _chatWithAdvisor,
                      icon: const Icon(Icons.forum_outlined, size: 18),
                      label: Text(context.l10n.sakhiAdvisor),
                    ),
                  ],
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Topic, time slot and (when signed out) mobile number for a callback.
class _CallbackSheet extends StatefulWidget {
  const _CallbackSheet({required this.askMobile});

  final bool askMobile;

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
  static const _slots = [
    'today, 4–6 PM',
    'tomorrow, 10 AM–12 PM',
    'tomorrow, 4–6 PM',
  ];

  final _mobile = TextEditingController();
  String _topic = _topics.first;
  String _slot = _slots.first;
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
            for (final slot in _slots)
              AppPillTab(
                label: slot[0].toUpperCase() + slot.substring(1),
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
