import 'package:flutter/material.dart';

import '../../core/theme/zen_tokens.dart';
import '../../data/models/quiz_question.dart';
import '../../data/services/error_report_service.dart';
import '../../widgets/zen_widgets.dart';

/// 誤り報告 (ZenReportError) — 誤りの場所選択 + 詳しい内容(任意) ボトムシート
///
/// 誤りの場所:
///  - 問題文
///  - 選択肢
///  - 正解
///  - その他
///
/// 詳しい内容は自由記述(任意)。
/// ユーザーのメールアドレス等は収集せず、Googleフォームへ直接送信する。
Future<void> showReportErrorSheet(
  BuildContext context, {
  required QuizQuestion question,
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: ZenColors.ink.withValues(alpha: 0.5),
    isScrollControlled: true,
    builder: (context) => _ReportErrorSheetContent(question: question),
  );
}

class _ReportErrorSheetContent extends StatefulWidget {
  final QuizQuestion question;

  const _ReportErrorSheetContent({required this.question});

  @override
  State<_ReportErrorSheetContent> createState() =>
      _ReportErrorSheetContentState();
}

enum _SheetStatus { selecting, sending, sent, error }

class _ReportErrorSheetContentState extends State<_ReportErrorSheetContent> {
  static const locations = [
    ('問題文', Icons.description_outlined),
    ('選択肢', Icons.list_alt_outlined),
    ('正解', Icons.help_outline),
    ('その他', Icons.chat_bubble_outline),
  ];

  final TextEditingController _detailController = TextEditingController();
  final TextEditingController _choiceNumberController = TextEditingController();

  _SheetStatus _status = _SheetStatus.selecting;
  String? _selectedLocation;

  @override
  void dispose() {
    _detailController.dispose();
    _choiceNumberController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_selectedLocation == null) return;
    setState(() => _status = _SheetStatus.sending);
    try {
      await ErrorReportService.instance.submitReport(
        question: widget.question,
        errorLocation: _selectedLocation!,
        detail: _detailController.text,
        choiceNumber: _choiceNumberController.text,
      );
      if (mounted) setState(() => _status = _SheetStatus.sent);
    } catch (_) {
      if (mounted) setState(() => _status = _SheetStatus.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ZenColors.card,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(
        28,
        12,
        28,
        28 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 20),
                  decoration: BoxDecoration(
                    color: ZenColors.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              _buildBody(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_status) {
      case _SheetStatus.sent:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ZenColors.accentSoft,
              ),
              child: const Icon(Icons.check, size: 34, color: ZenColors.accent),
            ),
            const SizedBox(height: 16),
            const Text(
              '報告フォームを開きました',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: ZenColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'ブラウザで開いたフォームの内容をご確認のうえ、\n「送信」ボタンを押して報告を完了してください。\n貴重なご指摘をお寄せいただき、誠にありがとうございます。',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: ZenColors.inkSub,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: ZenColors.line),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(ZenColors.radiusBtn),
                  ),
                ),
                child: const Text(
                  '閉じる',
                  style: TextStyle(fontSize: 14, color: ZenColors.ink),
                ),
              ),
            ),
          ],
        );

      case _SheetStatus.error:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: ZenColors.wrongSoft,
              ),
              child: const Icon(
                Icons.error_outline,
                size: 34,
                color: ZenColors.wrong,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'フォームを開けませんでした',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: ZenColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '通信環境をご確認のうえ、\nもう一度お試しください。',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: ZenColors.inkSub,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
            ZenPrimaryButton(label: 'もう一度開く', onPressed: _send),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: ZenColors.line),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(ZenColors.radiusBtn),
                  ),
                ),
                child: const Text(
                  'キャンセル',
                  style: TextStyle(fontSize: 14, color: ZenColors.ink),
                ),
              ),
            ),
          ],
        );

      case _SheetStatus.sending:
        return const SizedBox(
          height: 160,
          child: Center(
            child: CircularProgressIndicator(color: ZenColors.accent),
          ),
        );

      case _SheetStatus.selecting:
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '誤りを見つけましたか？',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: ZenColors.ink,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'どこに誤りがあったか選んでください。\nメールアドレス等の情報は収集されません。',
              style: TextStyle(
                fontSize: 12,
                color: ZenColors.inkSub,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 16),
            Text('誤りの場所', style: ZenText.kicker(letterSpacing: 1.2)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: locations.map((loc) {
                final selected = _selectedLocation == loc.$1;
                return GestureDetector(
                  onTap: () => setState(() => _selectedLocation = loc.$1),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: selected ? ZenColors.accentSoft : ZenColors.bg,
                      borderRadius: BorderRadius.circular(ZenColors.radiusBtn),
                      border: Border.all(
                        color: selected ? ZenColors.accent : ZenColors.line,
                        width: selected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          loc.$2,
                          size: 16,
                          color: selected
                              ? ZenColors.accentDeep
                              : ZenColors.inkSub,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          loc.$1,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: selected
                                ? ZenColors.accentDeep
                                : ZenColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            if (_selectedLocation == '選択肢') ...[
              const SizedBox(height: 16),
              Text(
                '誤りがあった選択肢の番号(任意)',
                style: ZenText.kicker(letterSpacing: 1.2),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _choiceNumberController,
                keyboardType: TextInputType.number,
                maxLength: 2,
                decoration: InputDecoration(
                  counterText: '',
                  hintText: '例: 3',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: ZenColors.inkMute,
                  ),
                  filled: true,
                  fillColor: ZenColors.bg,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ZenColors.radiusBtn),
                    borderSide: const BorderSide(color: ZenColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ZenColors.radiusBtn),
                    borderSide: const BorderSide(color: ZenColors.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(ZenColors.radiusBtn),
                    borderSide: const BorderSide(color: ZenColors.accent),
                  ),
                ),
                style: const TextStyle(fontSize: 14, color: ZenColors.ink),
              ),
            ],
            const SizedBox(height: 16),
            Text('詳しい内容(任意)', style: ZenText.kicker(letterSpacing: 1.2)),
            const SizedBox(height: 8),
            TextField(
              controller: _detailController,
              maxLines: 3,
              maxLength: 500,
              decoration: InputDecoration(
                hintText: 'どのように間違っていたか、具体的に教えてください',
                hintStyle: const TextStyle(
                  fontSize: 13,
                  color: ZenColors.inkMute,
                ),
                filled: true,
                fillColor: ZenColors.bg,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(ZenColors.radiusBtn),
                  borderSide: const BorderSide(color: ZenColors.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(ZenColors.radiusBtn),
                  borderSide: const BorderSide(color: ZenColors.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(ZenColors.radiusBtn),
                  borderSide: const BorderSide(color: ZenColors.accent),
                ),
              ),
              style: const TextStyle(fontSize: 14, color: ZenColors.ink),
            ),
            const SizedBox(height: 20),
            ZenPrimaryButton(
              label: '送信する',
              onPressed: _selectedLocation == null ? null : _send,
            ),
            const SizedBox(height: 4),
            Center(
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text(
                  'キャンセル',
                  style: TextStyle(fontSize: 13, color: ZenColors.inkMute),
                ),
              ),
            ),
          ],
        );
    }
  }
}
