import 'goal.dart';
import 'goal_api_service.dart' show GoalListResponse;

/// 貯蓄目標サービスの抽象インターフェース
///
/// 実装は2つ:
/// - `GoalApiService` : リモートAPI（kozuchi server /api/goals）
/// - `LocalGoalService` : 端末内 SharedPreferences（GoalRepository）
///
/// 画面は本インターフェースのみに依存し、宛先の選択は呼び出し側が行う。
abstract class GoalService {
  /// 目標一覧を取得する。[status] でフィルタ可能（"active"|"completed"|"cancelled"）。
  Future<GoalListResponse> listGoals({String? status});

  /// 単一の目標を取得する。存在しない場合は実装依存の例外を投げる。
  Future<Goal> getGoal(String goalId);

  /// 新しい目標を作成する。
  Future<Goal> createGoal({
    required String title,
    required int targetAmount,
    String? deadline,
    int currentAmount = 0,
  });

  /// 目標を更新する（指定フィールドのみ）。
  Future<Goal> updateGoal(
    String goalId, {
    String? title,
    int? targetAmount,
    String? deadline,
    int? currentAmount,
    String? status,
  });

  /// 目標を削除する。
  Future<void> deleteGoal(String goalId);
}
