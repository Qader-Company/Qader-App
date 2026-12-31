import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../cubit/profile_setup_cubit.dart';
import '../profile_copy.dart';
import 'profile_tag_field.dart';
import 'profile_widgets.dart';
import '../../../../core/widgets/default_form_field.dart';

/// Free-text skills with chips (offline preview of the skills step).
class SkillsInput extends StatelessWidget {
  const SkillsInput({super.key, required this.draft});
  final ProfileSetupCubit draft;
  @override
  Widget build(BuildContext context) => FormField<List<String>>(
    initialValue: draft.skills,
    validator: (_) =>
        draft.skills.isEmpty ? pc(context, 'Add at least one skill') : null,
    builder: (field) => ProfileColumn(
      gap: 6,
      children: [
        const ProfileLabel('Skills', required: true),
        ProfileTagBox(
          hasError: field.hasError,
          tags: [
            for (final skill in draft.skills)
              ProfileTag(
                label: skill,
                onRemove: () {
                  draft.removeSkill(skill);
                  field.didChange(draft.skills);
                },
              ),
          ],
          trailing: SizedBox(
            width: 148,
            height: 22,
            child: DefaultFormField(
              compact: true,
              borderless: true,
              controller: draft.text('newSkill'),
              hint: pc(context, 'Add more skills'),
              hintStyle: const TextStyle(
                fontSize: 14,
                height: 20 / 14,
                letterSpacing: 0,
                color: AppColors.neutral500,
              ),
              textInputAction: TextInputAction.done,
              contentPadding: EdgeInsets.zero,
              onSubmitted: (_) => _add(field),
            ),
          ),
        ),
        if (field.hasError)
          Text(
            field.errorText!,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
      ],
    ),
  );
  void _add(FormFieldState<List<String>> field) {
    final skill = draft.text('newSkill').text.trim();
    if (skill.isEmpty) return;
    draft.addSkill(skill);
    draft.text('newSkill').clear();
    field.didChange(draft.skills);
  }
}
