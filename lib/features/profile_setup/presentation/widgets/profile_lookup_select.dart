import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../cubit/profile_setup_cubit.dart';
import '../../../../core/widgets/skeleton.dart';
import '../profile_copy.dart';
import 'profile_lookup_picker.dart';
import 'profile_tag_field.dart';
import 'profile_widgets.dart';

class ProfileLookupSelect extends StatelessWidget {
  const ProfileLookupSelect(
    this.label, {
    super.key,
    required this.draft,
    required this.lookup,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.validator,
    this.hint = 'Select',
  });
  final String label;
  final String hint;
  final ProfileSetupCubit draft;
  final ProfileLookup lookup;
  final String? value;
  final ValueChanged<String?> onChanged;
  final bool required;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    final options = draft.options(lookup);
    final labels = {for (final option in options) option.key: option.label};
    final loading = draft.lookupLoading.contains(lookup);
    final failure = draft.lookupFailures[lookup];
    final needsCountry =
        lookup == ProfileLookup.cities &&
        draft.lookupId(ProfileLookup.countries, draft.value('country')) == null;
    if (loading && options.isEmpty) {
      return _LoadingField(label: label, required: required);
    }
    return ProfileColumn(
      gap: 6,
      children: [
        ProfileSelect(
          label,
          hint: hint,
          items: options.map((option) => option.key).toList(),
          value: labels.containsKey(value) ? value : null,
          itemLabel: (key) => labels[key]!,
          required: required,
          validator: validator,
          enabled: !loading && failure == null,
          onChanged: onChanged,
        ),
        if (failure != null) ...[
          Text(
            'profile_lookup_invalid'.tr(),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => draft.loadLookup(lookup, retry: true),
              child: Text('auth_retry'.tr()),
            ),
          ),
        ] else if (!loading && options.isEmpty)
          Text(
            (needsCountry
                    ? 'profile_lookup_select_country'
                    : 'profile_lookup_empty')
                .tr(),
          ),
      ],
    );
  }
}

class ProfileLookupMultiSelect extends StatelessWidget {
  const ProfileLookupMultiSelect(
    this.label, {
    super.key,
    required this.draft,
    required this.lookup,
    required this.selectionKey,
    this.required = false,
    this.boxes = false,
    this.hint = 'Select',
    this.chevron = true,
  });
  final String label;
  final ProfileSetupCubit draft;
  final ProfileLookup lookup;
  final String selectionKey;
  final bool required;

  /// Equal-width option boxes in one row (short lists such as work type)
  /// instead of tags picked from a list.
  final bool boxes;

  /// Shown after the tags; a [chevron] field shows it only while empty.
  final String hint;
  final bool chevron;
  Future<void> _pick(
    BuildContext context,
    FormFieldState<Set<String>> field,
  ) async {
    final values = await showLookupPicker(
      context,
      title: pc(context, label),
      options: draft.options(lookup),
      selected: draft.selectedValues(selectionKey),
    );
    if (values == null || !field.mounted) return;
    field.didChange(values);
    draft.selectValues(selectionKey, values);
  }

  @override
  Widget build(BuildContext context) {
    final selected = draft.selectedValues(selectionKey);
    final options = draft.options(lookup);
    final loading = draft.lookupLoading.contains(lookup);
    final failure = draft.lookupFailures[lookup];
    return FormField<Set<String>>(
      key: ValueKey('$selectionKey:${selected.join(',')}'),
      initialValue: selected,
      validator: required
          ? (v) => v == null || v.isEmpty
                ? 'profile_this_field_is_required'.tr()
                : null
          : null,
      builder: (field) => ProfileColumn(
        gap: 6,
        children: [
          ProfileLabel(label, required: required),
          if (loading && options.isEmpty)
            _LoadingChoices(boxes: boxes)
          else if (boxes)
            Row(
              children: [
                for (var i = 0; i < options.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: ProfileChoiceBox(
                      label: options[i].label,
                      selected: selected.contains(options[i].key),
                      onPressed: loading || failure != null
                          ? null
                          : () {
                              final values = Set<String>.of(selected);
                              if (!values.remove(options[i].key)) {
                                values.add(options[i].key);
                              }
                              field.didChange(values);
                              draft.selectValues(selectionKey, values);
                            },
                    ),
                  ),
                ],
              ],
            )
          else
            ProfileTagBox(
              chevron: chevron,
              hasError: field.hasError,
              onTap: loading || failure != null || options.isEmpty
                  ? null
                  : () => _pick(context, field),
              tags: [
                for (final option in options)
                  if (selected.contains(option.key))
                    ProfileTag(
                      label: option.label,
                      onRemove: loading || failure != null
                          ? null
                          : () {
                              final values = Set<String>.of(selected)
                                ..remove(option.key);
                              field.didChange(values);
                              draft.selectValues(selectionKey, values);
                            },
                    ),
              ],
              trailing: chevron && selected.isNotEmpty
                  ? null
                  : ProfileTagHint(pc(context, hint)),
            ),
          if (failure != null) ...[
            Text('profile_lookup_invalid'.tr()),
            TextButton(
              onPressed: () => draft.loadLookup(lookup, retry: true),
              child: Text('auth_retry'.tr()),
            ),
          ] else if (!loading && options.isEmpty)
            Text('profile_lookup_empty'.tr()),
          if (field.hasError)
            Text(
              field.errorText!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
        ],
      ),
    );
  }
}

/// The label and a shimmering input while a dropdown's options load.
class _LoadingField extends StatelessWidget {
  const _LoadingField({required this.label, required this.required});
  final String label;
  final bool required;
  @override
  Widget build(BuildContext context) => ProfileColumn(
    gap: 6,
    children: [
      if (label.isNotEmpty) ProfileLabel(label, required: required),
      const Shimmer(child: SkeletonBox(height: 40, radius: 8)),
    ],
  );
}

/// Shimmering option boxes, or one input, while a multi-select's options
/// load.
class _LoadingChoices extends StatelessWidget {
  const _LoadingChoices({required this.boxes});
  final bool boxes;
  @override
  Widget build(BuildContext context) => Shimmer(
    child: boxes
        ? Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                const Expanded(child: SkeletonBox(height: 40, radius: 8)),
              ],
            ],
          )
        : const SkeletonBox(height: 40, radius: 8),
  );
}
