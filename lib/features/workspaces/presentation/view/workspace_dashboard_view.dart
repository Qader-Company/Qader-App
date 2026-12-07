import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_home_header.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/client_drawer.dart';
import '../../../../core/widgets/locale_change_listener.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/workspace_dashboard.dart';
import '../../domain/repositories/workspaces_repository.dart';
import '../cubit/workspace_dashboard_cubit.dart';
import '../widgets/dashboard_activity.dart';
import '../widgets/dashboard_overview.dart';
import '../widgets/dashboard_skeleton.dart';
import '../widgets/workspace_failure.dart';
import '../../../../core/widgets/client_page.dart';

/// The client portal home of one workspace.
class WorkspaceDashboardView extends StatelessWidget {
  const WorkspaceDashboardView({
    super.key,
    required this.repository,
    required this.workspaceId,
    this.preview = false,
  });
  final WorkspacesRepository repository;
  final String workspaceId;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => WorkspaceDashboardCubit(repository, workspaceId)..load(),
    child: ClientPage(
      drawer: ClientDrawer(workspaceId: workspaceId, preview: preview),
      // Figma shows it once there is activity; before that the dashboard has
      // its own "Request Assistance".
      fab: BlocSelector<WorkspaceDashboardCubit, WorkspaceDashboardState, bool>(
        selector: (state) => !(state.dashboard?.isEmpty ?? true),
        builder: (context, show) =>
            show ? const ClientSupportButton() : const SizedBox.shrink(),
      ),
      child: Column(
        children: [
          const SizedBox(height: 4),
          const AppHomeHeader(),
          // Backend text follows the app language: reload on change.
          Builder(
            builder: (context) => LocaleChangeListener(
              onChanged: context.read<WorkspaceDashboardCubit>().load,
              child: const SizedBox.shrink(),
            ),
          ),
          Expanded(
            child:
                BlocBuilder<WorkspaceDashboardCubit, WorkspaceDashboardState>(
                  builder: (context, state) {
                    if (state.dashboard case final dashboard?) {
                      return _Dashboard(
                        dashboard: dashboard,
                        onBrowse: () => context.push(
                          AppRouter.marketplaceOf(
                            workspaceId,
                            preview: preview,
                          ),
                        ),
                        // Hiring is not connected yet: only the preview opens
                        // its screens.
                        onNewRequest: preview
                            ? () => context.push(
                                AppRouter.hiringTeamOf(
                                  workspaceId,
                                  preview: true,
                                ),
                              )
                            : () => showPendingFeature(
                                context,
                                'workspace_new_hiring_request',
                              ),
                        onAssistance: preview
                            ? () => context.push(
                                AppRouter.helpRequestOf(
                                  workspaceId,
                                  preview: true,
                                ),
                              )
                            : () => showPendingFeature(
                                context,
                                'workspace_get_help',
                              ),
                        onViewRequests: preview
                            ? () => context.push(
                                AppRouter.hiringRequestsOf(
                                  workspaceId,
                                  preview: true,
                                ),
                              )
                            : () => showPendingFeature(
                                context,
                                'workspace_recent_requests',
                              ),
                      );
                    }
                    if (state.failure case final failure?) {
                      return WorkspaceFailure(
                        message: failure.message,
                        onRetry: context.read<WorkspaceDashboardCubit>().load,
                      );
                    }
                    return const SingleChildScrollView(
                      padding: EdgeInsets.all(16),
                      child: DashboardSkeleton(),
                    );
                  },
                ),
          ),
        ],
      ),
    ),
  );
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({
    required this.dashboard,
    required this.onBrowse,
    required this.onNewRequest,
    required this.onViewRequests,
    required this.onAssistance,
  });
  final WorkspaceDashboard dashboard;
  final VoidCallback onBrowse;
  final VoidCallback onNewRequest;
  final VoidCallback onViewRequests;
  final VoidCallback onAssistance;

  @override
  Widget build(BuildContext context) {
    // The team and projects come with their own screens.
    void pending(String key) => showPendingFeature(context, key);
    final empty = dashboard.isEmpty;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 3, 16, 88),
      children: [
        Text(
          'workspace_welcome'.tr(context: context),
          style: const TextStyle(
            fontSize: 20,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          (empty ? 'workspace_welcome_ready' : 'workspace_welcome_active').tr(
            context: context,
          ),
          style: const TextStyle(
            fontSize: 12,
            height: 1.5,
            color: AppColors.neutral400,
          ),
        ),
        const SizedBox(height: 24),
        DashboardStats(dashboard: dashboard),
        const SizedBox(height: 24),
        if (empty)
          DashboardBuildTeam(onBrowse: onBrowse, onAssistance: onAssistance)
        else ...[
          DefaultButton.compact(
            height: 44,
            text: 'workspace_new_hiring_request'.tr(context: context),
            icon: const Icon(Icons.add, size: 20, color: Colors.white),
            onPressed: onNewRequest,
          ),
          if (dashboard.recentRequests.isNotEmpty) ...[
            const SizedBox(height: 24),
            DashboardSectionHeader(
              titleKey: 'workspace_recent_requests',
              onViewAll: onViewRequests,
            ),
            for (final request in dashboard.recentRequests) ...[
              const SizedBox(height: 12),
              DashboardRequestCard(request: request),
            ],
          ],
          if (dashboard.team.isNotEmpty) ...[
            const SizedBox(height: 24),
            DashboardSectionHeader(
              titleKey: 'workspace_my_team',
              onViewAll: () => pending('workspace_my_team'),
            ),
            const SizedBox(height: 12),
            DashboardTeamCard(team: dashboard.team),
          ],
          if (dashboard.projects.isNotEmpty) ...[
            const SizedBox(height: 24),
            DashboardSectionHeader(
              titleKey: 'workspace_active_projects',
              onViewAll: () => pending('workspace_active_projects'),
            ),
            for (final project in dashboard.projects) ...[
              const SizedBox(height: 12),
              DashboardProjectCard(project: project),
            ],
          ],
        ],
      ],
    );
  }
}
