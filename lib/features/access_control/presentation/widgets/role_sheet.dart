import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/default_form_field.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/team_roles.dart';
import 'delete_role_dialog.dart';
import 'role_card.dart';

/// What the role form asks for: save the draft, or delete the role.
sealed class RoleSheetResult {
  const RoleSheetResult();
}

class SaveRole extends RoleSheetResult {
  const SaveRole(this.draft);
  final RoleDraft draft;
}

class DeleteRole extends RoleSheetResult {
  const DeleteRole();
}

/// "Create New Role", or the same form for [role]. Gives what the client
/// asked for, or `null` when the sheet was closed.
Future<RoleSheetResult?> showRoleSheet(
  BuildContext context, {
  required List<PermissionGroup> groups,
  TeamRole? role,
}) => showModalBottomSheet<RoleSheetResult>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.white,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (context) => _RoleSheet(groups: groups, role: role),
);

class _RoleSheet extends StatefulWidget {
  const _RoleSheet({required this.groups, this.role});
  final List<PermissionGroup> groups;
  final TeamRole? role;
  @override
  State<_RoleSheet> createState() => _RoleSheetState();
}

class _RoleSheetState extends State<_RoleSheet> {
  late final _nameEn = TextEditingController(text: widget.role?.nameEn);
  late final _nameAr = TextEditingController(text: widget.role?.nameAr);
  late var _active = widget.role?.active ?? true;
  late final _granted = {...?widget.role?.permissionIds};

  @override
  void dispose() {
    _nameEn.dispose();
    _nameAr.dispose();
    super.dispose();
  }

  void _toggleGroup(PermissionGroup group, bool all) => setState(() {
    final ids = group.permissions.map((p) => p.id);
    all ? _granted.removeAll(ids) : _granted.addAll(ids);
  });

  void _toggle(String id) =>
      setState(() => _granted.remove(id) || _granted.add(id));

  Future<void> _delete() async {
    final role = widget.role!;
    final name = role.nameIn(context.locale.languageCode);
    if (await confirmDeleteRole(context, name) && mounted) {
      Navigator.pop(context, const DeleteRole());
    }
  }

  void _save() {
    if (_nameEn.text.trim().isEmpty) {
      showAppToast(
        context,
        'roles_name_required'.tr(context: context),
        type: ToastType.error,
      );
      return;
    }
    Navigator.pop(
      context,
      SaveRole(
        RoleDraft(
          nameEn: _nameEn.text,
          nameAr: _nameAr.text,
          active: _active,
          permissionIds: _granted,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String t(String key) => key.tr(context: context);
    final editing = widget.role != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Text(
                t(editing ? 'roles_edit_title' : 'roles_create_title'),
                style: const TextStyle(
                  fontSize: 16,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _Label(t('roles_activation')),
                  Row(
                    children: [
                      RoleSwitch(
                        value: _active,
                        onChanged: (value) => setState(() => _active = value),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        t(_active ? 'roles_active' : 'roles_inactive'),
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _NameField(
                          label: t('roles_name_en'),
                          controller: _nameEn,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _NameField(
                          label: t('roles_name_ar'),
                          controller: _nameAr,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _Label(t('roles_permissions')),
                  for (final group in widget.groups)
                    _Group(
                      group: group,
                      granted: _granted,
                      onGroup: _toggleGroup,
                      onPermission: _toggle,
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: editing
                        ? DefaultButton.compact(
                            height: 44,
                            isOutlined: true,
                            color: AppColors.red600,
                            textColor: AppColors.red600,
                            text: t('roles_delete'),
                            onPressed: _delete,
                          )
                        : DefaultButton.compact(
                            height: 44,
                            isOutlined: true,
                            color: AppColors.neutral300,
                            textColor: QaderDesign.ink,
                            text: t('roles_cancel'),
                            onPressed: () => Navigator.pop(context),
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DefaultButton.compact(
                      height: 44,
                      text: t('roles_save'),
                      onPressed: _save,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        height: 1.5,
        fontWeight: FontWeight.w500,
        color: QaderDesign.ink,
      ),
    ),
  );
}

class _NameField extends StatelessWidget {
  const _NameField({required this.label, required this.controller});
  final String label;
  final TextEditingController controller;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _Label(label),
      DefaultFormField(
        compact: true,
        controller: controller,
        hint: 'roles_name_hint'.tr(context: context),
        textStyle: const TextStyle(fontSize: 14, height: 20 / 14),
        hintStyle: const TextStyle(
          fontSize: 14,
          height: 20 / 14,
          color: AppColors.neutral500,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
      ),
    ],
  );
}

/// An area's checkbox, which grants or removes all its permissions, then
/// each permission.
class _Group extends StatelessWidget {
  const _Group({
    required this.group,
    required this.granted,
    required this.onGroup,
    required this.onPermission,
  });
  final PermissionGroup group;
  final Set<String> granted;
  final void Function(PermissionGroup group, bool all) onGroup;
  final ValueChanged<String> onPermission;

  @override
  Widget build(BuildContext context) {
    final count = group.permissions.where((p) => granted.contains(p.id));
    final all = count.length == group.permissions.length;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.neutral200)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Check(
            value: all ? true : (count.isEmpty ? false : null),
            label: group.label,
            strong: true,
            onTap: () => onGroup(group, all),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              for (final permission in group.permissions)
                _Check(
                  value: granted.contains(permission.id),
                  label: permission.label,
                  onTap: () => onPermission(permission.id),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({
    required this.value,
    required this.label,
    required this.onTap,
    this.strong = false,
  });
  final bool? value;
  final String label;
  final VoidCallback onTap;
  final bool strong;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(4),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: 20,
          child: Checkbox(
            value: value,
            tristate: true,
            onChanged: (_) => onTap(),
            activeColor: Colors.white,
            checkColor: QaderDesign.primary,
            // The box keeps its blue border when checked, as in Figma.
            side: const WidgetStateBorderSide.fromMap({
              WidgetState.any: BorderSide(
                color: QaderDesign.primary,
                width: 1.2,
              ),
            }),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: strong ? 16 : 14,
            height: 1.5,
            fontWeight: strong ? FontWeight.w500 : FontWeight.w400,
            color: strong ? QaderDesign.primary : AppColors.neutral700,
          ),
        ),
      ],
    ),
  );
}
