import 'package:flutter/material.dart';
import '../../../../../core/widgets/qader_design.dart';
import '../../../domain/entities/account_role.dart';

/// The role's icon in a rounded tile, the same wherever the user picks a role
/// or signs in with it. A company is a building: Figma draws a person for
/// both roles, which does not tell them apart.
class RoleIcon extends StatelessWidget {
  const RoleIcon(this.role, {super.key, this.background = AppColors.blueSoft});
  final AccountRole role;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Center(
      child: switch (role) {
        AccountRole.talent => const QaderAsset(
          'talent',
          width: 15.5,
          height: 19.5,
        ),
        AccountRole.client => const Icon(
          Icons.apartment_rounded,
          size: 24,
          color: AppColors.primary,
        ),
      },
    ),
  );
}
