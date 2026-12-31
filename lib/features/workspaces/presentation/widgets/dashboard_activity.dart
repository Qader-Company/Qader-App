import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/workspace_dashboard.dart';

/// Section title, with "View all" at the end when there is a full list.
class DashboardSectionHeader extends StatelessWidget {
  const DashboardSectionHeader({
    super.key,
    required this.titleKey,
    required this.onViewAll,
  });
  final String titleKey;
  final VoidCallback? onViewAll;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          titleKey.tr(context: context),
          style: const TextStyle(
            fontSize: 16,
            height: 1.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      if (onViewAll != null)
        TextButton(
          onPressed: onViewAll,
          style: TextButton.styleFrom(
            minimumSize: Size.zero,
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            'workspace_view_all'.tr(context: context),
            style: const TextStyle(
              fontSize: 14,
              height: 20 / 14,
              letterSpacing: 0,
              fontWeight: FontWeight.w600,
              color: QaderDesign.primary,
            ),
          ),
        ),
    ],
  );
}

/// Backend status text ("Open", "Active", "In Progress") in a green chip.
class DashboardStatusChip extends StatelessWidget {
  const DashboardStatusChip(this.label, {super.key});
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: AppColors.green50,
      borderRadius: BorderRadius.circular(11),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: AppColors.green700,
      ),
    ),
  );
}

final dashboardCard = BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: AppColors.neutral200),
);

class DashboardRequestCard extends StatelessWidget {
  const DashboardRequestCard({super.key, required this.request, this.onTap});
  final DashboardHiringRequest request;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: _card(context),
  );

  Widget _card(BuildContext context) {
    final locale = context.locale.toString();
    final subtitle = [
      if (request.subtitle.isNotEmpty) request.subtitle,
      for (final mode in request.workModes)
        if ('offers_code_$mode' case final key
            when key.trExists(context: context))
          key.tr(context: context),
    ].join(' • ');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: dashboardCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  request.title,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 20 / 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (request.statusLabel.isNotEmpty)
                DashboardStatusChip(request.statusLabel),
            ],
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 14,
                height: 20 / 14,
                color: AppColors.neutral600,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Fact(
                  labelKey: 'workspace_date_posted',
                  value: switch (request.postedAt) {
                    final date? => DateFormat.yMMMd(locale).format(date),
                    null => '-',
                  },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _Fact(
                  labelKey: 'workspace_candidates',
                  value: '${request.candidates}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.labelKey, required this.value});
  final String labelKey;
  final String value;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        labelKey.tr(context: context),
        style: const TextStyle(
          fontSize: 12,
          height: 1.5,
          color: AppColors.neutral500,
        ),
      ),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(fontSize: 14, height: 20 / 14)),
    ],
  );
}

/// The team members in one card, separated by lines.
class DashboardTeamCard extends StatelessWidget {
  const DashboardTeamCard({super.key, required this.team, this.onMember});
  final List<DashboardMember> team;
  final ValueChanged<DashboardMember>? onMember;
  @override
  Widget build(BuildContext context) => Container(
    decoration: dashboardCard,
    child: Column(
      children: [
        for (var i = 0; i < team.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: AppColors.neutral200),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: switch (onMember) {
              final open? => () => open(team[i]),
              null => null,
            },
            child: _MemberRow(team[i]),
          ),
        ],
      ],
    ),
  );
}

class _MemberRow extends StatelessWidget {
  const _MemberRow(this.member);
  final DashboardMember member;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(12, 16, 16, 16),
    child: Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: AppColors.purple50,
          child: Text(
            member.name.isEmpty ? '' : member.name[0],
            style: const TextStyle(color: AppColors.purple600),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                member.name,
                style: const TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                member.role,
                style: const TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  color: AppColors.neutral600,
                ),
              ),
            ],
          ),
        ),
        if (member.statusLabel.isNotEmpty)
          DashboardStatusChip(member.statusLabel),
      ],
    ),
  );
}

class DashboardProjectCard extends StatelessWidget {
  const DashboardProjectCard({super.key, required this.project});
  final DashboardProject project;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: dashboardCard,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                project.name,
                style: const TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            DashboardStatusChip(project.statusLabel),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          project.category,
          style: const TextStyle(
            fontSize: 14,
            height: 20 / 14,
            color: AppColors.neutral600,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'workspace_team_size_value'.tr(
            context: context,
            namedArgs: {'count': '${project.teamSize}'},
          ),
          style: const TextStyle(
            fontSize: 14,
            height: 20 / 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    ),
  );
}
