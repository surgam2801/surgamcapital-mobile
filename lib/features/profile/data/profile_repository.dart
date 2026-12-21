import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/api_data.dart';
import '../../../core/utils/formatters.dart';
import '../../../l10n/l10n.dart';
import '../../authentication/application/auth_state.dart';
import '../../authentication/data/authentication_providers.dart';
import '../domain/exchange_profile.dart';
import '../domain/investor_profile.dart';
import '../domain/risk_profile.dart';

/// The investor's profile and the details needed before investing: bank
/// accounts, SIP mandates, nominees and risk profile.
abstract interface class ProfileRepository {
  Future<InvestorProfile> profile();

  /// Shares the chosen language and theme with the investor's advisor.
  Future<void> savePreferences({String? language, String? theme});

  Future<List<BankAccount>> bankAccounts();

  /// Adds an account and checks it. The result can be
  /// [BankStatus.failed] or [BankStatus.mismatch].
  Future<BankAccount> addBankAccount({
    required String accountNumber,
    required String ifsc,
    required BankAccountType accountType,
  });

  Future<List<Mandate>> mandates();
  Future<Mandate> addMandate({
    required String bankAccountId,
    required MandateType type,
    required int maxAmount,
  });

  Future<NomineeChoice> nominees();

  /// Replaces the saved nominees; an empty list opts out.
  Future<NomineeChoice> saveNominees(List<Nominee> nominees);

  /// The choices for each About you question.
  Future<ExchangeProfileOptions> exchangeProfileOptions();

  /// Null until the investor has filled in the About you form.
  Future<ExchangeProfile?> exchangeProfile();

  /// Saves the About you answers. Needs completed KYC.
  Future<ExchangeProfile> saveExchangeProfile(ExchangeProfile profile);

  /// The risk questions in use, in [language] (en, hi or mr).
  Future<RiskQuestionnaire> riskQuestionnaire(String language);

  /// Null until the questionnaire has been answered.
  Future<RiskProfile?> riskProfile();

  /// Saves a new profile from the answers to questionnaire [version]: question
  /// code to the number of the chosen answer. Fails with the code
  /// QUESTIONNAIRE_CHANGED when the questions have changed since.
  Future<void> saveRiskProfile(int version, Map<String, int> answers);

  /// The draft mix and SIP range for goal [goalId]; null until the risk
  /// questionnaire has been answered.
  Future<GoalProposal?> goalProposal(String goalId);
}

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ApiProfileRepository(ref.watch(apiDioProvider)),
);

/// The repository, watched so that data reloads when the account changes.
ProfileRepository _repository(Ref ref) {
  ref.watch(authenticatedProvider);
  return ref.watch(profileRepositoryProvider);
}

/// Saves a language or theme change for signed-in investors, so their
/// advisor sees it. The choice already applies on this device, so a failure
/// here is not shown.
Future<void> sharePreferences(
  Ref ref, {
  String? language,
  String? theme,
}) async {
  if (!ref.read(authenticatedProvider)) return;
  try {
    await ref
        .read(profileRepositoryProvider)
        .savePreferences(language: language, theme: theme);
  } catch (_) {}
}

final investorProfileProvider = FutureProvider.autoDispose<InvestorProfile>(
  (ref) => _repository(ref).profile(),
);

final bankAccountsProvider = FutureProvider.autoDispose<List<BankAccount>>(
  (ref) => _repository(ref).bankAccounts(),
);

final mandatesProvider = FutureProvider.autoDispose<List<Mandate>>(
  (ref) => _repository(ref).mandates(),
);

final nomineesProvider = FutureProvider.autoDispose<NomineeChoice>(
  (ref) => _repository(ref).nominees(),
);

final exchangeProfileOptionsProvider =
    FutureProvider.autoDispose<ExchangeProfileOptions>(
      (ref) => _repository(ref).exchangeProfileOptions(),
    );

final exchangeProfileProvider = FutureProvider.autoDispose<ExchangeProfile?>(
  (ref) => _repository(ref).exchangeProfile(),
);

final riskProfileProvider = FutureProvider.autoDispose<RiskProfile?>(
  (ref) => _repository(ref).riskProfile(),
);

final riskQuestionnaireProvider = FutureProvider.autoDispose<RiskQuestionnaire>(
  (ref) => _repository(
    ref,
  ).riskQuestionnaire(ref.watch(localeProvider).languageCode),
);

/// The draft mix for a goal, by goal id. Reloads with the risk profile.
final goalProposalProvider = FutureProvider.autoDispose
    .family<GoalProposal?, String>((ref, goalId) {
      ref.watch(riskProfileProvider);
      return _repository(ref).goalProposal(goalId);
    });

class ApiProfileRepository implements ProfileRepository {
  ApiProfileRepository(this._dio);

  static const _path = '/api/v1/investors/me';
  static const _loadFailed = 'Unable to load your details. Please retry.';
  static const _saveFailed = 'Unable to save your details. Please retry.';

