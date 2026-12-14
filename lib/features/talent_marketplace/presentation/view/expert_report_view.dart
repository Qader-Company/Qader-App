import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/app_home_header.dart';
import '../../../../core/widgets/client_drawer.dart';
import '../../../../core/widgets/client_page.dart';
import '../../../../core/widgets/locale_change_listener.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/expert_report.dart';
import '../../domain/repositories/marketplace_repository.dart';
import '../cubit/marketplace_profile_cubit.dart';
import '../widgets/expert_report_body.dart';
import '../widgets/marketplace_messages.dart';
import '../widgets/marketplace_skeleton.dart';

/// The sample Expert Opinion of the preview routes. Signed in, the report
/// shows on the Expert Opinion screen once bought.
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
      fab: ClientSupportButton(workspaceId: workspaceId, preview: preview),
      drawer: ClientDrawer(workspaceId: workspaceId, preview: preview),
      child: Builder(
        builder: (context) => LocaleChangeListener(
          onChanged: context.read<MarketplaceProfileCubit>().load,
          child: Column(
            children: [
              const SizedBox(height: 4),
              AppHomeHeader(workspaceId: workspaceId),
              Expanded(
                child:
                    BlocBuilder<
                      MarketplaceProfileCubit,
                      MarketplaceProfileState
                    >(
                      builder: (context, state) {
                        if (state.profile case final profile?) {
                          return ExpertReportBody(
                            talent: profile.talent,
                            report: report,
                            onAddToSquad: () => showPendingFeature(
                              context,
                              'marketplace_add_to_squad',
                            ),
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
