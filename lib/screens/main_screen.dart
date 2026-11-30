import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:takamagahara_ui/takamagahara_ui.dart';
import 'package:kozuchi/core/logging/app_logger.dart';
import 'package:kozuchi/core/widgets/washi_background.dart';
import 'package:kozuchi/features/quiet_hours/data/quiet_hours_repository.dart';
import 'package:kozuchi/features/quiet_hours/presentation/quiet_hours_settings_screen.dart';
import 'package:kozuchi/domain/models/player_model.dart';
import 'package:kozuchi/domain/models/trial_quest.dart';
import 'package:kozuchi/domain/models/advisor.dart';
import 'package:kozuchi/domain/services/guardian_switch_service.dart';
import 'package:kozuchi/domain/models/level_stage.dart';

import 'package:kozuchi/features/daily_quest/presentation/state/daily_quest_notifier.dart';
import 'package:kozuchi/features/daily_quest/data/quest_action.dart';
import 'package:kozuchi/features/daily_quest/presentation/widgets/daily_quest_list.dart';
import 'package:kozuchi/features/daily_quest/presentation/widgets/quest_achievement_effect.dart';
import 'package:kozuchi/features/weekly_quest/data/notifier_weekly_quest_repository.dart';
import 'package:kozuchi/features/weekly_quest/data/weekly_quest_generator.dart';
import 'package:kozuchi/features/weekly_quest/domain/weekly_quest_period.dart';
import 'package:kozuchi/features/weekly_quest/presentation/screens/weekly_quest_selection_screen.dart';
import 'package:kozuchi/features/weekly_quest/presentation/state/weekly_quest_notifier.dart';
import 'package:kozuchi/features/weekly_quest/presentation/widgets/weekly_quest_section.dart';
import 'package:kozuchi/features/exp_gauge/presentation/widgets/exp_gauge_widget.dart';
import 'package:kozuchi/features/advisor_selection/presentation/advisor_selection_screen.dart';
import 'package:kozuchi/features/trial_quest/presentation/screens/trial_quest_screen.dart';
import 'package:kozuchi/features/effects/presentation/effect_manager.dart';
import 'package:kozuchi/features/pinch_zone/presentation/widgets/pinch_zone_overlay.dart';
import 'package:kozuchi/features/pinch_zone/presentation/widgets/pinch_zone_warning_banner.dart';
import 'package:kozuchi/features/analysis_chart/presentation/widgets/analysis_chart_widget.dart';
import 'package:kozuchi/features/shared/data/kozuchi_quest_exporter.dart';
import 'package:kozuchi/features/shared/data/player_repository.dart';
import 'package:kozuchi/features/careerCoach/data/careerCoach_book_bonus_service.dart';
import 'package:kozuchi/features/careerCoach/domain/career_coach_review_service.dart';
import 'package:kozuchi/features/careerCoach/presentation/screens/career_coach_screen.dart';
import 'package:kozuchi/features/about/presentation/about_screen.dart';
import 'package:kozuchi/features/backup/presentation/backup_screen.dart';
import 'package:kozuchi/features/settings/presentation/settings_hub_screen.dart';
import 'package:kozuchi/features/rpg_task_bonus/data/rpg_task_bonus_service.dart';
import 'package:kozuchi/features/tsundoku/data/tsundoku_gold_luck_buff_service.dart';
import 'package:kozuchi/features/goal_spending/presentation/widgets/goal_spending_gauge.dart';
import 'package:kozuchi/features/hp_bar/presentation/widgets/hp_bar_widget.dart';
import 'package:kozuchi/features/budget/presentation/screens/budget_settings_screen.dart';
import 'package:kozuchi/features/budget/data/closing_day_repository.dart';
import 'package:kozuchi/features/budget/presentation/screens/expense_anomaly_screen.dart';
import 'package:kozuchi/core/infrastructure/notification_permission_requester.dart';
import 'package:kozuchi/core/infrastructure/notification_service.dart';
import 'package:kozuchi/features/notification_settings/presentation/notification_settings_screen.dart';
import 'package:kozuchi/features/budget/presentation/widgets/budget_warning_banner.dart';
import 'package:kozuchi/features/budget/domain/daily_budget.dart';
import 'package:kozuchi/features/budget/domain/spending_pace.dart';
import 'package:kozuchi/features/budget/domain/spending_pace_service.dart';
import 'package:kozuchi/features/budget/presentation/widgets/spending_pace_widget.dart';
import 'package:kozuchi/features/budget/data/daily_budget_service.dart';
import 'package:kozuchi/features/shared/data/budget_repository.dart';
import 'package:kozuchi/features/period_comparison/presentation/widgets/period_comparison_summary.dart';
import 'package:kozuchi/features/achievements/data/achievement_service.dart';
import 'package:kozuchi/features/achievements/presentation/screens/achievement_list_screen.dart';
import 'package:kozuchi/features/achievements/presentation/widgets/achievement_unlock_overlay.dart';
import 'package:kozuchi/features/goals/data/goal_api_service.dart';
import 'package:kozuchi/features/goals/data/goal_service.dart';
import 'package:kozuchi/features/goals/data/local_goal_service.dart';
import 'package:kozuchi/core/infrastructure/app_lock_settings_screen.dart';
import 'package:kozuchi/core/infrastructure/auth_service.dart';
import 'package:kozuchi/features/goals/presentation/screens/goal_list_screen.dart';
import 'package:kozuchi/features/income/presentation/screens/income_input_screen.dart';
import 'package:kozuchi/core/load_state/load_state.dart';
import 'package:kozuchi/features/income/presentation/screens/income_analysis_screen.dart';
import 'package:kozuchi/features/income/domain/models/income_entry.dart';
import 'package:kozuchi/features/income/domain/services/income_repository.dart';
import 'package:kozuchi/features/income/domain/services/income_entry_recording_service.dart';
import 'package:kozuchi/features/csv_import/presentation/screens/csv_import_screen.dart';
import 'package:kozuchi/features/csv_export/presentation/screens/csv_export_screen.dart';
import 'package:kozuchi/features/installment/presentation/screens/installment_screen.dart';
import 'package:kozuchi/features/installment/presentation/screens/subscription_screen.dart';
import 'package:kozuchi/features/installment/presentation/screens/upcoming_billing_screen.dart';
import 'package:kozuchi/features/installment/data/installment_repository.dart';
import 'package:kozuchi/features/recurring_transaction/data/recurring_transaction_repository.dart';
import 'package:kozuchi/features/calendar_export/presentation/calendar_export_screen.dart';
import 'package:kozuchi/features/recurring_transaction/domain/recurring_auto_record_notice.dart';
import 'package:kozuchi/features/recurring_transaction/domain/recurring_auto_recorder.dart';
import 'package:kozuchi/features/recurring_transaction/presentation/screens/recurring_transaction_screen.dart';
import 'package:kozuchi/features/transaction_history/presentation/screens/transaction_history_page.dart';
import 'package:kozuchi/features/summary_chart/presentation/screens/summary_screen.dart';
import 'package:kozuchi/features/wallet/presentation/screens/wallet_management_screen.dart';
import 'package:kozuchi/features/asset_trend/presentation/screens/asset_trend_screen.dart';
import 'package:kozuchi/features/collaboration_dashboard/presentation/screens/collaboration_dashboard_screen.dart';
import 'package:kozuchi/core/infrastructure/env.dart';
import 'package:kozuchi/core/infrastructure/cloud_sync_service.dart';
import 'package:kozuchi/core/infrastructure/supabase_provider.dart';
import 'package:kozuchi/domain/services/expense_entry_recording_service.dart';
import 'package:kozuchi/domain/services/supabase_expense_repository.dart';
import 'package:kozuchi/domain/services/expense_repository.dart';
import 'package:kozuchi/screens/text_scale_settings_screen.dart';
import 'package:kozuchi/screens/reduce_motion_settings_screen.dart';
import 'package:kozuchi/core/haptics.dart';
import 'package:kozuchi/core/theme/reduce_motion_setting.dart';
import 'package:kozuchi/domain/classifier/classifier_service.dart';