  final Dio _dio;

  Future<T> _get<T>(String path) =>
      apiData(() => _dio.get<dynamic>('$_path$path'), fallback: _loadFailed);

  @override
  Future<InvestorProfile> profile() async =>
      InvestorProfile.fromJson(await _get(''));

  @override
  Future<void> savePreferences({String? language, String? theme}) =>
      apiData<Object?>(
        () => _dio.put<dynamic>(
          '$_path/preferences',
          data: {'language': ?language, 'theme': ?theme},
        ),
        fallback: _saveFailed,
      );

  @override
  Future<List<BankAccount>> bankAccounts() async {
    final data = await _get<Map<String, dynamic>>('/bank-accounts');
    return jsonObjects(data['items']).map(BankAccount.fromJson).toList();
  }

  @override
  Future<BankAccount> addBankAccount({
    required String accountNumber,
    required String ifsc,
    required BankAccountType accountType,
  }) async => BankAccount.fromJson(
    await apiData(
      () => _dio.post<dynamic>(
        '$_path/bank-accounts',
        data: {
          'accountNumber': accountNumber,
          'ifsc': ifsc,
          'accountType': accountType.name.toUpperCase(),
        },
      ),
      fallback: _saveFailed,
    ),
  );

  @override
  Future<List<Mandate>> mandates() async {
    final data = await _get<Map<String, dynamic>>('/mandates');
    return jsonObjects(data['items']).map(Mandate.fromJson).toList();
  }

  @override
  Future<Mandate> addMandate({
    required String bankAccountId,
    required MandateType type,
    required int maxAmount,
  }) async => Mandate.fromJson(
    await apiData(
      () => _dio.post<dynamic>(
        '$_path/mandates',
        data: {
          'bankAccountId': bankAccountId,
          'type': type.code,
          'maxAmount': maxAmount,
        },
      ),
      fallback: _saveFailed,
    ),
  );

  @override
  Future<NomineeChoice> nominees() async =>
      NomineeChoice.fromJson(await _get('/nominees'));

  @override
  Future<NomineeChoice> saveNominees(List<Nominee> nominees) async =>
      NomineeChoice.fromJson(
        await apiData(
          () => _dio.put<dynamic>(
            '$_path/nominees',
            data: {
              'optOut': nominees.isEmpty,
              'nominees': [
                for (final nominee in nominees)
                  {
                    'fullName': nominee.fullName,
                    'relationship': nominee.relationship,
                    'dateOfBirth': formatIsoDate(nominee.dateOfBirth),
                    'sharePct': nominee.sharePct,
                    'guardianName': ?nominee.guardianName,
                    'pan': ?nominee.pan,
                  },
              ],
            },
          ),
          fallback: _saveFailed,
        ),
      );

  @override
  Future<ExchangeProfileOptions> exchangeProfileOptions() async =>
      ExchangeProfileOptions.fromJson(await _get('/exchange-profile/options'));

  @override
  Future<ExchangeProfile?> exchangeProfile() async {
    final data = await _get<Map<String, dynamic>>('/exchange-profile');
    final profile = data['profile'] as Map<String, dynamic>?;
    return profile == null ? null : ExchangeProfile.fromJson(profile);
  }

  @override
  Future<ExchangeProfile> saveExchangeProfile(ExchangeProfile profile) async {
    final data = await apiData<Map<String, dynamic>>(
      () =>
          _dio.put<dynamic>('$_path/exchange-profile', data: profile.toJson()),
      fallback: _saveFailed,
    );
    return ExchangeProfile.fromJson(data['profile'] as Map<String, dynamic>);
  }

  @override
  Future<RiskProfile?> riskProfile() async {
    final data = await _get<Map<String, dynamic>>('/risk-profile');
    final profile = data['profile'] as Map<String, dynamic>?;
    return profile == null ? null : RiskProfile.fromJson(profile);
  }

  @override
  Future<RiskQuestionnaire> riskQuestionnaire(String language) async =>
      RiskQuestionnaire.fromJson(
        await apiData<Map<String, dynamic>>(
          () => _dio.get<dynamic>(
            '$_path/risk-profile/questions',
            queryParameters: {'lang': language},
          ),
          fallback: _loadFailed,
        ),
      );

  @override
  Future<void> saveRiskProfile(int version, Map<String, int> answers) =>
      apiData<Object?>(
        () => _dio.post<dynamic>(
          '$_path/risk-profile',
          data: {'version': version, 'answers': answers},
        ),
        fallback: _saveFailed,
      );

  @override
  Future<GoalProposal?> goalProposal(String goalId) async {
    try {
      return GoalProposal.fromJson(
        await apiData<Map<String, dynamic>>(
          () => _dio.get<dynamic>('/api/v1/goals/$goalId/proposal'),
          fallback: _loadFailed,
        ),
      );
    } on AppException catch (error) {
      if (error.code == 'RISK_PROFILE_NEEDED') return null;
      rethrow;
    }
  }
}
