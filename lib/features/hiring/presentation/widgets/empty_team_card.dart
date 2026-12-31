import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import 'hiring_widgets.dart';

/// "Build Your Team" with nobody in the squad yet: a way to the
/// marketplace instead of a summary of zeros.
class EmptyTeamCard extends StatelessWidget {
  const EmptyTeamCard({
    super.key,
    required this.workspaceId,
    required this.preview,
  });
  final String workspaceId;
  final bool preview;

  @override
  Widget build(BuildContext context) => HiringCard(
    children: [
      const Center(
        child: Icon(
          Icons.groups_outlined,
          size: 40,
          color: AppColors.neutral400,
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: Text(
          'hiring_team_empty'.tr(context: context),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppColors.neutral600,
          ),
        ),
      ),
      const SizedBox(height: 16),
      DefaultButton(
        text: 'workspace_browse_talent'.tr(context: context),
        onPressed: () => context.push(
          AppRouter.marketplaceOf(workspaceId, preview: preview),
        ),
      ),
    ],
  );
}
