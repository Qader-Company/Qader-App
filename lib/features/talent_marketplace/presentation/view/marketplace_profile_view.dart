import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/router/route_args.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/app_home_header.dart';
import '../../../../core/widgets/client_drawer.dart';
import '../../../../core/widgets/client_page.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/locale_change_listener.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/marketplace_talent.dart';
import '../../domain/repositories/marketplace_repository.dart';
import '../cubit/marketplace_profile_cubit.dart';
import '../widgets/marketplace_experience.dart';
import '../widgets/marketplace_messages.dart';
import '../widgets/marketplace_profile_sections.dart';
import '../widgets/marketplace_skeleton.dart';
import '../widgets/marketplace_talent_parts.dart';
import '../widgets/replacement_offer_dialog.dart';

/// One talent of the marketplace. Pops `true` when the squad changed.
class MarketplaceProfileView extends StatelessWidget {
  const MarketplaceProfileView({
    super.key,
    required this.repository,
    required this.workspaceId,
    required this.talentId,
    this.preview = false,
    this.replacing,
  });
  final MarketplaceRepository repository;
  final String workspaceId;
  final String talentId;
  final bool preview;

  /// The rejected talent this one may replace: the talent is then offered
  /// that place instead of joining the squad. Pops `true` once offered.
  final ReplacementTarget? replacing;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        MarketplaceProfileCubit(repository, workspaceId, talentId)..load(),
    child: Builder(
      builder: (context) =>
          BlocConsumer<MarketplaceProfileCubit, MarketplaceProfileState>(
            listenWhen: (a, b) =>
                b.actionFailure != null && a.actionFailure != b.actionFailure,
            listener: (context, state) =>
                showMarketplaceFailure(context, state.actionFailure!),
            builder: (context, state) => PopScope<Object?>(
              // The list behind needs to know that the squad changed.
              canPop: !state.changed,
              onPopInvokedWithResult: (popped, _) {
                if (!popped) context.pop(true);
              },
              child: ClientPage(
                fab: ClientSupportButton(
                  workspaceId: workspaceId,
                  preview: preview,
                ),
                drawer: ClientDrawer(
                  workspaceId: workspaceId,
                  preview: preview,
                ),
                child: LocaleChangeListener(
                  onChanged: context.read<MarketplaceProfileCubit>().load,
                  child: Column(
                    children: [
                      const SizedBox(height: 4),
                      AppHomeHeader(workspaceId: workspaceId),
                      Expanded(child: _content(context, state)),
                    ],
                  ),
                ),
              ),
            ),
          ),
    ),
  );

  Widget _content(BuildContext context, MarketplaceProfileState state) {
    if (state.profile case final profile?) {
      return _Profile(
        profile: profile,
        busy: state.busy,
        workspaceId: workspaceId,
        preview: preview,
        replacing: replacing,
      );
    }
    if (state.failure case final failure?) {
      return MarketplaceFailure(
        failure: failure,
        onRetry: context.read<MarketplaceProfileCubit>().load,
      );
    }
    return const SingleChildScrollView(
      padding: EdgeInsetsDirectional.fromSTEB(16, 3, 16, 16),
      child: Column(
        children: [
          MarketplaceHeading(),
          SizedBox(height: 24),
          MarketplaceProfileSkeleton(),
        ],
      ),
    );
  }
}

class _Profile extends StatelessWidget {
  const _Profile({
    required this.profile,
    required this.busy,
    required this.workspaceId,
    required this.preview,
    required this.replacing,
  });
  final MarketplaceProfile profile;
  final bool busy;
  final String workspaceId;
  final bool preview;
  final ReplacementTarget? replacing;

  Future<void> _replace(
    BuildContext context,
    MarketplaceTalent talent,
    ReplacementTarget target,
  ) async {
    final cubit = context.read<MarketplaceProfileCubit>();
    final sent = await showReplacementOffer(
      context,
      talent: talent,
      target: target,
      send: (offer) async {
        if (!preview) return cubit.sendReplacement(target.itemId, offer);
        showPendingFeature(context, 'marketplace_replacement_send');
        return false;
      },
    );
    if (!sent || !context.mounted) return;
    showAppToast(
      context,
      'marketplace_replacement_sent'.tr(context: context),
      type: ToastType.success,
    );
    context.pop(true);
  }

