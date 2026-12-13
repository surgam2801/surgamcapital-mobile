import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/application/auth_state.dart';
import '../data/assistant_repository.dart';

/// The investor's chat with their advisor, oldest message first. Checks for
/// replies while the chat is open.
final advisorChatProvider =
    AsyncNotifierProvider.autoDispose<AdvisorChat, List<AdvisorMessage>>(
      AdvisorChat.new,
    );

class AdvisorChat extends AsyncNotifier<List<AdvisorMessage>> {
  static const _checkEvery = Duration(seconds: 15);

  @override
  Future<List<AdvisorMessage>> build() {
    ref.watch(authenticatedProvider); // Another account has its own chat.
    final timer = Timer.periodic(_checkEvery, (_) => _checkQuietly());
    ref.onDispose(timer.cancel);
    return ref.watch(assistantRepositoryProvider).advisorMessages();
  }

  Future<void> send(String text) async {
    await ref.read(assistantRepositoryProvider).sendToAdvisor(text);
    if (ref.mounted) await _checkQuietly();
  }

  /// Adds new messages. A failure is left to the next check, since the
  /// messages already on screen are still right.
  Future<void> _checkQuietly() async {
    final known = state.value;
    if (known == null) return;
    try {
      final newer = await ref
          .read(assistantRepositoryProvider)
          .advisorMessages(afterId: known.lastOrNull?.id);
      if (!ref.mounted) return;
      // Another check may have added some of these meanwhile.
      final now = state.value ?? known;
      final ids = {for (final message in now) message.id};
      final added = newer.where((message) => !ids.contains(message.id));
      if (added.isNotEmpty) state = AsyncData([...now, ...added]);
    } catch (_) {}
  }
}
