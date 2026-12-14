import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/widgets/client_page.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/default_form_field.dart';
import '../../../../core/widgets/qader_design.dart';
import 'hiring_widgets.dart';

/// The questions asked before stopping something: put hiring on hold,
/// cancel it, skip a scheduled interview or turn the talent down. [key] names
/// the copy keys (`hiring_<key>_title`...).
enum HiringQuestion {
  hold(HiringTone.warning, Icons.pause, 'keep_hiring'),
  cancel(HiringTone.danger, Icons.cancel, 'keep_hiring'),
  cantAttend(HiringTone.warning, Icons.event_busy, 'keep_interview'),
  reject(HiringTone.danger, Icons.person_remove, 'keep_talent');

  const HiringQuestion(this.tone, this.icon, this.keepKey);
  final HiringTone tone;
  final IconData icon;
  final String keepKey;
  String get key => switch (this) {
    hold => 'hold',
    cancel => 'cancel',
    cantAttend => 'cant_attend',
    reject => 'reject',
  };
}

/// Asks [question] with an optional reason; [notice] is what it stops
/// ("Interview — Jun 18, 2025 at 2:00 PM"). Gives the reason (maybe empty)
/// when confirmed, `null` when the client keeps things as they are.
Future<String?> showHiringQuestion(
  BuildContext context,
  HiringQuestion question, {
  String? notice,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  backgroundColor: Colors.white,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
  ),
  builder: (_) => _QuestionSheet(question: question, notice: notice),
);

class _QuestionSheet extends StatefulWidget {
  const _QuestionSheet({required this.question, required this.notice});
  final HiringQuestion question;
  final String? notice;
  @override
  State<_QuestionSheet> createState() => _QuestionSheetState();
}

class _QuestionSheetState extends State<_QuestionSheet> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final question = widget.question;
    final tone = question.tone;
    String t(String suffix) =>
        'hiring_${question.key}_$suffix'.tr(context: context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: CircleAvatar(
                radius: 20,
                backgroundColor: tone.background,
                child: Icon(question.icon, size: 20, color: tone.foreground),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              t('title'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),
            Text(
              t('body'),
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                height: 1.5,
                color: AppColors.neutral600,
              ),
            ),
            const SizedBox(height: 16),
            if (question == HiringQuestion.cantAttend)
              HiringCard(
                padding: const EdgeInsets.all(12),
                color: AppColors.neutral100,
                border: AppColors.neutral100,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(widget.notice ?? '', style: hiringValue),
                      ),
                      HiringChip(
                        t('chip'),
                        background: AppColors.red50,
                        foreground: AppColors.red600,
                      ),
                    ],
                  ),
                ],
              )
            else if (question == HiringQuestion.cancel || widget.notice != null)
              HiringNotice(
                tone: tone,
                icon: Icons.priority_high,
                title: t('warning'),
                body: question == HiringQuestion.hold
                    ? widget.notice
                    : t('warning_body'),
              ),
            const SizedBox(height: 16),
            DefaultFormField(
              compact: true,
              controller: _reason,
              label: t('reason'),
              hint: t('reason_hint'),
              textStyle: ClientField.text.copyWith(fontSize: 12),
              hintStyle: ClientField.hint.copyWith(fontSize: 12),
              contentPadding: ClientField.padding,
              maxLines: 4,
              inputFormatters: [LengthLimitingTextInputFormatter(2000)],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DefaultButton.compact(
                    height: 44,
                    isOutlined: true,
                    color: AppColors.neutral300,
                    textColor: QaderDesign.ink,
                    text: 'hiring_${question.keepKey}'.tr(context: context),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DefaultButton.compact(
                    height: 44,
                    color: question.tone == HiringTone.danger
                        ? AppColors.red600
                        : AppColors.orange500,
                    text: t('confirm'),
                    onPressed: () => Navigator.pop(context, _reason.text),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
