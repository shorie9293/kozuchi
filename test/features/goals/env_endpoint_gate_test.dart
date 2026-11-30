import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kozuchi/core/infrastructure/env.dart';
import 'package:kozuchi/features/goals/data/local_goal_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 本番ビルドが「静かに localhost:8080 を叩く」回帰を防ぐ門。
///
/// 判定は純粋（widget不要）:
/// (a) 宛先未設定なら OrNull は null、旧ゲッターの既定は後方互換で存置
/// (b) lib/ 配下に localhost を含むファイルが増えていないこと
/// (c) LocalGoalService が空の永続領域で空一覧を返すこと
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('(a) Env の宛先判定', () {
    setUpAll(() {
      // flutter_dotenv 5.2.1 は未初期化だと `dotenv.env` で例外を投げるため、
      // 「キーが1つも無い .env」を読み込んだ状態を作る。
      dotenv.testLoad(fileInput: '');
    });

    test('キー未設定なら OrNull は両方 null、旧ゲッターは localhost 既定を温存', () {
      expect(Env.goalsApiUrlOrNull, isNull);
      expect(Env.weeklyReportApiUrlOrNull, isNull);

      // 後方互換の明文化: 既存の getter は従来どおり localhost を返す。
      expect(Env.goalsApiUrl, 'http://localhost:8080');
      expect(Env.weeklyReportApiUrl, 'http://localhost:8080');
    });

    test('開発用ホストは isDevOrLoopbackUrl が true、本番URLは false', () {
      for (final url in <String?>[
        null,
        '',
        '   ',
        'http://localhost:8080',
        'http://localhost',
        'http://127.0.0.1:8080',
        'https://0.0.0.0:443',
        'http://[::1]:8080',
        'http://10.0.2.2:8080',
        'localhost:8080/api',
      ]) {
        expect(Env.isDevOrLoopbackUrl(url), isTrue, reason: '$url は開発用のはず');
      }

      for (final url in <String>[
        'https://kozuchi.example.com',
        'https://api.kozuchi.example.com:8443/api',
        'http://192.168.1.20:8080',
      ]) {
        expect(Env.isDevOrLoopbackUrl(url), isFalse, reason: '$url は本番用のはず');
      }
    });
  });

  group('(b) localhost 残存のラチェット', () {
    /// 既存の残存箇所（今回のスコープ外）。新規混入はここに無い限り赤になる。
    ///
    /// 残存・要フォロー:
    /// - transaction_service.dart / csv_export_service.dart /
    ///   drive_upload_service.dart : 既定 baseUrl が http://localhost:8080 のまま
    ///   （旧API。UI からは外れているが、既定値の除去は別タスク）
    /// - csv_export_screen.dart / local_csv_export_service.dart /
    ///   transaction_history_page.dart / transaction_controller.dart :
    ///   コメント・@Deprecated 文言に localhost の記述が残るのみ（挙動なし）
    const allowlist = <String>{
      'lib/core/infrastructure/env.dart',
      'lib/features/transaction_history/data/transaction_service.dart',
      'lib/features/transaction_history/presentation/screens/transaction_history_page.dart',
      'lib/features/transaction_history/presentation/state/transaction_controller.dart',
      'lib/features/csv_export/data/csv_export_service.dart',
      'lib/features/csv_export/data/drive_upload_service.dart',
      'lib/features/csv_export/presentation/screens/csv_export_screen.dart',
      'lib/features/csv_export/domain/local_csv_export_service.dart',
    };

    test('lib/ 配下で localhost を含む .dart は既知の残存箇所だけ', () {
      final libDir = Directory('lib');
      if (!libDir.existsSync()) {
        fail('lib/ が見つかりません（カレント: ${Directory.current.path}）。'
            'パッケージルートで flutter test を実行すること。');
      }

      final offenders = <String>[];
      for (final entity in libDir.listSync(recursive: true)) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final normalized = entity.path.replaceAll(r'\', '/');
        String content;
        try {
          content = entity.readAsStringSync();
        } catch (e) {
          fail('$normalized の読み込みに失敗しました: $e');
        }
        if (!content.toLowerCase().contains('localhost')) continue;
        final relative =
            normalized.startsWith('lib/') ? normalized : 'lib/$normalized';
        if (!allowlist.contains(relative)) offenders.add(relative);
      }

      expect(
        offenders,
        isEmpty,
        reason: '本番宛先の localhost 混入は禁止。'
            '意図的に残すなら allowlist に「残存・要フォロー」として追記すること: '
            '${offenders.join(', ')}',
      );
    });
  });

  group('(c) LocalGoalService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
    });

    test('空の永続領域では listGoals が空一覧を返す', () async {
      final service = LocalGoalService();

      final response = await service.listGoals();

      expect(response.goals, isEmpty);
      expect(response.total, 0);
    });

    test('存在しないIDの getGoal は分かりやすい例外を投げる', () async {
      final service = LocalGoalService();

      await expectLater(
        service.getGoal('missing-id'),
        throwsA(isA<GoalNotFoundException>()),
      );
    });
  });
}
