import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/app_home_header.dart';
import '../../../../core/widgets/client_drawer.dart';
import '../../../../core/widgets/client_page.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/locale_change_listener.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/expert_report.dart';
import '../../domain/entities/marketplace_talent.dart';
import '../../domain/repositories/marketplace_repository.dart';
import '../cubit/marketplace_profile_cubit.dart';
import '../widgets/expert_report_parts.dart';
import '../widgets/marketplace_messages.dart';
import '../widgets/marketplace_profile_sections.dart';
import '../widgets/marketplace_skeleton.dart';

/// The bought Qader Expert Opinion. Built from Figma on sample data: the
/// API keeps the report until the purchase, which is not connected yet.
class ExpertReportView extends StatelessWidget {
  const ExpertReportView({
    super.key,
    required this.repository,
    required this.report,
    required this.workspaceId,
    required this.talentId,
    this.preview = false,
  });
  final MarketplaceRepository repository;
  final ExpertReport report;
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
                          return _Report(
                            talent: profile.talent,
                            report: report,
                          );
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

class _Report extends StatelessWidget {
  const _Report({required this.talent, required this.report});
  final MarketplaceTalent talent;
  final ExpertReport report;

  @override
  Widget build(BuildContext context) {
    final texts = [
      ('marketplace_report_hr', report.hrReport, false),
      ('marketplace_report_technical', report.technicalReport, false),
      ('marketplace_report_psychology', report.psychologyReport, false),
      ('marketplace_report_final', report.finalFeedback, true),
    ];
    return SingleChildScrollView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 96),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MarketplaceProfileHeader(
            talent: talent,
            compactFacts: true,
            facts: marketplaceCompactFacts(context, talent),
          ),
          const SizedBox(height: 24),
          ExpertCriteriaCard(criteria: report.criteria),
          for (final (label, text, required) in texts)
            if (text.isNotEmpty) ...[
              const SizedBox(height: 16),
              ExpertReportText(label: label, text: text, required: required),
            ],
          const SizedBox(height: 16),
          DefaultButton.compact(
            height: 44,
            icon: const Icon(
              Icons.person_add_alt_outlined,
              size: 18,
              color: Colors.white,
            ),
            text: 'marketplace_add_to_squad'.tr(context: context),
            onPressed: () =>
                showPendingFeature(context, 'marketplace_add_to_squad'),
          ),
        ],
      ),
    );
  }
}
