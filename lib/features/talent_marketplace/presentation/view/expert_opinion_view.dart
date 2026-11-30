import 'dart:ui';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/app_home_header.dart';
import '../../../../core/widgets/client_drawer.dart';
import '../../../../core/widgets/client_page.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/locale_change_listener.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/marketplace_talent.dart';
import '../../domain/repositories/marketplace_repository.dart';
import '../cubit/marketplace_profile_cubit.dart';
import '../widgets/marketplace_card.dart';
import '../widgets/marketplace_messages.dart';
import '../widgets/marketplace_profile_sections.dart';
import '../widgets/marketplace_skeleton.dart';

/// What the Qader Expert Opinion includes, before it is bought. Figma shows
/// a price, but no API answer carries one yet, so none is shown; buying and
/// the report itself come with the payment flow.
class ExpertOpinionView extends StatelessWidget {
  const ExpertOpinionView({
    super.key,
    required this.repository,
    required this.workspaceId,
    required this.talentId,
    this.preview = false,
  });
  final MarketplaceRepository repository;
  final String workspaceId;
  final String talentId;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        MarketplaceProfileCubit(repository, workspaceId, talentId)..load(),
    child: ClientPage(
      fab: const ClientSupportButton(),
      drawer: ClientDrawer(workspaceId: workspaceId, preview: preview),
      child: Builder(
        builder: (context) => LocaleChangeListener(
          onChanged: context.read<MarketplaceProfileCubit>().load,
          child: Column(
            children: [
              const SizedBox(height: 4),
              const AppHomeHeader(),
              Expanded(
                child:
                    BlocBuilder<
                      MarketplaceProfileCubit,
                      MarketplaceProfileState
                    >(
                      builder: (context, state) {
                        if (state.profile case final profile?) {
                          return _Opinion(talent: profile.talent);
                        }
                        if (state.failure case final failure?) {
                          return MarketplaceFailure(
                            failure: failure,
                            onRetry: context
                                .read<MarketplaceProfileCubit>()
                                .load,
                          );
                        }
                        return const SingleChildScrollView(
                          padding: EdgeInsets.all(16),
                          child: MarketplaceProfileSkeleton(),
                        );
                      },
                    ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Opinion extends StatelessWidget {
  const _Opinion({required this.talent});
  final MarketplaceTalent talent;

  static const _included = [
    'scores',
    'salary',
    'strengths',
    'considerations',
    'feedback',
    'tips',
  ];
  static const _value = TextStyle(
    fontSize: 12,
    height: 1.5,
    fontWeight: FontWeight.w600,
  );

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 96),
    child: Column(
      children: [
        MarketplaceProfileHeader(
          talent: talent,
          compactFacts: true,
          facts: [
            if (talent.yearsOfExperience case final years?)
              (
                'marketplace_fact_experience',
                Text(
                  'marketplace_years'.tr(
                    context: context,
                    namedArgs: {'count': '$years'},
                  ),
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
              (
                'marketplace_fact_location',
                Text(talent.location, style: _value),
              ),
          ],
        ),
        const SizedBox(height: 24),
        MarketplaceCard(
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 16,
                  backgroundColor: AppColors.paleBlue,
                  child: Icon(
                    Icons.auto_awesome_outlined,
                    size: 16,
                    color: QaderDesign.blue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'marketplace_expert_title'.tr(context: context),
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: QaderDesign.blue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'marketplace_expert_intro'.tr(context: context),
              style: const TextStyle(fontSize: 12, height: 1.5),
            ),
            const SizedBox(height: 16),
            Text(
              'marketplace_expert_included'.tr(context: context),
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            for (final key in _included) ...[
              const SizedBox(height: 16),
              _Included(key),
            ],
            const SizedBox(height: 16),
            const _LockedPreview(),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.paleBlue,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.neutral200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'marketplace_expert_one_time'.tr(context: context),
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.neutral500,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'marketplace_expert_payment'.tr(context: context),
                style: const TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  color: AppColors.neutral500,
                ),
              ),
              const SizedBox(height: 12),
              DefaultButton.compact(
                height: 48,
                text: 'marketplace_expert_buy'.tr(context: context),
                onPressed: () =>
                    showPendingFeature(context, 'marketplace_expert_buy'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Included extends StatelessWidget {
  const _Included(this.name);
  final String name;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.stars_outlined, size: 20, color: QaderDesign.primary),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'marketplace_expert_${name}_title'.tr(context: context),
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'marketplace_expert_${name}_body'.tr(context: context),
              style: const TextStyle(
                fontSize: 14,
                height: 20 / 14,
                color: AppColors.neutral500,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

/// Blurred scores: there is nothing to read before buying.
class _LockedPreview extends StatelessWidget {
  const _LockedPreview();
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(sigmaX: 3, sigmaY: 3),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'marketplace_expert_preview'.tr(context: context),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 16),
                    const Text('• • • • •   1   2   3   4   5'),
                    const SizedBox(height: 16),
                    const Text('• • • • • •   1   2   3   4   5'),
                  ],
                ),
              ),
            ),
          ),
          const Icon(Icons.lock_outline, size: 24, color: QaderDesign.primary),
        ],
      ),
    ),
  );
}
