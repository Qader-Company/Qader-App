import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/workspace_dashboard.dart';
import 'dashboard_activity.dart';
import '../../../../core/widgets/client_page.dart';

/// The four counters at the top of the workspace dashboard.
class DashboardStats extends StatelessWidget {
  const DashboardStats({super.key, required this.dashboard});
  final WorkspaceDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    final stats = [
      (Icons.groups_outlined, 'team_members', dashboard.teamMembers),
      (Icons.work_history_outlined, 'hiring', dashboard.activeHiringRequests),
      (Icons.assignment_outlined, 'contracts', dashboard.activeContracts),
      (Icons.grid_view_outlined, 'projects', dashboard.activeProjects),
    ];
    return Column(
      children: [
        for (var row = 0; row < stats.length; row += 2) ...[
          if (row > 0) const SizedBox(height: 12),
          Row(
            children: [
              for (var i = row; i < row + 2; i++) ...[
                if (i > row) const SizedBox(width: 12),
                Expanded(child: _Stat(stats[i])),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.stat);
  final (IconData, String, int) stat;

  @override
  Widget build(BuildContext context) {
    final (icon, key, value) = stat;
    return Container(
      height: 112,
      padding: const EdgeInsets.all(16),
      decoration: dashboardCard.copyWith(
        boxShadow: const [
          BoxShadow(
            color: AppColors.shadow5,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.paleBlue,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: QaderDesign.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'workspace_stat_$key'.tr(context: context),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.neutral400,
                  ),
                ),
              ),
            ],
          ),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 24,
              height: 32 / 24,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// "Build Your Team": where to start when nothing is going on yet.
class DashboardBuildTeam extends StatelessWidget {
  const DashboardBuildTeam({
    super.key,
    required this.onBrowse,
    required this.onAssistance,
  });
  final VoidCallback onBrowse;
  final VoidCallback onAssistance;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        'workspace_build_team'.tr(context: context),
        style: const TextStyle(
          fontSize: 20,
          height: 1.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      const SizedBox(height: 8),
      Text(
        'workspace_build_team_hint'.tr(context: context),
        style: const TextStyle(
          fontSize: 12,
          height: 1.5,
          color: AppColors.neutral400,
        ),
      ),
      const SizedBox(height: 16),
      _StartCard(
        highlighted: true,
        icon: Icons.search,
        titleKey: 'workspace_browse_talent',
        subtitleKey: 'workspace_browse_talent_hint',
        bodyKey: 'workspace_browse_talent_body',
        actionKey: 'workspace_start_browse',
        onAction: onBrowse,
      ),
      const SizedBox(height: 16),
      _StartCard(
        icon: Icons.person_add_alt_outlined,
        titleKey: 'workspace_get_help',
        subtitleKey: 'workspace_get_help_hint',
        bodyKey: 'workspace_get_help_body',
        actionKey: 'workspace_request_assistance',
        onAction: onAssistance,
      ),
    ],
  );
}

class _StartCard extends StatelessWidget {
  const _StartCard({
    required this.icon,
    required this.titleKey,
    required this.subtitleKey,
    required this.bodyKey,
    required this.actionKey,
    required this.onAction,
    this.highlighted = false,
  });
  final IconData icon;
  final String titleKey;
  final String subtitleKey;
  final String bodyKey;
  final String actionKey;
  final VoidCallback onAction;

  /// The blue gradient card ("Browse Talent").
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final text = highlighted ? Colors.white : QaderDesign.ink;
    final muted = highlighted ? AppColors.white80 : AppColors.neutral400;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: highlighted
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.primaryNavy],
              )
            : null,
        color: highlighted ? null : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: highlighted ? null : Border.all(color: AppColors.neutral200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: highlighted ? Colors.white : AppColors.paleBlue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 24, color: QaderDesign.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titleKey.tr(context: context),
                      style: TextStyle(
                        fontSize: 18,
                        height: 28 / 18,
                        fontWeight: FontWeight.w600,
                        color: text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitleKey.tr(context: context),
                      style: TextStyle(fontSize: 12, height: 1.5, color: muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            bodyKey.tr(context: context),
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: highlighted ? Colors.white : AppColors.neutral400,
            ),
          ),
          const SizedBox(height: 16),
          DefaultButton.compact(
            height: 44,
            textStyle: clientButtonText,
            text: actionKey.tr(context: context),
            isOutlined: !highlighted,
            color: highlighted ? Colors.white : QaderDesign.primary,
            textColor: QaderDesign.primary,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}
