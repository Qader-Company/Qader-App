import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../cubit/profile_setup_cubit.dart';
import '../profile_copy.dart';
import 'profile_widgets.dart';

/// One work experience entry in the skills & experience step.
class ExperienceCard extends StatelessWidget {
  const ExperienceCard({
    super.key,
    required this.draft,
    required this.entry,
    required this.index,
  });
  final ProfileSetupCubit draft;
  final ExperienceEntry entry;
  final int index;
  String get prefix => 'experience_${entry.id}_';

  Widget get _from => ProfileDate(
    'From',
    required: draft.isConnected,
    controller: draft.text('${prefix}from'),
    value: entry.from,
    onChanged: (v) =>
        draft.updateExperience(entry.id, (e) => e.copyWith(from: v)),
  );

  Widget get _to => ProfileDate(
    'To',
    controller: draft.text('${prefix}to'),
    value: entry.to,
    enabled: !entry.current,
    onChanged: (v) =>
        draft.updateExperience(entry.id, (e) => e.copyWith(to: v)),
  );

  /// The current-job check box, and the error of an impossible period.
  Widget _current() => FormField<bool>(
    key: ValueKey(entry.from.toString() + entry.to.toString()),
    validator: (_) =>
        entry.from != null &&
            entry.to != null &&
            entry.to!.isBefore(entry.from!)
        ? ''
        : null,
    builder: (field) => _CurrentJob(
      value: entry.current,
      invalid: field.hasError,
      onChanged: (current) {
        // A current job has no end date.
        if (current) draft.text('${prefix}to').clear();
        draft.updateExperience(
          entry.id,
          (e) => e.copyWith(current: current, to: current ? null : e.to),
        );
      },
    ),
  );

  @override
  Widget build(BuildContext context) => ProfileEntryCard(
    title: '${pc(context, 'Experience')} ${index + 1}',
    onRemove: () => draft.removeExperience(entry.id),
    children: [
      ProfileInput(
        'Job Title',
        required: true,
        controller: draft.text('${prefix}job'),
        hint: 'e.g UI/UX Designer',
      ),
      ProfileInput(
        'Company Name',
        required: true,
        controller: draft.text('${prefix}company'),
        hint: 'e.g QADER',
      ),
      ProfileInput(
        'Company URL / LinkedIn',
        controller: draft.text('${prefix}url'),
        hint: 'https://linkedin.com',
        type: TextInputType.url,
        validator: (v) => profileUrl(context, v),
      ),
      // The edit design stacks the two dates; setup shows them side by side
      // with "Currently working here" under To.
      if (draft.isEditing) ...[
        _from,
        _to,
        _current(),
      ] else
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _from),
            const SizedBox(width: 12),
            Expanded(child: ProfileColumn(gap: 6, children: [_to, _current()])),
          ],
        ),
      ProfileInput(
        'What did you do?',
        controller: draft.text('${prefix}description'),
        hint: 'Describe your responsibilities and achievements...',
        lines: 5,
      ),
    ],
  );
}

class _CurrentJob extends StatelessWidget {
  const _CurrentJob({
    required this.value,
    required this.invalid,
    required this.onChanged,
  });
  final bool value, invalid;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => ProfileColumn(
    gap: 4,
    children: [
      InkWell(
        onTap: () => onChanged(!value),
        child: Row(
          children: [
            SizedBox.square(
              dimension: 16,
              child: Checkbox(
                value: value,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
                onChanged: (checked) => onChanged(checked ?? false),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                pc(context, 'Currently working here'),
                style: const TextStyle(
                  fontSize: 12,
                  height: 18 / 12,
                  letterSpacing: 0,
                  color: AppColors.neutral600,
                ),
              ),
            ),
          ],
        ),
      ),
      if (invalid)
        Text(
          pc(context, 'End date must be after start date'),
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.error,
          ),
        ),
    ],
  );
}
