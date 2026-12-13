import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../authentication/application/auth_state.dart';
import '../../authentication/data/authentication_providers.dart';
import '../domain/investment_goal.dart';

/// The investor's goals, created from the goal planner ("Build my plan").
abstract interface class GoalRepository {
  Future<List<InvestmentGoal>> goals();
  Future<InvestmentGoal> addGoal(InvestmentGoal goal);
}

final goalRepositoryProvider = Provider<GoalRepository>((ref) {
  if (authMode == 'mock') return MockGoalRepository();
  return ApiGoalRepository(ref.watch(apiDioProvider));
});

/// Goals shown on the portfolio and goals pages. Invalidate after a change.
final goalsProvider = FutureProvider<List<InvestmentGoal>>((ref) {
  ref.watch(authenticatedProvider); // Another account has its own goals.
  return ref.watch(goalRepositoryProvider).goals();
});

/// In-memory goals for the sample investor.
class MockGoalRepository implements GoalRepository {
  final _goals = <InvestmentGoal>[
    const InvestmentGoal(
      id: 'goal-education',
      name: 'Aarav’s education',
      targetYear: 2038,
      targetAmount: 4500000,
      savedAmount: 1890000,
      monthlySip: 15000,
      requiredMonthlySip: 15000,
    ),
    const InvestmentGoal(
      id: 'goal-home',
      name: 'Home down payment',
      targetYear: 2031,
      targetAmount: 3000000,
      savedAmount: 810000,
      monthlySip: 12000,
      requiredMonthlySip: 15000,
    ),
  ];

  @override
  Future<List<InvestmentGoal>> goals() async => List.unmodifiable(_goals);

  @override
  Future<InvestmentGoal> addGoal(InvestmentGoal goal) async {
    _goals.add(goal);
    return goal;
  }
}

class ApiGoalRepository implements GoalRepository {
  ApiGoalRepository(this._dio);

  final Dio _dio;

  @override
  Future<List<InvestmentGoal>> goals() async {
    final data = await _send(() => _dio.get('/api/v1/goals'));
    return (data as List<dynamic>)
        .whereType<Map<String, dynamic>>()
        .map(InvestmentGoal.fromJson)
        .toList();
  }

  @override
  Future<InvestmentGoal> addGoal(InvestmentGoal goal) async {
    final data = await _send(
      () => _dio.post('/api/v1/goals', data: goal.toJson()),
    );
    return InvestmentGoal.fromJson(data as Map<String, dynamic>);
  }

  Future<Object?> _send(Future<Response<dynamic>> Function() request) async {
    try {
      final body = (await request()).data;
      if (body is! Map<String, dynamic> || body['success'] != true) {
        throw const AppException('The goals response was invalid.');
      }
      return body['data'];
    } on DioException catch (error) {
      throw AppException.fromDio(error, 'Unable to load your goals. Retry.');
    }
  }
}
