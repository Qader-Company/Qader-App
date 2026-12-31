import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/default_form_field.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../../../core/widgets/text_direction_of.dart';
import '../../domain/entities/application_quiz.dart';
import 'quiz_parts.dart';

/// One question with its answer, and the way to the next and previous ones.
class QuizQuestionPage extends StatelessWidget {
  const QuizQuestionPage({
    super.key,
    required this.question,
    required this.index,
    required this.count,
    required this.answer,
    required this.onAnswer,
    required this.onGoTo,
  });
  final QuizQuestion question;
  final int index, count;
  final Object? answer;
  final ValueChanged<Object?> onAnswer;

  /// Goes to a question; [count] is the review page.
  final ValueChanged<int> onGoTo;

  @override
  Widget build(BuildContext context) => QuizPageBody(
    actions: Row(
      children: [
        if (index > 0) ...[
          Expanded(
            child: DefaultButton.compact(
              height: 52,
              isOutlined: true,
              textStyle: quizButtonText,
              text: 'quiz_previous'.tr(context: context),
              onPressed: () => onGoTo(index - 1),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          flex: 2,
          child: DefaultButton.compact(
            height: 52,
            textStyle: quizButtonText,
            text: (index == count - 1 ? 'quiz_review_answers' : 'quiz_next').tr(
              context: context,
            ),
            onPressed: () => onGoTo(index + 1),
          ),
        ),
      ],
    ),
    children: [
      Text(
        question.prompt,
        textDirection: textDirectionOf(
          question.prompt,
          Directionality.of(context),
        ),
        style: const TextStyle(
          fontSize: 18,
          height: 1.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      Text(
        (question.type == QuizQuestionType.text
                ? 'quiz_write_answer'
                : 'quiz_choose_answer')
            .tr(context: context),
        style: const TextStyle(
          fontSize: 12,
          height: 1.5,
          color: AppColors.textMuted,
        ),
      ),
      if (question.type == QuizQuestionType.text)
        _TextAnswer(
          initial: answer is String ? answer! as String : '',
          onChanged: onAnswer,
        )
      else
        for (final (i, option) in question.options.indexed)
          _Option(
            letter: String.fromCharCode(0x41 + i),
            text: option,
            selected: answer == i,
            onTap: () => onAnswer(i),
          ),
    ],
  );
}

class _Option extends StatelessWidget {
  const _Option({
    required this.letter,
    required this.text,
    required this.selected,
    required this.onTap,
  });
  final String letter, text;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    inMutuallyExclusiveGroup: true,
    checked: selected,
    child: Material(
      color: selected ? AppColors.blueSoft : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppColors.primary : AppColors.neutral200,
          width: selected ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? AppColors.primary : AppColors.neutral100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: selected
                    ? const Icon(Icons.check, size: 18, color: Colors.white)
                    : Text(
                        letter,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  textDirection: textDirectionOf(
                    text,
                    Directionality.of(context),
                  ),
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    fontWeight: selected ? FontWeight.w500 : FontWeight.w400,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _TextAnswer extends StatefulWidget {
  const _TextAnswer({required this.initial, required this.onChanged});
  final String initial;
  final ValueChanged<String> onChanged;
  @override
  State<_TextAnswer> createState() => _TextAnswerState();
}

class _TextAnswerState extends State<_TextAnswer> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => DefaultFormField(
    compact: true,
    controller: _controller,
    maxLines: 8,
    keyboardType: TextInputType.multiline,
    hint: 'quiz_answer_hint'.tr(context: context),
    contentPadding: const EdgeInsets.all(14),
    textStyle: const TextStyle(fontSize: 14, height: 1.6),
    onChanged: widget.onChanged,
  );
}
