import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../../core/widgets/qader_design.dart';

/// The stages of an application with the first one active: "Under Review", or
/// the quiz before it when [quiz] is set.
class ReviewSteps extends StatelessWidget {
  const ReviewSteps({super.key, this.quiz = false});
  final bool quiz;

  static const _review = ['under_review', 'interviews', 'accepted'];

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SizedBox(
      height: 46,
      child: Stack(
        children: [
          PositionedDirectional(
            start: constraints.maxWidth * (quiz ? .125 : .148),
            end: constraints.maxWidth * (quiz ? .125 : .137),
            top: 34,
            child: Row(
              children: [
                const Expanded(
                  child: SizedBox(
                    height: 1,
                    child: QaderAsset('step_line_active'),
                  ),
                ),
                for (var i = 0; i < (quiz ? 2 : 1); i++)
                  const Expanded(
                    child: SizedBox(
                      height: 1,
                      child: QaderAsset('step_line_pending'),
                    ),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final (i, key) in [
                if (quiz) 'quiz_title',
                ..._review,
              ].indexed)
                Flexible(
                  // Four labels only line up with the circles in equal columns.
                  fit: quiz ? FlexFit.tight : FlexFit.loose,
                  child: Column(
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          key.tr(context: context),
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            fontWeight: i == 0
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: i == 0
                                ? QaderDesign.primary
                                : AppColors.neutral500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      QaderAsset(
                        i == 0 ? 'step_active' : 'step_pending',
                        width: 24,
                        height: 24,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}
