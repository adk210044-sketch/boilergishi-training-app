import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// ボイラー技士試験 級ごとの開催回 (年度・月) の並び順 (新しい順)。
/// ソート・直近判定(無料枠)に使用。
///
/// 1級と2級では収録されている開催回(年度)が異なるため、examType ごとに
/// 別々のリストを持つ構造にしている。
///
/// 【運用ルール】 新しい試験回の問題データ (exam_questions.json) を追加した際は、
/// 必ず該当する級のリストの先頭に新しい年度を追加すること。
/// [ExamSessionInitializer.syncSessions] が起動の都度呼ばれ、
/// ・まだ ExamSessions テーブルに存在しない年度を自動で追加
/// ・直近2回 (kFreeExamCount) の isLatest / 全セッションの sortOrder を再計算
/// するため、既存ユーザーの端末にも新しい試験回が自動的に反映される。
/// (進捗データ: status/day/attempt/avgScore等は insertOnConflictUpdate が
/// 明示的に指定したカラムのみ更新する Drift の仕様により、一切上書きされない)

/// 1級ボイラー技士: 6回収録 (令和3年10月〜令和8年10月、令和6・7年は欠落)
const List<String> kYearOrderLv1NewestFirst = [
  '令和8年10月公表',
  '令和8年4月公表',
  '令和5年4月公表',
  '令和4年10月公表',
  '令和4年4月公表',
  '令和3年10月公表',
];

/// 2級ボイラー技士: 10回収録 (令和4年4月〜令和8年10月、半年ごと)
const List<String> kYearOrderLv2NewestFirst = [
  '令和8年10月公表',
  '令和8年4月公表',
  '令和7年10月公表',
  '令和7年4月公表',
  '令和6年10月公表',
  '令和6年4月公表',
  '令和5年10月公表',
  '令和5年4月公表',
  '令和4年10月公表',
  '令和4年4月公表',
];

/// examType ("lv1"/"lv2") に対応する年度順リストを返す。
List<String> yearOrderForExamType(String examType) {
  return examType == 'lv1' ? kYearOrderLv1NewestFirst : kYearOrderLv2NewestFirst;
}

const int kFreeExamCount = 2; // 直近2回分は無料

String _labelFromYear(String year) {
  // "令和6年10月公表" -> "令和6年 10月"
  final m = RegExp(r'令和(\d+)年(\d+)月').firstMatch(year);
  if (m == null) return year;
  return '令和${m.group(1)}年 ${m.group(2)}月';
}

String _idFromYear(String year) {
  // "令和6年10月公表" -> "r6_10"
  final m = RegExp(r'令和(\d+)年(\d+)月').firstMatch(year);
  if (m == null) return year;
  final month = m.group(2)!.padLeft(2, '0');
  return 'r${m.group(1)}_$month';
}

/// Questions テーブルの実データから ExamSessions を生成・同期する。
/// 新規インストール時は全件作成、既存インストールでは不足分のみ追加し、
/// isLatest / sortOrder を常に最新の年度順リストに合わせて更新する。
/// 1級・2級はそれぞれ異なる開催回リストを持つため、examType ごとに
/// 個別の年度順リストを参照する。
class ExamSessionInitializer {
  final AppDatabase db;
  ExamSessionInitializer(this.db);

  /// 後方互換のためのエイリアス。
  Future<void> initIfNeeded() => syncSessions();

  Future<void> syncSessions() async {
    for (final examType in ['lv1', 'lv2']) {
      final questions = await (db.select(
        db.questions,
      )..where((t) => t.examType.equals(examType))).get();
      if (questions.isEmpty) continue;

      final byYear = <String, List<Question>>{};
      for (final q in questions) {
        byYear.putIfAbsent(q.year, () => []).add(q);
      }

      final yearOrder = yearOrderForExamType(examType);
      for (var i = 0; i < yearOrder.length; i++) {
        final year = yearOrder[i];
        final qs = byYear[year];
        if (qs == null || qs.isEmpty) continue;

        final id = '${_idFromYear(year)}_$examType';
        final isLatest = i < kFreeExamCount;

        // 新規行の作成、または isLatest/sortOrder/totalQ のみを更新。
        // (Companion.insert で指定していない進捗系カラムは Value.absent()
        //  となるため、insertOnConflictUpdate は既存行の進捗データを
        //  一切変更しない)
        await db
            .into(db.examSessions)
            .insertOnConflictUpdate(
              ExamSessionsCompanion.insert(
                id: id,
                year: year,
                label: _labelFromYear(year),
                examType: examType,
                totalQ: qs.length,
                isLatest: Value(isLatest),
                sortOrder: Value(i),
              ),
            );
      }
    }
  }
}