/// メイン画面
///
/// 目標支出ゲージ + 3タブ（目標/試練/加護）+ 支出FAB
class MainScreen extends StatefulWidget {
  final PlayerModel? initialPlayer;
  final KozuchiQuestExporter exporter;
  final PlayerRepository repository;
  final ThemeMode themeMode;
  final IconData themeIcon;
  final VoidCallback? onToggleTheme;
  final double? textScale;
  final ValueChanged<double>? onScaleChanged;

  /// 現在の「動きを減らす」設定（ルートが保持）
  final ReduceMotionSetting? reduceMotion;
  final ValueChanged<ReduceMotionSetting>? onReduceMotionChanged;

  /// 支出明細の保存先。null の場合は Supabase（expense_entries）を使用する。
  final ExpenseRepository? expenseRepository;

  /// 起動時の定期取引・自動記帳の実行者。null なら既定実装を用いる（試練用の差し替え点）。
  final RecurringAutoRecorder? recurringAutoRecorder;

  /// 収入明細の保存先。null の場合は SharedPreferences（income_entries）を使用する。
  final IncomeRepository? incomeRepository;

  const MainScreen({
    super.key,
    this.initialPlayer,
    this.exporter = const KozuchiQuestExporter(),
    this.repository = const PlayerRepository(),
    this.themeMode = ThemeMode.system,
    this.themeIcon = Icons.brightness_auto,
    this.onToggleTheme,
    this.textScale,
    this.onScaleChanged,
    this.reduceMotion,
    this.onReduceMotionChanged,
    this.expenseRepository,
    this.incomeRepository,
    this.recurringAutoRecorder,
  });

  @override
  State<MainScreen> createState() => MainScreenState();
}

class MainScreenState extends State<MainScreen> with TickerProviderStateMixin {
  static final Set<String> _knownUnlockedKeys = {};

  late PlayerModel _player;
  TrialQuest? _currentQuest;
  bool _isUraMode = false;
  bool _isLoading = true;
  late final DailyQuestNotifier _dailyQuestNotifier;
  bool _dailyQuestsLoaded = false;
  late final WeeklyQuestNotifier _weeklyQuestNotifier;
  bool _weeklyQuestsLoaded = false;

  int _budgetAmount = 0;
  int _monthlyExpenditure = 0;
  double _warningThreshold = 0.8;
  DailyBudget _displayBudget = DailyBudget.empty();

  /// 支出ペースと月末着地予測（予算未設定時は unknown）
  SpendingPace _spendingPace = SpendingPaceService().compute(
    totalSpent: 0,
    monthlyBudget: 0,
    now: DateTime.now(),
  );

