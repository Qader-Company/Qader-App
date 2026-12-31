import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/app_home_header.dart';
import '../../../../core/widgets/app_toast.dart';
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

/// "Team Members": the workspace's roles, which the client can add, change,
/// switch on or off and delete. The owner's role is protected.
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
      fab: ClientSupportButton(workspaceId: workspaceId, preview: preview),
      drawer: ClientDrawer(workspaceId: workspaceId, preview: preview),
      child: Builder(
        builder: (context) => LocaleChangeListener(
          onChanged: context.read<TeamRolesCubit>().load,
          child: Column(
            children: [
              const SizedBox(height: 4),
              AppHomeHeader(workspaceId: workspaceId),
              Expanded(
                child: BlocConsumer<TeamRolesCubit, TeamRolesState>(
                  listenWhen: (before, now) =>
                      now.done != null || now.changeFailure != null,
                  listener: _onResult,
                  builder: (context, state) => _Roles(
                    roles: state.roles,
                    failure: state.failure?.message,
                    sending: state.sending,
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

  void _onResult(BuildContext context, TeamRolesState state) {
    if (state.done case final done?) {
      showAppToast(
        context,
        'roles_done_${done.name}'.tr(context: context),
        type: ToastType.success,
      );
    } else if (state.changeFailure case final failure?) {
      final message = failure.message;
      showAppToast(
        context,
        message == 'service_pending' || message.startsWith('roles_')
            ? message.tr(context: context)
            : message,
        type: ToastType.error,
      );
    }
  }
}

/// Opens the role form and hands what the client asked for to the cubit.
Future<void> _openRole(
  BuildContext context,
  List<PermissionGroup> groups, [
  TeamRole? role,
]) async {
  final cubit = context.read<TeamRolesCubit>();
  final result = await showRoleSheet(context, groups: groups, role: role);
  switch (result) {
    case SaveRole(:final draft):
      await cubit.save(draft, roleId: role?.id);
    case DeleteRole() when role != null:
      await cubit.delete(role.id);
    default:
  }
}

class _Roles extends StatelessWidget {
  const _Roles({
    required this.roles,
    required this.failure,
    required this.sending,
    required this.onRetry,
  });
  final TeamRoles? roles;
  final String? failure;
  final bool sending;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final roles = this.roles;
    final items = roles?.roles ?? const <TeamRole>[];
    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 96),
      // The header, then the roles, the skeleton or the failure.
      itemCount: 1 + (roles == null || items.isEmpty ? 1 : items.length),
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        if (index == 0) {
          return _Header(
            onAdd: roles == null || sending
                ? null
                : () => _openRole(context, roles.groups),
          );
        }
        if (roles == null) {
          return failure == null
              ? const RolesSkeleton()
              : _Failure(message: failure!, onRetry: onRetry);
        }
        if (items.isEmpty) {
          return Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              'roles_none'.tr(context: context),
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.neutral600),
            ),
          );
        }
        final role = items[index - 1];
        return RoleCard(
          role: role,
          onOpen: role.protected
              ? () => showAppToast(
                  context,
                  'roles_protected'.tr(context: context),
                  type: ToastType.info,
                )
              : () => _openRole(context, roles.groups, role),
          onActive: role.protected || sending
              ? null
              : (active) => context.read<TeamRolesCubit>().setActive(
                  role.id,
                  active: active,
                ),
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
        onChanged: context.read<TeamRolesCubit>().search,
        textInputAction: TextInputAction.search,
        inputFormatters: [LengthLimitingTextInputFormatter(100)],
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
          suffixIcon: const _ActiveFilter(),
        ),
      ),
    ],
  );
}

/// All roles, or only the active or inactive ones.
class _ActiveFilter extends StatefulWidget {
  const _ActiveFilter();
  @override
  State<_ActiveFilter> createState() => _ActiveFilterState();
}

class _ActiveFilterState extends State<_ActiveFilter> {
  static const _all = 'all';

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<TeamRolesCubit>();
    final selected = switch (cubit.active) {
      true => 'active',
      false => 'inactive',
      null => _all,
    };
    return PopupMenuButton<String>(
      tooltip: 'marketplace_filters'.tr(context: context),
      initialValue: selected,
      onSelected: (value) {
        setState(
          () => cubit.filterActive(switch (value) {
            'active' => true,
            'inactive' => false,
            _ => null,
          }),
        );
      },
      itemBuilder: (context) => [
        for (final value in const [_all, 'active', 'inactive'])
          PopupMenuItem(
            value: value,
            child: Text('roles_filter_$value'.tr(context: context)),
          ),
      ],
      icon: Icon(
        Icons.tune,
        size: 18,
        color: selected == _all ? QaderDesign.primary : AppColors.orange600,
      ),
    );
  }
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
