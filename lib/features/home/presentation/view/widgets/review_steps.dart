import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../../core/widgets/qader_design.dart';

/// The stages of an application with the first one active: "Under Review", or
/// the quiz before it when [quiz] is set.
class ReviewSteps extends StatelessWidget {
  const ReviewSteps({super.key, this.quiz = false, this.interviews = true});
  final bool quiz;

  /// `false` when the reviewers need no interview for this application.
  final bool interviews;

  List<String> get _labels => [
    if (quiz) 'quiz_title',
    'under_review',
    if (interviews) 'interviews',
    'accepted',
  ];

  /// The design's three steps have their own spacing; any other set uses
  /// equal columns, where the first circle is half a column in.
  bool get _equal => quiz || !interviews;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SizedBox(
      height: 46,
      child: Stack(
        children: [
          PositionedDirectional(
            start: constraints.maxWidth * (_equal ? .5 / _labels.length : .148),
            end: constraints.maxWidth * (_equal ? .5 / _labels.length : .137),
            top: 34,
            child: Row(
              children: [
                for (var i = 0; i < _labels.length - 1; i++)
                  Expanded(
                    child: Container(
                      height: 1,
                      color: i == 0
                          ? QaderDesign.primary
                          : AppColors.neutral300,
                    ),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final (i, key) in _labels.indexed)
                Flexible(
                  fit: _equal ? FlexFit.tight : FlexFit.loose,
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