  late final TabController _tabController;
  ExpenseRepository? _expenseRepository;
  IncomeRepository? _incomeRepository;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _player = widget.initialPlayer ?? PlayerModel.defaultPlayer();
    _currentQuest = _createInitialQuest();
    _dailyQuestNotifier = DailyQuestNotifier();
    _weeklyQuestNotifier = WeeklyQuestNotifier(
      generator: WeeklyQuestGenerator(_getExpenseRepository()),
    );
    _loadSavedState();
    _loadDailyQuests();
    _loadWeeklyQuests();
    _runRecurringAutoRecord();
  }

  /// アプリ起動時に定期取引を自動記録する（fire-and-forget）。
  ///
  /// 戻り値・例外は [RecurringAutoRecordNotice] に写して可視化する。
  /// 0件は沈黙、生成ありは非ブロッキングの SnackBar を1回だけ出す。
  /// 失敗はログに残した上で利用者にも知らせる（起動は妨げない）。
  Future<void> _runRecurringAutoRecord() async {
    final notice = await _recordRecurringTransactions();

    if (!notice.shouldShow || !mounted) return;

    // initState 直後の呼び出しでも ScaffoldMessenger が確実に存在するよう次フレームで出す
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final messenger = ScaffoldMessenger.maybeOf(context);
      final message = notice.message;
      if (messenger == null || message == null) return;

      messenger.showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 5),
          action: notice.isFailure
              ? null
              : SnackBarAction(label: '確認', onPressed: _openTransactionHistory),
        ),
      );
    });

    // addPostFrameCallback はフレームを要求しないため、描画が落ち着いた後でも
    // 通知が確実に出るよう次フレームを明示的に促す（沈黙の再発防止）。
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  /// 自動記帳を実行し、結果を通知へ変換する。例外は握って失敗通知にする。
  Future<RecurringAutoRecordNotice> _recordRecurringTransactions() async {
    try {
      final result = await (widget.recurringAutoRecorder ??
              const RecurringAutoRecorder())
          .run();
      return RecurringAutoRecordNotice.fromResult(result);
    } catch (error, stackTrace) {
      appLog.warn('[kozuchi] 定期取引の自動記帳に失敗', error, stackTrace);
      return RecurringAutoRecordNotice.failure(error);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedState() async {
    if (widget.initialPlayer != null) {
      setState(() => _isLoading = false);
      _exportCurrentQuest();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkCareerCoachBookBonus();
        _checkRpgTaskBonus();
        _checkTsundokuBookCompletion();
        _checkNewAchievements();
      });
      return;
    }

    final savedPlayer = await widget.repository.loadPlayer();
    final savedQuest = await widget.repository.loadQuest();

    if (mounted) {
      setState(() {
        if (savedPlayer != null) _player = savedPlayer;
        if (savedQuest != null) {
          _currentQuest = savedQuest;
        } else {
          _currentQuest = _createInitialQuest();
        }
        _isLoading = false;
      });
      _exportCurrentQuest();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkCareerCoachBookBonus();
        _checkRpgTaskBonus();
        _checkTsundokuBookCompletion();
        _checkNewAchievements();
      });
    }
  }

  Future<void> _persistState() async {
    await widget.repository.savePlayer(_player);
    if (_currentQuest != null) {
      await widget.repository.saveQuest(_currentQuest!);
    }
  }

  Future<void> _loadDailyQuests() async {
    if (widget.initialPlayer != null) return;
    try {
      final dailyBudgetService = DailyBudgetService();
      final dailyBudget = await dailyBudgetService.calculate();
      final budgetIsSet = !dailyBudget.isBudgetNotSet;
      final dailyBudgetAmount = dailyBudget.dailyAllowance;
      final budgetRepo = const BudgetRepository();
      final threshold = await budgetRepo.loadWarningThreshold();
      if (mounted) {
        setState(() {
          _budgetAmount = dailyBudget.monthlyBudget;
          _monthlyExpenditure = dailyBudget.totalSpent;
          _warningThreshold = threshold;
          _displayBudget = dailyBudget;
          _recomputeSpendingPace();
        });
      }
      await _dailyQuestNotifier.loadQuestsForToday(
        budgetIsSet: budgetIsSet,
        dailyBudgetAmount: dailyBudgetAmount,
        allCategoriesUsedRecently: false,
        yesterdayWasHighSpending: false,
      );
      final satoriPenalty = _dailyQuestNotifier.lastSatoriPenalty;
      if (satoriPenalty > 0 && mounted) {
        setState(() => _player = _player.addExp(-satoriPenalty));
        _persistState();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('🌅 日が変わった… 昨日の未達成クエストによりSATORI -$satoriPenalty'),
            duration: const Duration(seconds: 4),
          ),
        );
      }
      if (mounted) setState(() => _dailyQuestsLoaded = true);
    } catch (_) {
      if (mounted) setState(() => _dailyQuestsLoaded = true);
    }
  }

  /// 週次クエストの今週分を用意する。
  ///
  /// 既存試練の互換維持のため、[MainScreen.initialPlayer] が注入された
  /// 場合は読み込みを行わない（外部I/O・Supabase 初期化を避ける）。
  Future<void> _loadWeeklyQuests() async {
    if (widget.initialPlayer != null) return;
    try {
      final period = WeeklyQuestPeriod.of(DateTime.now());
      final entries = await _getExpenseRepository().getEntries(
        start: period.weekStart,
        end: period.weekEndExclusive.subtract(const Duration(days: 1)),
      );
      await _weeklyQuestNotifier.ensureForWeek(entries: entries);
    } catch (_) {
      // 週次クエストの失敗はホーム画面を妨げない
    }
    if (mounted) setState(() => _weeklyQuestsLoaded = true);
  }

  /// 日付跨ぎ（前面復帰）時に日付依存の実データを再読込する。
  ///
  /// 予算・当月支出・支出ペース（[_loadDailyQuests]）と、
  /// 今週の週次クエスト（[_loadWeeklyQuests]）を既存経路のまま読み直す。
  Future<void> refreshForNewDay() async {
    if (!mounted) return;
    await _loadDailyQuests();
    await _loadWeeklyQuests();
    await _runRecurringAutoRecord();
  }

  /// 週次クエスト選択画面を開き、戻ったら状態を再読込する。
  Future<void> _openWeeklyQuestSelection() async {
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => WeeklyQuestSelectionScreen(
        repository: NotifierWeeklyQuestRepository(_weeklyQuestNotifier),
        userId: 'local',
      ),
    ));
    await _loadWeeklyQuests(); // 選択結果を反映
  }

  void _checkCareerCoachBookBonus() {
    final advisor = _player.advisor;
    if (advisor == null) return;
    const service = CareerCoachBookBonusService();
    service.checkAndConsume(advisor).then((result) {
      if (result != null && mounted) {
        setState(() => _player = _player.addExp(result.bonusExp));
        _persistState();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('📚 キャリアコーチボーナス！『${result.bookTitle}』の蔵書追加でEXP +${result.bonusExp}')),
        );
      }
    }).catchError((Object e) {
      appLog.warn('[main_screen] 蔵書ボーナスの共有ファイル読取に失敗', e);
    });
  }

  void _checkRpgTaskBonus() {
    const service = RpgTaskBonusService();
    service.checkAndConsume().then((result) {
      if (result != null && mounted) {
        final rankEmoji = switch (result.questRank) {
          'S' => '👹', 'A' => '👺', _ => '👾',
        };
        setState(() => _player = _player.addExp(result.bonusExp));
        _persistState();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$rankEmoji rpg-task討伐ボーナス！『${result.taskTitle}』討伐でEXP +${result.bonusExp}')),
        );
      }
    }).catchError((Object e) {
      appLog.warn('[main_screen] rpg-task討伐ボーナスの共有ファイル読取に失敗', e);
    });
  }

  void _checkTsundokuBookCompletion() {
    const service = TsundokuGoldLuckBuffService();
    service.checkAndConsume().then((buff) {
      if (buff != null && mounted) {
        setState(() => _player = _player.applyGoldLuckBuff(buff));
        _persistState();
        final bookInfo = buff.bookTitle != null ? '『${buff.bookTitle}』' : '本';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 5),
            content: Text('📖✨ 金運上昇！${bookInfo}を読了した祝福で、${buff.remainingDisplay}の間収入が${buff.multiplier.toInt()}倍に！'),
          ),
        );
      }
    }).catchError((Object e) {
      appLog.warn('[main_screen] 読了バフの共有ファイル読取に失敗', e);
    });
  }

  void _checkNewAchievements() {
    final userId = AuthService.currentUserId;
    if (userId == null) return;
    final service = AchievementService();
    service.fetchAchievements(userId: userId).then((achievements) {
      if (!mounted) return;
      final newlyUnlocked = achievements.where((a) => a.unlocked && !_knownUnlockedKeys.contains(a.key)).toList();
      if (newlyUnlocked.isNotEmpty) {
        for (final a in newlyUnlocked) {
          _knownUnlockedKeys.add(a.key);
        }
        showAchievementUnlockPopup(context, newlyUnlocked);
      }
      for (final a in achievements.where((a) => a.unlocked)) {
        _knownUnlockedKeys.add(a.key);
      }
    }).catchError((_) {});
  }

  void _exportCurrentQuest() {
    if (_currentQuest != null && _currentQuest!.title != 'アドバイザーと契約せよ') {
      widget.exporter.export(_currentQuest).catchError((Object e) {
        // 共有ストレージ未設定などは連携の本処理を止めない（観測だけ残す）
        appLog.warn('[main_screen] kozuchi_quest.json の書出に失敗', e);
      });
    }
  }

  void _onExpenseRecorded(int amount, String category) {
    // 保存確定の触覚フィードバック（await 禁止）
    hapticTap();
    // 月間支出集計に記録
    const DailyBudgetService().recordSpending(amount);
    setState(() {
      _monthlyExpenditure += amount;
    });

    // 個別明細（ExpenseEntry）を Supabase expense_entries に保存（案B・一本化）
    _recordExpenseDetail(amount, category);

    final completed = _dailyQuestNotifier.detectAction(
      QuestAction.expenseRecorded(amount: amount, category: category),
    );
    if (completed.isNotEmpty) {
      final totalExp = completed.fold<int>(0, (sum, q) => sum + q.expReward);
      if (totalExp > 0) {
        setState(() => _player = _player.addExp(totalExp));
        _persistState();
        _dailyQuestNotifier.persist();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('✨ デイリークエスト達成！ ${completed.map((q) => q.title).join('、')} EXP +$totalExp')),
          );
        }
      }
    }
  }

  /// 支出明細（ExpenseEntry）をリポジトリ経由で保存する（fire-and-forget）。
  ///
  /// 保存失敗や Supabase 未認証でも記録フローを妨げないよう防御する。
  void _recordExpenseDetail(int amount, String category) {
    try {
      final classification = ClassifierService.instance.classify(category);
      final service = ExpenseEntryRecordingService(
        repository: _getExpenseRepository(),
      );
      // fire-and-forget: 失敗は service 内で null に丸められる
      service.record(
        amount: amount,
        category: classification.category,
        note: category,
      );
    } catch (_) {
      // 明細保存の失敗は記録フローを中断させない
    }
  }

  /// 支出明細の保存先リポジトリを取得する。
  ///
  /// [expenseRepository] が注入されていればそれを用い、null なら
  /// Supabase（expense_entries）を遅延初期化する。
  ExpenseRepository _getExpenseRepository() {
    if (widget.expenseRepository != null) return widget.expenseRepository!;
    return _expenseRepository ??= SupabaseExpenseRepository(
      cloudStore: CloudSyncService(client: SupabaseProvider.client),
      userIdProvider: () => SupabaseProvider.currentUserId,
    );
  }

  TrialQuest _createInitialQuest() {
    if (_player.advisor == null) {
      return TrialQuest(
        title: 'アドバイザーと契約せよ',
        description: 'まずは四天の守護神から1柱を選び、契約を結べ。',
        suggestedOffering: 0,
        advisor: Advisor.daikokuten,
      );
    }
    return TrialQuest(
      title: '試練を待て',
      description: '守護神からの試練を待っている…',
      suggestedOffering: 0,
      advisor: _player.advisor!,
    );
  }

  void _openAdvisorSelection() {
    Navigator.of(context).push<Advisor>(
      MaterialPageRoute(
        builder: (_) => AdvisorSelectionScreen(
          onSelected: (deity) {
            setState(() {
              _player = _player.contractWith(deity);
              _currentQuest = _createInitialQuest();
            });
            _persistState();
            _exportCurrentQuest();
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  void _openGuardianSwitch() async {
    final oldAdvisor = _player.advisor;
    if (oldAdvisor == null) return;
    final deity = await Navigator.of(context).push<Advisor>(
      MaterialPageRoute(
        builder: (_) => AdvisorSelectionScreen(
          onSelected: (selected) => Navigator.of(context).pop(selected),
        ),
      ),
    );
    if (deity == null || !mounted) return;
    final result = const GuardianSwitchService().switchGuardian(_player, deity);
    if (!result.isSuccess) {
      final msg = result.error == GuardianSwitchError.insufficientExp
          ? 'EXPが不足しています'
          : result.error == GuardianSwitchError.alreadyContracted
              ? 'すでに同じ守護神です'
              : 'クールダウン中です';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }
    setState(() {
      _player = result.player!;
      _currentQuest = _createInitialQuest();
    });
    _persistState();
    _exportCurrentQuest();
    EffectManager.of(context).playEffect('guardian_switch', Offset.zero,
      parameters: {'oldAdvisor': oldAdvisor.index, 'newAdvisor': deity.index});
  }

  void _openTrialQuest() {
    if (_currentQuest == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TrialQuestScreen(
          quest: _currentQuest!,
          player: _player,
          onQuestUpdated: (quest, player) {
            setState(() { _currentQuest = quest; _player = player; });
            _persistState();
            _exportCurrentQuest();
          },
          onExpenseRecorded: (amount, category) => _onExpenseRecorded(amount, category),
          expenseRepository: _getExpenseRepository(),
        ),
      ),
    );
  }

  /// 支出FAB — 常時表示の支出記録ボタン
  void _openQuickOffering() {
    // 簡易支出記録: 試練がなくても支出を記録できる
    if (_currentQuest == null || _currentQuest!.isOfferingRecorded) {
      // クエストがない/完了済みなら新規簡易クエストで
      final quest = _player.advisor != null
          ? TrialQuest(title: '喜捨の記録', description: '日々の支出を記録せよ', suggestedOffering: 0, advisor: _player.advisor!)
          : TrialQuest(title: '喜捨の記録', description: '日々の支出を記録せよ', suggestedOffering: 0, advisor: Advisor.daikokuten);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TrialQuestScreen(
            quest: quest,
            player: _player,
            onQuestUpdated: (q, p) { setState(() { _currentQuest = q; _player = p; }); _persistState(); _exportCurrentQuest(); },
            onExpenseRecorded: (amount, category) => _onExpenseRecorded(amount, category),
            expenseRepository: _getExpenseRepository(),
          ),
        ),
      );
    } else {
      _openTrialQuest();
    }
  }

  void _toggleUraMode() {
    setState(() => _isUraMode = !_isUraMode);
  }

  void _openBudgetSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BudgetSettingsScreen(repository: const BudgetRepository(), onSaved: () {})),
    );
    _refreshBudgetDisplay();
  }

  Future<void> _refreshBudgetDisplay() async {
    final dailyBudgetService = DailyBudgetService();
    final dailyBudget = await dailyBudgetService.calculate();
    final budgetRepo = const BudgetRepository();
    final threshold = await budgetRepo.loadWarningThreshold();
    if (mounted) {
      setState(() {
        _budgetAmount = dailyBudget.monthlyBudget;
        _monthlyExpenditure = dailyBudget.totalSpent;
        _warningThreshold = threshold;
        _displayBudget = dailyBudget;
        _recomputeSpendingPace();
      });
    }
    _loadDailyQuests();
  }

  /// 現在の予算額・当月支出から支出ペースと月末着地予測を再計算する
  void _recomputeSpendingPace() {
    _spendingPace = SpendingPaceService().compute(
      totalSpent: _monthlyExpenditure,
      monthlyBudget: _budgetAmount,
      now: DateTime.now(),
    );
  }

  void _openAchievementList() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => AchievementListScreen()));
  }

  void _openGoalList() {
    // 本番向け GOALS_API_URL が設定されているときだけリモートAPIへ。
    // 未設定/ループバックの本番ビルドでは端末内（SharedPreferences）で動かす。
    final apiUrl = Env.goalsApiUrlOrNull;
    final GoalService apiService = apiUrl == null
        ? LocalGoalService()
        : GoalApiService(baseUrl: apiUrl);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => GoalListScreen(apiService: apiService)));
  }

  void _openTransactionHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TransactionHistoryPage(
          closingDayLoader: const SharedPreferencesClosingDayRepository().load,
        ),
      ),
    );
  }

  void _openCsvImport() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CsvImportScreen()));
  }

  /// CSV書き出し（端末の支出明細から生成し共有シートへ渡す）を開く
  void _openCsvExport() {
    // 雛形は既定で Supabase（expense_entries）を遅延初期化するため、
    // ここでリポジトリを先に構築しない（未初期化環境でも画面は開ける）。
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const CsvExportScreen()),
    );
  }

  void _openRecurringTransaction() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RecurringTransactionScreen()));
  }

  /// 分割払い（残債）管理画面を開く
  void _openInstallment() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const InstallmentScreen()));
  }

  /// サブスク管理画面を開く
  void _openSubscription() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SubscriptionScreen()));
  }

  /// 支払い予定（次回請求スケジュール）画面を開く
  void _openUpcomingBilling() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const UpcomingBillingScreen()));
  }

  /// 支払い予定の iCalendar(.ics) 書き出し画面を開く。
  ///
  /// 既存の定期取引・分割払い・サブスクの取得経路を再利用し、
  /// 取得に失敗した場合は空データで画面を開く（画面側で空表示）。
  Future<void> _openCalendarExport() async {
    const recurringRepository = RecurringTransactionRepository();
    const installmentRepository = InstallmentRepository();
    try {
      final recurring = await recurringRepository.loadDefinitions();
      final plans = await installmentRepository.loadPlans();
      final subscriptions = await installmentRepository.loadSubscriptions();
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => CalendarExportScreen(
            recurringOverride: recurring,
            installmentsOverride: plans,
            subscriptionsOverride: subscriptions,
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const CalendarExportScreen()),
      );
    }
  }

  /// 財布・口座の管理画面を開く
  void _openWallets() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const WalletManagementScreen()),
    );
  }

  /// アプリロック（パスコード・生体認証）設定画面を開く
  void _openAppLockSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AppLockSettingsScreen()),
    );
  }

  /// 文字サイズ設定画面を開く
  void _openTextScaleSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => TextScaleSettingsScreen(
          currentScale: widget.textScale ?? 1.0,
          onScaleChanged: widget.onScaleChanged ?? (_) {},
        ),
      ),
    );
  }

  /// 動きを減らす設定画面を開く
  void _openReduceMotionSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReduceMotionSettingsScreen(
          initial: widget.reduceMotion ?? ReduceMotionSetting.system,
          onChanged: widget.onReduceMotionChanged,
        ),
      ),
    );
  }

  /// 通知設定画面を開く。
  ///
  /// 保存後に [NotificationService.scheduleDailyReminder] を実行し、
  /// 変更した設定を即座に通知スケジュールへ反映する（id=1 の同一通知を置換）。
  void _openNotificationSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NotificationSettingsScreen(
          // 通知権限の要求（Android 13+ は要求しないと通知が出ない）。
          permissionRequester: PlatformNotificationPermissionRequester(),
          // 静穏時間（おやすみモード）への導線。
          quietHoursScreenBuilder: (_) => const QuietHoursSettingsScreen(),
          onSaved: (settings) async {
            try {
              await NotificationService().scheduleDailyReminder(
                guard: const QuietHoursRepositoryGuard(
                  SharedPreferencesQuietHoursRepository(),
                ),
              );
            } catch (e) {
              // プラットフォームチャネルが無い環境（試練等）では例外になり得る。
              appLog.warn('scheduleDailyReminder failed', e);
            }
          },
        ),
      ),
    );
  }

  Future<void> _openSummary() async {
    // 収入リポジトリは SharedPreferences 未初期化環境で失敗し得るため、
    // _openIncomeAnalysis と同じ形で Noop へフォールバックする。
    IncomeRepository repo;
    try {
      repo = await _getIncomeRepository();
    } catch (_) {
      repo = const NoopIncomeRepository();
    }
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SummaryScreen(
          closingDayLoader: const SharedPreferencesClosingDayRepository().load,
          incomeRepository: repo,
        ),
      ),
    );
  }

  /// 支出の異常検知画面を開く
  void _openExpenseAnomaly() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExpenseAnomalyScreen(
          repository: SupabaseExpenseRepository(
            cloudStore: CloudSyncService(client: SupabaseProvider.client),
            userIdProvider: () => SupabaseProvider.currentUserId,
          ),
        ),
      ),
    );
  }

  /// バックアップと復元画面を開く
  void _openBackup() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const BackupScreen()),
    );
  }

  /// 設定ハブ画面を開く（散在する設定画面への導線を1画面に集約）。
  void _openSettingsHub() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsHubScreen(
          currentTextScale: widget.textScale ?? 1.0,
          onTextScaleChanged: widget.onScaleChanged,
          onToggleTheme: widget.onToggleTheme,
        ),
      ),
    );
  }

  /// 「アプリについて」画面を開く
  void _openAbout() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AboutScreen()),
    );
  }

  /// 資産推移（残高・月次純資産の累積トラッキング）画面を開く
  void _openAssetTrend() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AssetTrendScreen()),
    );
  }

  void _openCollaborationDashboard() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => CollaborationDashboardScreen(player: _player)));
  }

  /// キャリアコーチ（弁財天アドバイザー）講評画面を開く
  void _openCareerCoach() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CareerCoachScreen(
          reviewData: CareerCoachReviewData(
            weeklyIncome: _player.hp,
            weeklyExpenditure: _monthlyExpenditure,
            monthlyExpenditure: _monthlyExpenditure,
            guardian: _player.advisor ?? Advisor.benzaiten,
          ),
        ),
      ),
    );
  }

  /// 収入入力画面 — v2.0刷新: 残高調整不可を解決する入口
  ///
  /// IncomeInputScreen で記録した収入を PlayerModel.addHp で加算し、
  /// 即座に状態反映＋永続化する。これによりホームの残高表示が更新される。
  Future<void> _openIncomeInput() async {
    final result = await Navigator.of(context).push<IncomeResult>(
      MaterialPageRoute(
        builder: (_) => IncomeInputScreen(player: _player),
      ),
    );
    if (result != null && mounted) {
      setState(() => _player = result.updatedPlayer);
      _persistState();
      // 収入明細を永続化（分析用・失敗は無視）
      _recordIncomeDetail(result.amount, result.source, result.note);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('💰 収入を記録しました: ¥${result.amount}（${result.source}）'),
        ),
      );
    }
  }

  /// 収入明細（IncomeEntry）をリポジトリ経由で保存する（fire-and-forget）。
  ///
  /// 保存失敗でも収入記録フローを妨げないよう防御する。
  void _recordIncomeDetail(int amount, String source, String note) {
    () async {
      final service = IncomeEntryRecordingService(
        repository: await _getIncomeRepository(),
      );
      // fire-and-forget: 失敗は service 内で null に丸められる
      await service.record(amount: amount, source: source, note: note);
    }();
  }

  /// 収入明細の保存先リポジトリを取得する。
  ///
  /// [incomeRepository] が注入されていればそれを用い、null なら
  /// SharedPreferences（income_entries）を遅延初期化する。
  Future<IncomeRepository> _getIncomeRepository() async {
    if (widget.incomeRepository != null) return widget.incomeRepository!;
    return _incomeRepository ??= SharedPreferencesIncomeRepository(
      await SharedPreferences.getInstance(),
    );
  }

  /// 収入明細を [LoadResult] で取得する（読込失敗を0件へ丸めない）。
  ///
  /// リポジトリ自体の取得失敗（SharedPreferences 未初期化等）も
  /// Noop へ黙って倒さず failure として返す。
  Future<LoadResult<List<IncomeEntry>>> _loadIncomeEntries() async {
    IncomeRepository repo;
    try {
      repo = await _getIncomeRepository();
    } catch (e) {
      return LoadResult<List<IncomeEntry>>.failure(
        '収入の記録を読み込めませんでした',
        cause: e,
      );
    }
    return repo.tryFetchAll();
  }

  /// 収入分析画面 — 収入源別の内訳と構成比を可視化する。
  ///
  /// 読込は画面側の [LoadState] に委ね、失敗時は「0円」ではなく
  /// 失敗表示（再試行可）を出す。
  void _openIncomeAnalysis() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => IncomeAnalysisScreen(loader: _loadIncomeEntries),
      ),
    );
  }

  bool get _canUseUraMode => _player.levelStage == LevelStage.kuu;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      key: AppKeys.mainScreen,
      appBar: AppBar(
        title: const Text('打ち出の小槌'),
        centerTitle: true,
        backgroundColor: _isUraMode ? colorScheme.surface : null,
        foregroundColor: _isUraMode ? colorScheme.onSurface : null,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: '🎯 目標'),
            Tab(text: '📜 試練'),
            Tab(text: '🛡️ 加護'),
          ],
        ),
      ),
      body: WashiBackground(
        child: PinchZoneOverlay(
          isPinchState: _player.isPinchState,
          child: Column(
            children: [
              // 固定ヘッダー部
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: GoalSpendingGauge(
                  monthlyBudget: _budgetAmount,
                  totalSpent: _monthlyExpenditure,
                  remainingDays: _displayBudget.remainingDays,
                  onTapBudget: _budgetAmount == 0 ? _openBudgetSettings : null,
                ),
              ),
              // 支出ペースと月末着地予測（予算設定済みのみ）
              if (_spendingPace.isBudgetSet)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: SpendingPaceWidget(pace: _spendingPace),
                ),
              // 警告バナー
              if (_player.isPinchState)
                PinchZoneWarningBanner(player: _player),
              if (_budgetAmount > 0 && _monthlyExpenditure >= _budgetAmount * _warningThreshold)
                BudgetWarningBanner(
                  spentAmount: _monthlyExpenditure,
                  budgetAmount: _budgetAmount,
                  ratio: _budgetAmount > 0 ? _monthlyExpenditure / _budgetAmount : 0.0,
                  threshold: _warningThreshold,
                ),
              // タブコンテンツ
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildGoalTab(colorScheme),
                    _buildQuestTab(colorScheme),
                    _buildGuardianTab(colorScheme),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: SemanticHelper.interactive(
        testId: 'main_btn_record_expense',
        label: '支出を記録',
        child: FloatingActionButton(
          onPressed: _openQuickOffering,
          tooltip: '支出を記録',
          child: const Icon(Icons.edit_note),
        ),
      ),
    );
  }

  /// 🎯 目標タブ
  ///
  /// v2.0刷新: 6つの独立した全幅ボタンを2列のコンパクトグリッドに再構成。
  /// 視覚ノイズを減らし、一画面により多くの情報を高密度に配置する。
  Widget _buildGoalTab(ColorScheme colorScheme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // HPバー（残高）— v2.0刷新: 収入記録の結果を即座に視覚確認できるよう配置
        HpBarWidget(
          player: _player,
          budgetAmount: _budgetAmount,
          monthlyExpenditure: _monthlyExpenditure,
        ),
        const SizedBox(height: 16),
        // EXPゲージ（コンパクト）
        const SizedBox(height: 4),
        ExpGaugeWidget(player: _player),
        const SizedBox(height: 16),
        // クイックリンク — 2列グリッドで情報密度向上
        _buildQuickLinkGrid(colorScheme),
        // 裏面モードリンク
        if (_canUseUraMode) ...[
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _toggleUraMode,
            icon: Icon(_isUraMode ? Icons.wb_sunny : Icons.nights_stay),
            label: Text(_isUraMode ? '表モードに戻る' : '🌌 マスター領域'),
          ),
          if (_isUraMode) ...[
            const SizedBox(height: 12),
            const AnalysisChartWidget(key: Key('analysisChart'), isVisible: true),
            const SizedBox(height: 12),
            const PeriodComparisonSummary(key: Key('periodComparisonSummary')),
          ],
        ],
      ],
    );
  }

  /// 📜 試練タブ
  Widget _buildQuestTab(ColorScheme colorScheme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // 🔮 守護神 簡易表示
        _buildGuardianBlessingLine(colorScheme),
        const SizedBox(height: 12),
        // 試練カード
        _buildTrialCard(colorScheme),
        const SizedBox(height: 16),
        // デイリークエスト
        _buildDailyQuestSection(colorScheme),
        const SizedBox(height: 16),
        // 週次クエスト
        _buildWeeklyQuestSection(colorScheme),
      ],
    );
  }

  /// 🛡️ 加護タブ
  Widget _buildGuardianTab(ColorScheme colorScheme) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (_player.advisor != null) ...[
          // 守護神カード
          _buildAdvisorDetailCard(colorScheme),
          const SizedBox(height: 16),
        ] else
          _buildAdvisorContractPrompt(colorScheme),
        // テーマ切替
        if (widget.onToggleTheme != null)
          IconButton(
            icon: Icon(widget.themeIcon),
            tooltip: 'テーマ切替',
            onPressed: widget.onToggleTheme,
          ),
        // 開眼段階
        _buildLevelBadgeCompact(colorScheme),
      ],
    );
  }

  /// v2.0刷新: 全幅ボタン群を2列のコンパクトグリッドに集約し、
  /// 視覚ノイズを減らしつつ一画面での情報密度を上げる。
  Widget _buildQuickLinkGrid(ColorScheme colorScheme) {
    final links = <_QuickLink>[
      _QuickLink('💰 収入を記録', _openIncomeInput),
      _QuickLink('📈 収入分析', _openIncomeAnalysis),
      _QuickLink('💵 予算を設定', _openBudgetSettings),
      _QuickLink('🏆 実績', _openAchievementList),
      _QuickLink('🎯 貯蓄目標', _openGoalList),
      _QuickLink('📋 取引履歴', _openTransactionHistory),
      _QuickLink('📥 CSV取り込み', _openCsvImport),
      _QuickLink('📤 CSV書き出し', _openCsvExport),
      _QuickLink('🔁 定期取引', _openRecurringTransaction),
      _QuickLink('🧾 分割払い', _openInstallment),
      _QuickLink('📅 支払い予定', _openUpcomingBilling),
      _QuickLink('🔄 サブスク', _openSubscription),
      _QuickLink('👛 財布・口座', _openWallets),
      _QuickLink('📊 支出分析', _openSummary),
      _QuickLink('🚨 支出の異常検知', _openExpenseAnomaly),
      _QuickLink('📈 資産推移', _openAssetTrend),
      _QuickLink('🔗 アプリ連携', _openCollaborationDashboard),
      _QuickLink('🧘 キャリアコーチ', _openCareerCoach),
      _QuickLink('🔒 アプリロック', _openAppLockSettings),
      _QuickLink('🔠 文字サイズ', _openTextScaleSettings),
      _QuickLink('🧘 動きを減らす', _openReduceMotionSettings,
          testIdSuffix: 'reduce_motion'),
      _QuickLink('🔔 通知設定', _openNotificationSettings),
      _QuickLink('💾 バックアップ', _openBackup),
      _QuickLink('ℹ️ アプリについて', _openAbout),
      _QuickLink('📅 支払いを書き出す', _openCalendarExport),
      _QuickLink('⚙️ 設定', _openSettingsHub, testIdSuffix: 'settings'),
    ];
    // 既存リンクの Semantic testId（btn_quick_link_<index>）を不変に保つため、
    // 明示IDを持つリンクは連番を消費しない。
    final testIds = <String>[];
    var plainIndex = 0;
    for (final link in links) {
      testIds.add(link.testIdSuffix ?? '${plainIndex++}');
    }
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 2.6,
      children: [
        for (var i = 0; i < links.length; i++)
          SemanticHelper.interactive(
            testId: SemanticHelper.createTestId('btn_quick_link', testIds[i]),
            label: links[i].label,
            child: OutlinedButton(
              onPressed: links[i].onTap,
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.centerLeft,
              ),
              child: Text(links[i].label, style: const TextStyle(fontSize: 13)),
            ),
          ),
      ],
    );
  }

  Widget _buildAdvisorDetailCard(ColorScheme colorScheme) {
    final advisor = _player.advisor!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(advisor.emoji, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(advisor.label, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: colorScheme.onSurface)),
            const SizedBox(height: 4),
            Text(advisor.domain, style: TextStyle(color: colorScheme.outline)),
            const SizedBox(height: 8),
            Text(advisor.role, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colorScheme.onSurface), textAlign: TextAlign.center),
            const SizedBox(height: 6),
            // 加護（機能的影響）
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.amber.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.withValues(alpha: 0.35)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, size: 14, color: Colors.amber),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(advisor.blessing, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.amber.shade800)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text('講評: ${advisor.trialStyle}', style: TextStyle(fontSize: 11, color: colorScheme.outline)),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _player.isInCooldown ? null : _openGuardianSwitch,
              icon: const Icon(Icons.swap_horiz, size: 16),
              label: Text(_player.isInCooldown ? '守護神切替 (あと${_player.remainingCooldown!.inDays}日)' : '守護神切替',
                  style: const TextStyle(fontSize: 13)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdvisorContractPrompt(ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text('🔮', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text('まだ守護神と契約していません', style: TextStyle(fontSize: 16, color: colorScheme.onSurface)),
            const SizedBox(height: 12),
            SemanticHelper.interactive(
              testId: 'main_btn_contract_advisor',
              label: '守護神と契約する',
              child: ElevatedButton.icon(
                onPressed: _openAdvisorSelection,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('守護神と契約する'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuardianBlessingLine(ColorScheme colorScheme) {
    final advisor = _player.advisor;
    if (advisor == null) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.amber.withValues(alpha: 0.1), Colors.amber.withValues(alpha: 0.05)]),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Text('🔮', style: TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Expanded(child: Text('${advisor.emoji} ${advisor.label}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(6)),
            child: Text(advisor.expMultiplierText, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.amber)),
          ),
        ],
      ),
    );
  }

  Widget _buildTrialCard(ColorScheme colorScheme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              const Text('📜 試練', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const Spacer(),
              if (_currentQuest?.isCompleted == true)
                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: colorScheme.primaryContainer, borderRadius: BorderRadius.circular(12)),
                    child: Text('完了', style: TextStyle(fontSize: 12, color: colorScheme.onPrimaryContainer))),
            ]),
            const SizedBox(height: 8),
            if (_player.advisor == null) ...[
              Text('まだ守護神と契約していない', style: TextStyle(color: colorScheme.outline, fontSize: 12)),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _openAdvisorSelection, icon: const Icon(Icons.auto_awesome, size: 18), label: const Text('契約する'))),
            ] else if (_currentQuest != null) ...[
              Text(_currentQuest!.title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: colorScheme.onSurface)),
              const SizedBox(height: 4),
              Text(_currentQuest!.description, style: TextStyle(color: colorScheme.onSurfaceVariant, fontSize: 11)),
              const SizedBox(height: 8),
              SizedBox(width: double.infinity, child: OutlinedButton.icon(
                onPressed: _openTrialQuest,
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: Text(_currentQuest!.isCompleted ? '講評を確認' : '試練に臨む', style: const TextStyle(fontSize: 12)),
              )),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDailyQuestSection(ColorScheme colorScheme) {
    if (!_dailyQuestsLoaded) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: _dailyQuestNotifier,
      builder: (context, _) {
        final currentQuests = _dailyQuestNotifier.state?.quests ?? [];
        final allCompleted = _dailyQuestNotifier.isAllCompleted;
        return DailyQuestList(
          quests: currentQuests,
          isLoading: _dailyQuestNotifier.isLoading && currentQuests.isEmpty,
          errorMessage: _dailyQuestNotifier.errorMessage,
          onRetry: () => _loadDailyQuests(),
          allCompletedEffect: allCompleted ? QuestAchievementEffect(showAllComplete: true) : null,
          onQuestTap: (quest) {},
        );
      },
    );
  }

  /// 🗓 週次クエストセクション（読み込み完了までは描画しない）。
  Widget _buildWeeklyQuestSection(ColorScheme colorScheme) {
    if (!_weeklyQuestsLoaded) return const SizedBox.shrink();
    return WeeklyQuestSection(
      notifier: _weeklyQuestNotifier,
      onOpenSelection: _openWeeklyQuestSelection,
      onRetry: _loadWeeklyQuests,
    );
  }

  Widget _buildLevelBadgeCompact(ColorScheme colorScheme) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [colorScheme.secondaryContainer, colorScheme.tertiaryContainer]),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(children: [
        const Text('🧘', style: TextStyle(fontSize: 20)),
        const SizedBox(width: 8),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('開眼段階: ${_player.levelStage.label}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: colorScheme.onSecondaryContainer)),
          Text(_player.levelStage.description, style: TextStyle(fontSize: 11, color: colorScheme.onSecondaryContainer.withValues(alpha: 0.7))),
        ])),
      ]),
    );
  }
}

class _QuickLink {
  final String label;
  final VoidCallback onTap;

  /// 試練用の識別子接尾辞。null なら従来通りリストindex（既存Keyを不変に保つ）。
  final String? testIdSuffix;

  const _QuickLink(this.label, this.onTap, {this.testIdSuffix});
}
