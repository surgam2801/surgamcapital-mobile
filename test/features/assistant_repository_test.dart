import 'package:flutter_test/flutter_test.dart';
import 'package:surgam_capital/core/routing/app_routes.dart';
import 'package:surgam_capital/features/assistant/data/assistant_repository.dart';

void main() {
  final sakhi = MockAssistantRepository();

  test('answers common questions with a way into the app', () async {
    final sip = await sakhi.reply('How do I start a SIP?');
    expect(sip.actions.first.route, AppRoutes.explore);

    final kyc = await sakhi.reply('kyc status', kycStatus: 'Your KYC: done.');
    expect(kyc.text, startsWith('Your KYC: done.'));
  });

  test('features not in the app yet go to the team, with no link', () async {
    for (final question in [
      'How do I withdraw my money?',
      'Pause my SIP',
      'Tax statement',
    ]) {
      final reply = await sakhi.reply(question);
      expect(reply.text, contains('in the app yet'), reason: question);
      expect(reply.offerTeam, isTrue, reason: question);
      expect(reply.actions, isEmpty, reason: question);
    }
  });

  test('only time questions about orders get the NAV cut-off', () async {
    expect(
      (await sakhi.reply('What time is the cut-off?')).text,
      contains('3 PM'),
    );
    expect((await sakhi.reply('nav time')).text, contains('3 PM'));
    expect(
      (await sakhi.reply('Is this a good time to retire?')).text,
      isNot(contains('3 PM')),
    );
  });

  test('never recommends funds; offers the advisor instead', () async {
    final reply = await sakhi.reply('Which fund should I buy?');
    expect(reply.offerTeam, isTrue);
    expect(reply.text, contains('can’t recommend'));
  });

  test('matches words, not fragments, and falls back to the team', () async {
    // "which" must not count as the greeting "hi".
    final reply = await sakhi.reply('which colour is the sky');
    expect(reply.text, isNot(contains('Namaste')));
    expect(reply.offerTeam, isTrue);
  });

  test('callback bookings get a reference', () async {
    expect(
      await sakhi.requestCallback(topic: 'KYC help', slot: 'today, 4–6 PM'),
      startsWith('SC-CB-'),
    );
  });
}
