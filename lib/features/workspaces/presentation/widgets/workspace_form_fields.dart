import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/helpers/validators.dart';
import '../../../../core/widgets/default_dropdown.dart';
import '../../../../core/widgets/default_form_field.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/workspace_draft.dart';
import '../../domain/entities/workspace_lookup.dart';
import 'workspace_form_widgets.dart';
import '../../../../core/widgets/client_page.dart';

/// Tax card and CR number, asked only from companies.
class WorkspaceCompanyFields extends StatelessWidget {
  const WorkspaceCompanyFields({
    super.key,
    required this.crNumber,
    required this.enabled,
    required this.onTaxCard,
  });
  final TextEditingController crNumber;
  final bool enabled;
  final ValueChanged<WorkspaceFile?> onTaxCard;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: AppColors.neutral50,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.neutral200),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        WorkspaceUploadField(
          labelKey: 'workspace_tax_card',
          required: true,
          enabled: enabled,
          onChanged: onTaxCard,
        ),
        const SizedBox(height: 16),
        DefaultFormField(
          compact: true,
          textStyle: ClientField.text,
          hintStyle: ClientField.hint,
          contentPadding: ClientField.padding,
          enabled: enabled,
          controller: crNumber,
          requiredIndicator: true,
          label: 'workspace_cr_number'.tr(context: context),
          hint: 'workspace_cr_number_hint'.tr(context: context),
          inputFormatters: [LengthLimitingTextInputFormatter(64)],
          validator: Validators.required,
        ),
      ],
    ),
  );
}

/// Labelled dropdown of a master-data list.
class WorkspaceLookupDropdown extends StatelessWidget {
  const WorkspaceLookupDropdown({
    super.key,
    required this.labelKey,
    required this.hintKey,
    required this.items,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.optional = false,
  });
  final String labelKey;
  final String hintKey;
  final bool optional;
  final List<WorkspaceLookup> items;
  final WorkspaceLookup? value;
  final ValueChanged<WorkspaceLookup?>? onChanged;
  final bool required;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      WorkspaceFormLabel(labelKey, required: required, optional: optional),
      const SizedBox(height: 6),
      DefaultDropdown<WorkspaceLookup>(
        // A new list (cities of another country) starts empty.
        key: ValueKey((items, value)),
        initialValue: items.contains(value) ? value : null,
        items: items,
        compact: true,
        textStyle: ClientField.text,
        hintStyle: ClientField.hint,
        contentPadding: ClientField.padding,
        icon: ClientField.chevron,
        hint: hintKey.tr(context: context),
        itemLabel: (item) => item.name,
        onChanged: onChanged,
        validator: required
            ? (item) =>
                  item == null ? 'field_required'.tr(context: context) : null
            : null,
      ),
    ],
  );
}
