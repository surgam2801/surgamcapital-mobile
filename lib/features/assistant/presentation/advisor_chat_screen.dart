import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_async_view.dart';
import '../../../core/widgets/app_shell.dart';
import '../../../l10n/l10n.dart';
import '../../profile/data/profile_repository.dart';
import '../application/advisor_chat.dart';
import '../data/assistant_repository.dart';
import 'chat_bubble.dart';

/// Messages between the investor and their advisor.
class AdvisorChatScreen extends ConsumerStatefulWidget {
  const AdvisorChatScreen({super.key, this.draft});

  /// Text to start with, such as the last question asked to Sakhi. It is
  /// only sent when the investor taps Send.
  final String? draft;

  @override
  ConsumerState<AdvisorChatScreen> createState() => _AdvisorChatScreenState();
}

class _AdvisorChatScreenState extends ConsumerState<AdvisorChatScreen> {
  /// The API's limit for one message.
  static const _maxLength = 2000;

  late final _input = TextEditingController(text: widget.draft);
  bool _sending = false;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      await ref.read(advisorChatProvider.notifier).send(text);
      if (mounted) _input.clear();
    } catch (error) {
      if (mounted) showMessage(context, errorMessage(context, error));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final chat = ref.watch(advisorChatProvider);
    final advisor = ref.watch(investorProfileProvider).value?.advisor;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.advisorChatTitle),
            if (advisor != null)
              Text(
                l10n.yourAdvisor(advisor.name),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        ),
      ),
      body: AppAdaptiveBody(
        child: Column(
          children: [
            Expanded(
              child: AppAsyncView(
                value: chat,
                onRetry: () => ref.invalidate(advisorChatProvider),
                builder: (messages) => messages.isEmpty
                    ? AppMessageState(
                        icon: Icons.forum_outlined,
                        message: l10n.advisorChatEmpty,
                      )
                    // Reversed, so the chat opens at the newest message.
                    : ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.all(16),
                        itemCount: messages.length,
                        itemBuilder: (_, index) =>
                            _message(messages[messages.length - 1 - index]),
                      ),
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
                        key: const ValueKey('advisor-chat-input'),
                        controller: _input,
                        minLines: 1,
                        maxLines: 4,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(_maxLength),
                        ],
                        decoration: InputDecoration(
                          hintText: l10n.advisorChatHint,
                          isDense: true,
                        ),
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('advisor-chat-send'),
                      tooltip: l10n.sendMessage,
                      onPressed: _sending || !chat.hasValue ? null : _send,
                      icon: Icon(Icons.send_rounded, color: AppColors.blue),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _message(AdvisorMessage message) => Column(
    crossAxisAlignment: message.fromInvestor
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    children: [
      ChatBubble(text: message.text, fromUser: message.fromInvestor),
      Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          formatDateTime(message.sentAt),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    ],
  );
}
