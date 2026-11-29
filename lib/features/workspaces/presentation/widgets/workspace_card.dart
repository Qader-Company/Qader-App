import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/workspace.dart';

/// Avatar, chip and text colors, in turn, like the Figma list (orange,
/// purple, blue).
const _tints = [
  (AppColors.orange50, AppColors.orange50, AppColors.orange600),
  (AppColors.purple100, AppColors.purple50, AppColors.purple600),
  (AppColors.paleBlue, AppColors.paleBlue, AppColors.primary),
];

/// One workspace of the list; [selected] draws it outlined in blue.
class WorkspaceCard extends StatelessWidget {
  const WorkspaceCard({
    super.key,
    required this.workspace,
    required this.index,
    required this.selected,
    required this.onTap,
  });
  final Workspace workspace;

  /// Position in the list, for the avatar tint.
  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (avatar, chip, color) = _tints[index % _tints.length];
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? Colors.white : AppColors.neutral50,
        textStyle: DefaultTextStyle.of(context).style,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: selected ? QaderDesign.blue : AppColors.neutral200,
            width: selected ? 2 : 1,
          ),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: avatar,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    workspace.initials,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w500,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        workspace.name,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 20 / 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (workspace.industry.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          workspace.industry,
                          style: const TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: QaderDesign.muted,
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      _MembersChip(
                        count: workspace.membersCount,
                        background: chip,
                        color: color,
                      ),
                    ],
                  ),
                ),
                WorkspaceRadio(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MembersChip extends StatelessWidget {
  const _MembersChip({
    required this.count,
    required this.background,
    required this.color,
  });
  final int count;
  final Color background;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(11),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.person_outline, size: 12, color: color),
        const SizedBox(width: 4),
        Text(
          'workspace_members'.tr(
            context: context,
            namedArgs: {'count': '$count'},
          ),
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    ),
  );
}

/// "New workspace" row at the top of the list.
class NewWorkspaceTile extends StatelessWidget {
  const NewWorkspaceTile({super.key, required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.neutral50,
    textStyle: DefaultTextStyle.of(context).style,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: AppColors.neutral200),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'workspace_new'.tr(context: context),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 20 / 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'workspace_new_hint'.tr(context: context),
                    style: const TextStyle(
                      fontSize: 14,
                      height: 20 / 14,
                      color: AppColors.neutral600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.neutral200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add, size: 20),
            ),
          ],
        ),
      ),
    ),
  );
}

/// The 20 px radio of the workspace screens (Figma "_Checkbox base").
class WorkspaceRadio extends StatelessWidget {
  const WorkspaceRadio({super.key, required this.selected});
  final bool selected;
  @override
  Widget build(BuildContext context) => selected
      ? const QaderAsset('radio_selected', width: 20, height: 20)
      : Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: AppColors.neutral300),
          ),
        );
}
