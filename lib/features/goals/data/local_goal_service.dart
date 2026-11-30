import 'package:kozuchi/domain/models/goal.dart' as domain;
import 'package:kozuchi/features/goal/data/goal_repository.dart';

import 'goal.dart';
import 'goal_api_service.dart' show GoalListResponse;
import 'goal_service.dart';

/// 指定IDの目標が存在しないときに投げる例外。
class GoalNotFoundException implements Exception {
  final String goalId;

  const GoalNotFoundException(this.goalId);

  @override
  String toString() => 'GoalNotFoundException: 目標が見つかりません (id=$goalId)';
}

/// 端末内（SharedPreferences）で完結する [GoalService] 実装。
///
/// `GoalRepository` の CRUD に委譲し、永続モデル
/// `domain/models/goal.dart` の [domain.Goal] を API 互換モデル
/// `features/goals/data/goal.dart` の [Goal] へマッピングして返す。
///
/// 本番ビルドで `GOALS_API_URL` が未設定（またはループバック等）のときに使う。
///
/// 既知の制約: 永続モデルの status は active/completed の2値のみ。
/// 'cancelled' 指定は active として保存される（キャンセル状態は永続化されない）。
class LocalGoalService implements GoalService {
  final GoalRepository _repository;
  final String _userId;
  final DateTime Function() _clock;

  LocalGoalService({
    GoalRepository repository = const GoalRepository(),
    String userId = 'default',
    DateTime Function()? clock,
  })  : _repository = repository,
        _userId = userId,
        _clock = clock ?? DateTime.now;

  @override
  Future<GoalListResponse> listGoals({String? status}) async {
    final stored = await _repository.getAllGoals();
    final filtered = status == null
        ? stored
        : stored.where((g) => _statusOf(g) == status).toList();
    final goals = filtered.map(_toFeatureGoal).toList();
    return GoalListResponse(goals: goals, total: goals.length);
  }

  @override
  Future<Goal> getGoal(String goalId) async {
    final found = await _repository.getGoalById(goalId);
    if (found == null) throw GoalNotFoundException(goalId);
    return _toFeatureGoal(found);
  }

  @override
  Future<Goal> createGoal({
    required String title,
    required int targetAmount,
    String? deadline,
    int currentAmount = 0,
  }) async {
    final now = _clock();
    final goal = domain.Goal(
      id: 'goal_${now.microsecondsSinceEpoch}',
      userId: _userId,
      title: title,
      targetAmount: targetAmount,
      deadline: _parseDeadline(deadline),
      currentAmount: currentAmount,
      status: _statusFromAmounts(
        currentAmount: currentAmount,
        targetAmount: targetAmount,
      ),
      createdAt: now,
      updatedAt: now,
    );
    final saved = await _repository.createGoal(goal);
    return _toFeatureGoal(saved);
  }

  @override
  Future<Goal> updateGoal(
    String goalId, {
    String? title,
    int? targetAmount,
    String? deadline,
    int? currentAmount,
    String? status,
  }) async {
    final existing = await _repository.getGoalById(goalId);
    if (existing == null) throw GoalNotFoundException(goalId);

    final newTargetAmount = targetAmount ?? existing.targetAmount;
    final newCurrentAmount = currentAmount ?? existing.currentAmount;
    final updated = domain.Goal(
      id: existing.id,
      userId: existing.userId,
      title: title ?? existing.title,
      targetAmount: newTargetAmount,
      deadline: deadline != null ? _parseDeadline(deadline) : existing.deadline,
      currentAmount: newCurrentAmount,
      status: status != null
          ? _statusFromString(status)
          : _statusFromAmounts(
              currentAmount: newCurrentAmount,
              targetAmount: newTargetAmount,
            ),
      createdAt: existing.createdAt,
      updatedAt: _clock(),
    );
    await _repository.updateGoal(updated);
    return _toFeatureGoal(updated);
  }

  @override
  Future<void> deleteGoal(String goalId) => _repository.deleteGoal(goalId);

  // ─── マッピング ──────────────────────────────────────────

  static Goal _toFeatureGoal(domain.Goal goal) {
    final double? progressPercent =
        goal.targetAmount == 0 ? null : (goal.progress * 100).toDouble();
    return Goal(
      id: goal.id,
      userId: goal.userId,
      title: goal.title,
      targetAmount: goal.targetAmount,
      deadline: _formatDeadline(goal.deadline),
      currentAmount: goal.currentAmount,
      status: _statusOf(goal),
      progressPercent: progressPercent,
      createdAt: goal.createdAt,
      updatedAt: goal.updatedAt,
    );
  }

  static String _statusOf(domain.Goal goal) =>
      goal.status == domain.GoalStatus.completed ? 'completed' : 'active';

  static domain.GoalStatus _statusFromString(String status) =>
      status == 'completed'
          ? domain.GoalStatus.completed
          : domain.GoalStatus.active;

  static domain.GoalStatus _statusFromAmounts({
    required int currentAmount,
    required int targetAmount,
  }) =>
      targetAmount > 0 && currentAmount >= targetAmount
          ? domain.GoalStatus.completed
          : domain.GoalStatus.active;

  static DateTime? _parseDeadline(String? deadline) {
    if (deadline == null || deadline.trim().isEmpty) return null;
    return DateTime.tryParse(deadline.trim());
  }

  static String? _formatDeadline(DateTime? deadline) {
    if (deadline == null) return null;
    final month = deadline.month.toString().padLeft(2, '0');
    final day = deadline.day.toString().padLeft(2, '0');
    return '${deadline.year}-$month-$day';
  }
}
