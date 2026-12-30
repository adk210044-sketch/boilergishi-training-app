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
/// ## Google フォームの設定方法
/// 1. 本アプリ(ボイラー技士合格トレーニング)専用の Google フォームを新規作成する
///    (参考: 他アプリ「過去問ジム」の問題・解説の誤り報告フォームを複製して流用可)。
/// 2. フォームに以下の質問項目を、下記と同じ順番・種類で作成する:
///    - 問題番号 (記述式)
///    - 機能 (ラジオボタン): 問題演習 / 模擬試験
///    - 選択肢の番号 (記述式 · 任意)
///    - 誤りの場所 (ラジオボタン): 問題文 / 選択肢 / 正解 / その他
///    - 受験区分 (ラジオボタン): 1級 / 2級
///    - アプリのバージョン (記述式)
///    - OS (ラジオボタン): iOS / Android
///    - 詳しい内容(任意) (記述式 · 段落 · 任意)
/// 3. フォームの「回答」タブではなく「質問」タブで、各質問の「︙」メニューから
///    「事前入力したURLを取得」→ 適当にダミー値を入れて生成されたURLから、
///    `entry.XXXXXXXXXX=` の形式で各質問のエントリIDを確認する。
/// 4. 確認した8個のエントリIDを、下記の `_entry*` 定数に設定する。
/// 5. フォームのURL (`https://docs.google.com/forms/d/e/XXXX/viewform`) の
///    `XXXX` 部分を `_formId` に設定する。
class ErrorReportService {
  ErrorReportService._();
  static final ErrorReportService instance = ErrorReportService._();

  // TODO: 本アプリ専用の Google フォームを作成したら、以下の値を差し替えること。
  static const String _formId = 'REPLACE_WITH_YOUR_FORM_ID';

  // 各質問のエントリID (Google フォームの「事前入力したURLを取得」から確認する)
  static const String _entryQuestionId = 'entry.1000000001'; // 問題番号
  static const String _entryFeature = 'entry.1000000002'; // 機能
  static const String _entryChoiceNumber = 'entry.1000000003'; // 選択肢の番号
  static const String _entryErrorLocation = 'entry.1000000004'; // 誤りの場所
  static const String _entryExamType = 'entry.1000000005'; // 受験区分
  static const String _entryAppVersion = 'entry.1000000006'; // アプリのバージョン
  static const String _entryOs = 'entry.1000000007'; // OS
  static const String _entryDetail = 'entry.1000000008'; // 詳しい内容(任意)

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
