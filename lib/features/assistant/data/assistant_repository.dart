import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_data.dart';
import '../../../core/routing/app_routes.dart';
import '../../authentication/data/authentication_providers.dart';

/// A button under a Sakhi reply that opens part of the app.
class SakhiAction {
  const SakhiAction(this.label, this.route);

  final String label;
  final String route;
}

class SakhiMessage {
  const SakhiMessage({
    required this.text,
    required this.fromUser,
    this.actions = const [],
    this.offerTeam = false,
  });

  final String text;
  final bool fromUser;
  final List<SakhiAction> actions;

  /// Show "Request a callback" / "Chat with advisor" under this reply.
  /// Features that are not in the app yet answer with this and no link.
  final bool offerTeam;
}

/// A message in the chat between the investor and their advisor.
class AdvisorMessage {
  const AdvisorMessage({
    required this.id,
    required this.text,
    required this.fromInvestor,
    this.sentAt,
  });

  factory AdvisorMessage.fromJson(Map<String, dynamic> json) => AdvisorMessage(
    id: json['id'] as String,
    text: json['text'] as String,
    fromInvestor: json['sender'] == 'INVESTOR',
    sentAt: jsonDate(json['sentAt']),
  );

  final String id;
  final String text;
  final bool fromInvestor;
  final DateTime? sentAt;
}

/// Sakhi, the in-app assistant: answers quick questions and connects the
/// investor with the Surgam Capital team.
abstract interface class AssistantRepository {
  /// Reply to [question] in [language] ('en', 'hi', 'mr'). [kycStatus] is a
  /// short status line for context.
  Future<SakhiMessage> reply(
    String question, {
    String? kycStatus,
    String language = 'en',
  });

  /// Books a callback; returns the booking reference.
  Future<String> requestCallback({
    required String topic,
    required String slot,
    String? mobile,
  });

  Future<void> sendToAdvisor(String message);

  /// The chat with the advisor, oldest first; only messages after [afterId]
  /// when given.
  Future<List<AdvisorMessage>> advisorMessages({String? afterId});
}

final assistantRepositoryProvider = Provider<AssistantRepository>((ref) {
  if (authMode == 'mock') return MockAssistantRepository();
  return ApiAssistantRepository(ref.watch(apiDioProvider));
});

/// Answers common questions from a fixed list of topics (keyword match).
class MockAssistantRepository implements AssistantRepository {
  var _bookings = 0;
  final _advisorMessages = <AdvisorMessage>[];

