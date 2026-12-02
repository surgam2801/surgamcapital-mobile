import 'package:flutter_test/flutter_test.dart';
import 'package:surgam_capital/core/routing/app_routes.dart';
import 'package:surgam_capital/features/assistant/data/assistant_repository.dart';

void main() {
  final sakhi = MockAssistantRepository();

  test('answers common questions with a way into the app', () async {
    final redeem = await sakhi.reply('How do I withdraw my money?');
    expect(redeem.text, contains('Redeem'));
    expect(redeem.actions.single.route, AppRoutes.portfolio);

    final kyc = await sakhi.reply('kyc status', kycStatus: 'Your KYC: done.');
    expect(kyc.text, startsWith('Your KYC: done.'));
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
