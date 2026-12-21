import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../../../core/widgets/skeleton.dart';
import '../../domain/entities/team_roles.dart';

/// A role of the "Team Members" list, with its activation switch.
class RoleCard extends StatelessWidget {
  const RoleCard({
    super.key,
    required this.role,
    required this.onOpen,
    required this.onActive,
  });
  final TeamRole role;
  final VoidCallback onOpen;

  /// `null` while the switch can't be used (a protected role, a change on
  /// its way).
  final ValueChanged<bool>? onActive;

  /// The app's words for a system role's `key` (`owner`); other keys are
  /// slugs, so the role's own name stands in for them.
  String _userType(BuildContext context) {
    final key = 'roles_type_${role.userType}';
    return key.trExists(context: context)
        ? key.tr(context: context)
        : role.nameIn(context.locale.languageCode);
  }

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: AppColors.neutral200),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    role.nameIn(context.locale.languageCode),
                    style: const TextStyle(
                      fontSize: 18,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: QaderDesign.ink,
                    ),
                  ),
                ),
                RoleSwitch(value: role.active, onChanged: onActive),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _Fact('roles_user_type', _userType(context))),
                Expanded(child: _Fact('roles_users', '${role.users}')),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// The small switch of the Figma frames (36 by 20).
class RoleSwitch extends StatelessWidget {
  const RoleSwitch({super.key, required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool>? onChanged;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 40,
    height: 24,
    child: FittedBox(
      child: Switch(
        value: value,
        activeTrackColor: QaderDesign.blue,
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        inactiveTrackColor: AppColors.neutral300,
        onChanged: onChanged,
      ),
    ),
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.labelKey, this.value);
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
      Text(
        value,
        style: const TextStyle(
          fontSize: 14,
          height: 1.5,
          color: QaderDesign.ink,
        ),
      ),
    ],
  );
}

/// Role cards while the list loads.
class RolesSkeleton extends StatelessWidget {
  const RolesSkeleton({super.key});
  @override
  Widget build(BuildContext context) => Shimmer(
    child: Column(
      children: [
        for (var i = 0; i < 3; i++) ...[
          const SkeletonCard(
            padding: EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(child: SkeletonBox(width: 120, height: 20)),
                  SkeletonBox(width: 36, height: 20, radius: 10),
                ],
              ),
              Row(
                children: [
                  Expanded(child: SkeletonBox(width: 90)),
                  Expanded(child: SkeletonBox(width: 90)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ],
    ),
  );
}
