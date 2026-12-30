import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

import '../models/quiz_question.dart';

/// 「誤りを見つけた」報告 (ErrorReport) — Google フォームへ送信
///
/// ユーザーのメールアドレス等の個人情報は一切収集しない。
/// 送信失敗時は例外を投げるが、UI側でハンドリングして
/// アプリの動作自体には影響を与えない。
///
/// ## Google フォーム
/// 「ボイラー技士 問題・解説の誤り報告」フォーム(本アプリ専用、過去問ジムの
/// フォームを複製して作成。受験区分の選択肢を 1級/2級 に変更済み)を使用する。
class ErrorReportService {
  ErrorReportService._();
  static final ErrorReportService instance = ErrorReportService._();

  static const String _formId =
      '1FAIpQLSdmL3JUusI6PAMUKscvfYdZB-_bVzcmwmSlcThIVY9S6294kg';

  // 各質問のエントリID
  static const String _entryQuestionId = 'entry.48836481'; // 問題番号
  static const String _entryFeature = 'entry.727339046'; // 機能
  static const String _entryChoiceNumber = 'entry.460755549'; // 選択肢の番号
  static const String _entryErrorLocation = 'entry.144052513'; // 誤りの場所
  static const String _entryExamType = 'entry.1971940313'; // 受験区分
  static const String _entryAppVersion = 'entry.1129682244'; // アプリのバージョン
  static const String _entryOs = 'entry.861368411'; // OS
  static const String _entryDetail = 'entry.1707597861'; // 詳しい内容(任意)

  Uri get _formUrl =>
      Uri.parse('https://docs.google.com/forms/d/e/$_formId/formResponse');

  /// [errorLocation] 誤りの場所: '問題文' / '選択肢' / '正解' / 'その他'
  /// [detail] 詳しい内容の自由記述 (任意)
  /// [choiceNumber] 誤りがあった選択肢の番号 (任意)
  Future<void> submitReport({
    required QuizQuestion question,
    required String errorLocation,
    String? detail,
    String? choiceNumber,
  }) async {
    try {
      String appVersion = '';
      try {
        final info = await PackageInfo.fromPlatform();
        appVersion = '${info.version}+${info.buildNumber}';
      } catch (_) {
        appVersion = 'unknown';
      }

      final examTypeLabel = question.examType == 'lv1' ? '1級' : '2級';
      final questionLabel = '${question.year} ${question.number}';
      final osLabel = defaultTargetPlatform == TargetPlatform.android
          ? 'Android'
          : 'iOS';

      final body = {
        _entryQuestionId: questionLabel,
        _entryFeature: '問題演習',
        if (choiceNumber != null && choiceNumber.isNotEmpty)
          _entryChoiceNumber: choiceNumber,
        _entryErrorLocation: errorLocation,
        _entryExamType: examTypeLabel,
        _entryAppVersion: appVersion,
        _entryOs: osLabel,
        if (detail != null && detail.trim().isNotEmpty)
          _entryDetail: detail.trim(),
      };

      final response = await http
          .post(_formUrl, body: body)
          .timeout(const Duration(seconds: 10));

      // Google フォームへの formResponse 送信は、成功時でも200番台以外の
      // ステータス(302等)を返す場合があるため、明確な失敗のみ例外とする。
      if (response.statusCode >= 400) {
        throw Exception('フォーム送信に失敗しました (HTTP ${response.statusCode})');
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('誤り報告の送信に失敗しました: $e');
      }
      rethrow;
    }
  }
}
