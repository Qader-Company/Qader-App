import 'package:flutter/material.dart';
import '../../../../core/resources/app_colors.dart';
import '../../../../core/widgets/default_button.dart';
import '../../domain/entities/profile_lookup.dart';
import '../profile_copy.dart';

/// Lets the talent tick several [options]; returns the chosen keys, or
/// `null` when the sheet is dismissed. [title] is already translated.
Future<Set<String>?> showLookupPicker(
  BuildContext context, {
  required String title,
  required List<ProfileLookupOption> options,
  required Set<String> selected,
}) => showModalBottomSheet<Set<String>>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: AppColors.white,
  builder: (_) =>
      _LookupPicker(title: title, options: options, selected: selected),
);

class _LookupPicker extends StatefulWidget {
  const _LookupPicker({
    required this.title,
    required this.options,
    required this.selected,
  });
  final String title;
  final List<ProfileLookupOption> options;
  final Set<String> selected;
  @override
  State<_LookupPicker> createState() => _LookupPickerState();
}

class _LookupPickerState extends State<_LookupPicker> {
  late final _selected = Set.of(widget.selected);

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * .7,
    ),
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            style: const TextStyle(
              fontSize: 16,
              height: 24 / 16,
              fontWeight: FontWeight.w600,
              color: AppColors.neutral900,
            ),
          ),
          const SizedBox(height: 8),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: widget.options.length,
              itemBuilder: (context, index) {
                final option = widget.options[index];
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  controlAffinity: ListTileControlAffinity.leading,
                  activeColor: AppColors.primary,
                  title: Text(
                    option.label,
                    style: const TextStyle(fontSize: 14, height: 20 / 14),
                  ),
                  value: _selected.contains(option.key),
                  onChanged: (checked) => setState(
                    () => checked ?? false
                        ? _selected.add(option.key)
                        : _selected.remove(option.key),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          DefaultButton.compact(
            text: pc(context, 'Done'),
            onPressed: () => Navigator.pop(context, _selected),
          ),
        ],
      ),
    ),
  );
}
