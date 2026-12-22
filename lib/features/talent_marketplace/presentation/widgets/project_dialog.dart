import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/marketplace_talent.dart';
import 'marketplace_card.dart';

/// One project of the portfolio, in full. Figma also shows the project's
/// images, but the API sends none, so only the text is shown.
Future<void> showProjectDetails(
  BuildContext context,
  TalentProject project,
) => showDialog<void>(
  context: context,
  builder: (context) => Dialog(
    alignment: Alignment.bottomCenter,
    backgroundColor: Colors.white,
    insetPadding: const EdgeInsets.all(16),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * .8,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: IconButton(
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.pop(context),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.neutral100,
                ),
                icon: const Icon(Icons.close, size: 18),
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    project.name,
                    style: const TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (project.description.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'marketplace_project_description'.tr(context: context),
                      style: const TextStyle(
                        fontSize: 10,
                        height: 1.5,
                        color: AppColors.neutral500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    MarketplaceWritten(
                      project.description,
                      style: const TextStyle(fontSize: 10, height: 1.5),
                    ),
                  ],
                  if (project.url.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    SelectableText(
                      project.url,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: QaderDesign.blue,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  ),
);