  static const _value = TextStyle(
    fontSize: 14,
    height: 1.5,
    fontWeight: FontWeight.w600,
  );

  List<(String, Widget)> _facts(BuildContext context) {
    final talent = profile.talent;
    String count(String key, int value) =>
        key.tr(context: context, namedArgs: {'count': '$value'});
    final genderKey = 'marketplace_gender_${profile.gender}';
    return [
      if (talent.yearsOfExperience case final years?)
        (
          'marketplace_fact_experience',
          Text(count('marketplace_years', years), style: _value),
        ),
      if (profile.gender.isNotEmpty && trExists(genderKey, context: context))
        (
          'marketplace_fact_gender',
          Text(genderKey.tr(context: context), style: _value),
        ),
      if (profile.noticePeriodDays case final days?)
        (
          'marketplace_fact_notice',
          Text(count('marketplace_days', days), style: _value),
        ),
      if (profile.willingToRelocate case final relocate?)
        (
          'marketplace_fact_relocate',
          Text(
            (relocate ? 'workspace_yes' : 'workspace_no').tr(context: context),
            style: _value,
          ),
        ),
      if (talent.workTypes.isNotEmpty)
        (
          'marketplace_fact_work_type',
          Text(talent.workTypes.join(', '), style: _value),
        ),
      if (talent.workModes.isNotEmpty)
        (
          'marketplace_fact_work_mode',
          Text(talent.workModes.join(', '), style: _value),
        ),
      if (talent.location.isNotEmpty)
        ('marketplace_fact_location', Text(talent.location, style: _value)),
      if (talent.salary case final salary?)
        (
          'marketplace_fact_salary',
          MarketplaceSalary(
            salary: salary,
            style: _value.copyWith(color: QaderDesign.blue),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MarketplaceProfileCubit>();
    final talent = profile.talent;
    final sections = <Widget>[
      MarketplaceProfileHeader(talent: talent, facts: _facts(context)),
      if (MarketplaceSummarySection.hasContent(profile))
        MarketplaceSummarySection(profile: profile),
      if (profile.skills.isNotEmpty || profile.tools.isNotEmpty)
        MarketplaceSkillsSection(profile: profile),
      if (profile.experiences.isNotEmpty)
        MarketplaceExperienceSection(experiences: profile.experiences),
      if (profile.projects.isNotEmpty)
        MarketplaceProjectsSection(projects: profile.projects),
      if (profile.languages.isNotEmpty)
        MarketplaceLanguagesSection(languages: profile.languages),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const MarketplaceHeading(),
          for (final section in sections) ...[
            const SizedBox(height: 24),
            section,
          ],
          // Figma's profile frame shows no actions; these open what the
          // backend allows for the talent.
          if (profile.expertOpinionAvailable) ...[
            const SizedBox(height: 24),
            DefaultButton.compact(
              height: 44,
              isOutlined: true,
              text: 'marketplace_expert_title'.tr(context: context),
              onPressed: () => context.push(
                AppRouter.marketplaceOf(
                  workspaceId,
                  talentId: talent.id,
                  expertOpinion: true,
                  preview: preview,
                ),
              ),
            ),
          ],
          if (replacing case final target?) ...[
            const SizedBox(height: 12),
            DefaultButton.compact(
              height: 44,
              text: 'marketplace_use_as_replacement'.tr(context: context),
              onPressed: () => _replace(context, talent, target),
            ),
          ] else if (talent.canRemove) ...[
            const SizedBox(height: 12),
            DefaultButton.compact(
              height: 44,
              isOutlined: true,
              color: AppColors.red600,
              isLoading: busy,
              text: 'marketplace_remove_from_squad'.tr(context: context),
              onPressed: preview ? null : cubit.removeFromSquad,
            ),
          ] else if (talent.canAdd) ...[
            const SizedBox(height: 12),
            DefaultButton.compact(
              height: 44,
              isLoading: busy,
              icon: const Icon(
                Icons.person_add_alt_outlined,
                size: 18,
                color: Colors.white,
              ),
              text: 'marketplace_add_to_squad'.tr(context: context),
              onPressed: preview
                  ? () =>
                        showPendingFeature(context, 'marketplace_add_to_squad')
                  : cubit.addToSquad,
            ),
          ],
        ],
      ),
    );
  }
}
