import 'package:flutter_dotenv/flutter_dotenv.dart';

/// 環境変数への型安全アクセス
///
/// .env ファイル（Git管理外）から読み出し。
/// main.dart で `await dotenv.load()` が完了した後に使用すること。
class Env {
  Env._();

  /// 開発機・ループバック・エミュレータを指すホスト名。
  ///
  /// これらを指すURLは「本番の宛先ではない」とみなす。
  static const List<String> _devHosts = <String>[
    'localhost',
    '127.0.0.1',
    '0.0.0.0',
    '::1',
    '10.0.2.2',
  ];

  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL'] ?? (throw Exception('SUPABASE_URL not set in .env'));

  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY'] ?? (throw Exception('SUPABASE_ANON_KEY not set in .env'));

  static String get achievementApiUrl =>
      dotenv.env['ACHIEVEMENT_API_URL'] ?? 'http://localhost:8100';

  /// 週間レポートAPIのベースURL（kozuchi server）
  ///
  /// 後方互換のため既定値（localhost）は存置。実運用の可否判断には
  /// [weeklyReportApiUrlOrNull] を使うこと。
  static String get weeklyReportApiUrl =>
      dotenv.env['WEEKLY_REPORT_API_URL'] ?? 'http://localhost:8080';

  /// 目標管理APIのベースURL（kozuchi server）
  ///
  /// 後方互換のため既定値（localhost）は存置。実運用の可否判断には
  /// [goalsApiUrlOrNull] を使うこと。
  static String get goalsApiUrl =>
      dotenv.env['GOALS_API_URL'] ?? 'http://localhost:8080';

  /// 本番で到達し得ない（開発用）URLかどうか。
  ///
  /// null・空・空白のみ、localhost / 127.0.0.1 / 0.0.0.0 / ::1 / 10.0.2.2 を
  /// 指すURLは true。判定不能なURLも安全側（true）に倒す。
  static bool isDevOrLoopbackUrl(String? url) {
    if (url == null) return true;
    final trimmed = url.trim();
    if (trimmed.isEmpty) return true;

    var authority = trimmed;
    final schemeIndex = authority.indexOf('://');
    if (schemeIndex >= 0) {
      authority = authority.substring(schemeIndex + 3);
    }
    // パス・クエリ・フラグメントを落とす
    final pathIndex = authority.indexOf(RegExp(r'[/?#]'));
    if (pathIndex >= 0) {
      authority = authority.substring(0, pathIndex);
    }
    // userinfo を落とす
    final atIndex = authority.lastIndexOf('@');
    if (atIndex >= 0) {
      authority = authority.substring(atIndex + 1);
    }

    String host = authority;
    if (host.startsWith('[')) {
      final closeIndex = host.indexOf(']');
      if (closeIndex > 0) host = host.substring(1, closeIndex);
    } else {
      final colonIndex = host.indexOf(':');
      if (colonIndex >= 0) host = host.substring(0, colonIndex);
    }
    host = host.toLowerCase();
    if (host.isEmpty) return true;

    return _devHosts.contains(host);
  }

  /// 設定済みかつ本番向けの週間レポートAPI URL。未設定・開発用なら null。
  static String? get weeklyReportApiUrlOrNull =>
      _configuredOrNull('WEEKLY_REPORT_API_URL');

  /// 設定済みかつ本番向けの目標管理API URL。未設定・開発用なら null。
  static String? get goalsApiUrlOrNull => _configuredOrNull('GOALS_API_URL');

  /// dotenv 未初期化でも例外を投げずに環境変数を読む。
  static String? _rawEnv(String key) {
    if (!dotenv.isInitialized) return null;
    return dotenv.env[key];
  }

  static String? _configuredOrNull(String key) {
    final raw = _rawEnv(key);
    if (isDevOrLoopbackUrl(raw)) return null;
    return raw!.trim();
  }
}