  @override
  Future<SakhiMessage> reply(
    String question, {
    String? kycStatus,
    String language = 'en',
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final q = question.toLowerCase();
    // Match at the start of a word, so "hi" does not match "which".
    bool has(List<String> words) =>
        words.any((word) => RegExp(r'\b' + RegExp.escape(word)).hasMatch(q));

    if (has(['recommend', 'which fund', 'best fund', 'suggest', 'should i'])) {
      return const SakhiMessage(
        fromUser: false,
        offerTeam: true,
        text:
            'I can’t recommend specific funds. Your advisor looks at your '
            'goals and risk before suggesting a plan. Want to talk to them?',
      );
    }
    if (has(['kyc', 'verification', 'pan', 'aadhaar'])) {
      return SakhiMessage(
        fromUser: false,
        text:
            '${kycStatus ?? 'Your KYC status is not available right now.'} '
            'KYC takes about 3 minutes with PAN, Aadhaar OTP and a selfie. '
            'If it is under review, approval usually takes a few hours and '
            'up to 2 working days.',
        actions: const [SakhiAction('Open KYC', AppRoutes.onboarding)],
      );
    }
    if (has(['pause', 'stop', 'cancel', 'skip', 'change date', 'sip date'])) {
      return const SakhiMessage(
        fromUser: false,
        offerTeam: true,
        text:
            'Pausing, stopping or changing a SIP isn’t in the app yet. Our '
            'team can do it for you. Changes apply from the next instalment; '
            'an instalment already sent to the bank may still be debited.',
      );
    }
    if (has(['sip', 'start investing', 'invest', 'lump'])) {
      return const SakhiMessage(
        fromUser: false,
        text:
            'Pick a fund in Explore and tap “Start a SIP” or “Lump sum”. You '
            'choose the amount and date, then confirm with an OTP. A SIP of '
            '₹500 a month is enough to begin in most funds.',
        actions: [
          SakhiAction('Explore funds', AppRoutes.explore),
          SakhiAction('Plan a goal', AppRoutes.calculators),
        ],
      );
    }
    if (has(['redeem', 'withdraw', 'sell', 'money back'])) {
      return const SakhiMessage(
        fromUser: false,
        offerTeam: true,
        text:
            'Redeeming isn’t in the app yet. Our team can do it for you. '
            'Money usually reaches your bank in 1–3 working days after a '
            'redemption (liquid funds by the next working day). ELSS units '
            'are locked in for 3 years.',
      );
    }
    if (has([
      'nav',
      'cut-off',
      'cutoff',
      'cut off',
      'what time',
      'timing',
      'order time',
    ])) {
      return const SakhiMessage(
        fromUser: false,
        text:
            'For most equity and debt funds, money that reaches the fund house '
            'before 3 PM on a business day gets that day’s NAV; liquid and '
            'overnight funds use 1:30 PM. Later orders get the next day’s NAV.',
      );
    }
    if (has(['tax', 'capital gain', 'statement', 'elss', '80c'])) {
      return const SakhiMessage(
        fromUser: false,
        offerTeam: true,
        text:
            'Tax and capital gains statements aren’t in the app yet. Our team '
            'can send them to you. ELSS funds qualify for Section 80C with a '
            '3 year lock-in.',
      );
    }
    if (has(['charge', 'fee', 'expense', 'commission', 'cost'])) {
      return const SakhiMessage(
        fromUser: false,
        text:
            'There is no fee to use the app. Each fund charges an expense '
            'ratio, shown on its fund page, and your advisor’s share of it is '
            'shown before you invest. Some funds have an exit load if you '
            'redeem early.',
        actions: [SakhiAction('Explore funds', AppRoutes.explore)],
      );
    }
    if (has(['goal', 'plan', 'retire', 'education', 'house', 'home'])) {
      return const SakhiMessage(
        fromUser: false,
        text:
            'Open Goals, pick a goal, set the amount and year, and tap “Build '
            'my plan”. Your goals and their progress then show on Portfolio.',
        actions: [SakhiAction('Goals', AppRoutes.calculators)],
      );
    }
    if (has(['advisor', 'human', 'person', 'call', 'talk', 'agent', 'help'])) {
      return const SakhiMessage(
        fromUser: false,
        offerTeam: true,
        text: 'You can book a callback or ask your advisor to contact you.',
      );
    }
    if (has(['hi', 'hello', 'hey', 'namaste'])) {
      return const SakhiMessage(
        fromUser: false,
        text:
            'Namaste, I’m Sakhi. Ask about KYC, SIPs, NAV or taxes, or talk '
            'to the Surgam team.',
      );
    }
    return const SakhiMessage(
      fromUser: false,
      offerTeam: true,
      text:
          'I’m not sure about that yet. Try one of the topics above, or let '
          'the Surgam Capital team help you.',
    );
  }

  @override
  Future<String> requestCallback({
    required String topic,
    required String slot,
    String? mobile,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return 'SC-CB-${1001 + _bookings++}';
  }

  @override
  Future<void> sendToAdvisor(String message) async => _advisorMessages.add(
    AdvisorMessage(
      id: '${_advisorMessages.length + 1}',
      text: message,
      fromInvestor: true,
      sentAt: DateTime.now(),
    ),
  );

  /// Adds a reply from the advisor, for tests.
  void advisorReplies(String message) => _advisorMessages.add(
    AdvisorMessage(
      id: '${_advisorMessages.length + 1}',
      text: message,
      fromInvestor: false,
      sentAt: DateTime.now(),
    ),
  );

  @override
  Future<List<AdvisorMessage>> advisorMessages({String? afterId}) async =>
      _advisorMessages.skip(int.parse(afterId ?? '0')).toList();
}

class ApiAssistantRepository implements AssistantRepository {
  ApiAssistantRepository(this._dio);

  final Dio _dio;

  @override
  Future<SakhiMessage> reply(
    String question, {
    String? kycStatus,
    String language = 'en',
  }) async {
    final data =
        await _send(
              () => _dio.post(
                '/api/v1/assistant/messages',
                data: {'text': question, 'language': language},
              ),
            )
            as Map<String, dynamic>;
    return SakhiMessage(
      fromUser: false,
      text: data['text'] as String,
      offerTeam: data['offerTeam'] as bool? ?? false,
      actions: [
        for (final action in (data['actions'] as List? ?? const []))
          SakhiAction(action['label'] as String, action['route'] as String),
      ],
    );
  }

  @override
  Future<String> requestCallback({
    required String topic,
    required String slot,
    String? mobile,
  }) async =>
      (await _send(
                () => _dio.post(
                  '/api/v1/support/callbacks',
                  data: {'topic': topic, 'slot': slot, 'mobile': mobile},
                ),
              )
              as Map<String, dynamic>)['reference']
          as String;

  @override
  Future<void> sendToAdvisor(String message) => apiData<Object?>(
    () => _dio.post<dynamic>(
      '/api/v1/support/advisor-chat',
      data: {'message': message},
    ),
    fallback: 'Unable to send the message. Please retry.',
  );

  @override
  Future<List<AdvisorMessage>> advisorMessages({String? afterId}) async {
    final messages = <AdvisorMessage>[];
    while (true) {
      final data = await apiData<Map<String, dynamic>>(
        () => _dio.get<dynamic>(
          '/api/v1/support/advisor-chat/messages',
          queryParameters: {'after': ?(messages.lastOrNull?.id ?? afterId)},
        ),
        fallback: 'Unable to load the chat. Please retry.',
      );
      final page = jsonObjects(data['messages']);
      messages.addAll(page.map(AdvisorMessage.fromJson));
      // The API sends at most this many at once.
      if (page.length < 200) return messages;
    }
  }

  Future<Object?> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final body = (await request()).data;
      if (body is! Map<String, dynamic> || body['success'] != true) {
        throw const AppException('Sakhi could not reply right now.');
      }
      return body['data'];
    } on DioException catch (error) {
      throw AppException.fromDio(error, 'Sakhi could not reply. Try again.');
    }
  }
}
