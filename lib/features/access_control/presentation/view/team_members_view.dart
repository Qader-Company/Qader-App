import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/app_home_header.dart';
import '../../../../core/widgets/client_drawer.dart';
import '../../../../core/widgets/client_page.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/locale_change_listener.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/team_roles.dart';
import '../../domain/repositories/access_control_repository.dart';
import '../cubit/team_roles_cubit.dart';
import '../widgets/role_card.dart';
import '../widgets/role_sheet.dart';

/// "Team Members": the workspace's roles. Built from Figma; only the preview
/// route opens it, and every change says the service is not connected yet.
class TeamMembersView extends StatelessWidget {
  const TeamMembersView({
    super.key,
    required this.repository,
    required this.workspaceId,
    this.preview = false,
  });
  final AccessControlRepository repository;
  final String workspaceId;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeamRolesCubit(repository, workspaceId)..load(),
    child: ClientPage(
      fab: const ClientSupportButton(),
      drawer: ClientDrawer(workspaceId: workspaceId, preview: preview),
      child: Builder(
        builder: (context) => LocaleChangeListener(
          onChanged: context.read<TeamRolesCubit>().load,
          child: Column(
            children: [
              const SizedBox(height: 4),
              const AppHomeHeader(),
              Expanded(
                child: BlocBuilder<TeamRolesCubit, TeamRolesState>(
                  builder: (context, state) => _Roles(
                    roles: state.roles,
                    failure: state.failure?.message,
                    onRetry: context.read<TeamRolesCubit>().load,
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

class _Roles extends StatelessWidget {
  const _Roles({
    required this.roles,
    required this.failure,
    required this.onRetry,
  });
  final TeamRoles? roles;
  final String? failure;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final roles = this.roles;
    final items = roles?.roles ?? const <TeamRole>[];
    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 96),
      // The header, then the roles, the skeleton or the failure.
      itemCount: 1 + (roles == null ? 1 : items.length),
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _Header(
            onAdd: roles == null
                ? null
                : () => showRoleSheet(context, groups: roles.groups),
          );
        }
        if (roles == null) {
          return failure == null
              ? const RolesSkeleton()
              : _Failure(message: failure!, onRetry: onRetry);
        }
        final role = items[index - 1];
        return RoleCard(
          role: role,
          onOpen: () =>
              showRoleSheet(context, groups: roles.groups, role: role),
          onActive: (_) => showPendingFeature(context, 'roles_activation'),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onAdd});
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'roles_title'.tr(context: context),
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'roles_hint'.tr(context: context),
                  style: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    color: AppColors.neutral600,
                  ),
                ),
              ],
            ),
          ),
          DefaultButton.compact(
            expand: false,
            height: 36,
            textStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            text: 'roles_add'.tr(context: context),
            icon: const Icon(Icons.add, size: 18, color: Colors.white),
            onPressed: onAdd,
          ),
        ],
      ),
      const SizedBox(height: 16),
      TextField(
        readOnly: true,
        onTap: () => showPendingFeature(context, 'roles_title'),
        style: const TextStyle(fontSize: 14, height: 20 / 14),
        decoration: InputDecoration(
          hintText: 'roles_search_hint'.tr(context: context),
          hintStyle: const TextStyle(
            fontSize: 14,
            height: 20 / 14,
            color: AppColors.neutral500,
          ),
          prefixIcon: const Icon(
            Icons.search,
            size: 22,
            color: QaderDesign.ink,
          ),
          suffixIcon: IconButton(
            tooltip: 'marketplace_filters'.tr(context: context),
            onPressed: () => showPendingFeature(context, 'roles_title'),
            icon: const Icon(Icons.tune, size: 18, color: QaderDesign.primary),
          ),
        ),
      ),
    ],
  );
}

class _Failure extends StatelessWidget {
  const _Failure({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SizedBox(height: 24),
      Text(message, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      DefaultButton.compact(
        expand: false,
        text: 'auth_retry'.tr(context: context),
        onPressed: onRetry,
      ),
    ],
  );
}
