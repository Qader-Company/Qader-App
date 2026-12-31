import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_team.dart';
import '../../domain/repositories/hiring_repository.dart';
import '../cubit/build_team_cubit.dart';
import '../widgets/apply_all_card.dart';
import '../widgets/empty_team_card.dart';
import '../widgets/hiring_page.dart';
import '../widgets/team_member_card.dart';
import '../widgets/team_summary_card.dart';

/// "Build Your Team": the offer to each talent of the squad, what the team
/// costs, and Confirm, which creates the hiring request. The preview goes
/// on to a sample payment review instead.
class BuildTeamView extends StatelessWidget {
  const BuildTeamView({
    super.key,
    required this.repository,
    required this.workspaceId,
    this.preview = false,
  });
  final HiringRepository repository;
  final String workspaceId;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => BuildTeamCubit(repository, workspaceId)..load(),
    child: Builder(
      builder: (context) => HiringPage(
        workspaceId: workspaceId,
        preview: preview,
        onLocaleChanged: context.read<BuildTeamCubit>().load,
        child: BlocConsumer<BuildTeamCubit, BuildTeamState>(
          listenWhen: (before, now) =>
              now.created != before.created ||
              (now.sendFailure != null &&
                  now.sendFailure != before.sendFailure),
          listener: _onResult,
          buildWhen: (before, now) =>
              before.team != now.team || before.failure != now.failure,
          builder: (context, state) => HiringBody<HiringTeam>(
            data: state.team,
            failure: state.failure,
            onRetry: context.read<BuildTeamCubit>().load,
            builder: (team) =>
                _Form(team: team, workspaceId: workspaceId, preview: preview),
          ),
        ),
      ),
    ),
  );

  /// After creating, the request's page replaces the form, so Back does
  /// not submit it twice.
  void _onResult(BuildContext context, BuildTeamState state) {
    if (state.created) {
      showAppToast(
        context,
        'hiring_request_created'.tr(context: context),
        type: ToastType.success,
      );
      context.pushReplacement(
        AppRouter.hiringRequestsOf(workspaceId, requestId: state.createdId),
      );
    } else if (state.sendFailure case final failure?) {
      final message = failure.message;
      showAppToast(
        context,
        message == 'service_pending' || message.startsWith('hiring_')
            ? message.tr(context: context)
            : message,
        type: ToastType.error,
      );
    }
  }
}

class _Form extends StatefulWidget {
  const _Form({
    required this.team,
    required this.workspaceId,
    required this.preview,
  });
  final HiringTeam team;
  final String workspaceId;
  final bool preview;
  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _form = GlobalKey<FormState>();

  void _confirm() {
    if (_form.currentState!.validateGranularly().isNotEmpty) return;
    context.read<BuildTeamCubit>().submit();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<BuildTeamCubit>();
    final team = widget.team;
    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'hiring_build_team'.tr(context: context),
                        style: const TextStyle(
                          fontSize: 20,
                          height: 1.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'hiring_build_team_hint'.tr(context: context),
                        style: const TextStyle(
                          fontSize: 10,
                          height: 1.5,
                          color: AppColors.neutral600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Badge.count(
                  count: team.candidates.length,
                  isLabelVisible: team.candidates.isNotEmpty,
                  backgroundColor: AppColors.red600,
                  child: const Icon(
                    Icons.groups_outlined,
                    color: QaderDesign.ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (team.candidates.isEmpty)
              EmptyTeamCard(
                workspaceId: widget.workspaceId,
                preview: widget.preview,
              )
            else ...[
              BlocBuilder<BuildTeamCubit, BuildTeamState>(
                buildWhen: (a, b) =>
                    a.checked != b.checked || a.terms != b.terms,
                builder: (context, state) => ApplyAllCard(
                  allChecked: state.allChecked,
                  checkedCount: state.checked.length,
                  interview: state.checkedInterview,
                  onToggleAll: cubit.toggleAll,
                  onInterview: cubit.setInterview,
                ),
              ),
              for (var i = 0; i < team.candidates.length; i++) ...[
                const SizedBox(height: 12),
                BlocBuilder<BuildTeamCubit, BuildTeamState>(
                  buildWhen: (a, b) =>
                      a.terms[i] != b.terms[i] ||
                      a.sending != b.sending ||
                      a.checked.contains(team.candidates[i].talentId) !=
                          b.checked.contains(team.candidates[i].talentId),
                  builder: (context, state) {
                    final candidate = team.candidates[i];
                    return TeamMemberCard(
                      key: ValueKey(candidate.talentId),
                      team: team,
                      candidate: candidate,
                      terms: state.terms[i],
                      currency: state.currency,
                      checked: state.checked.contains(candidate.talentId),
                      onChecked: () => cubit.toggleChecked(candidate.talentId),
                      onChanged: (terms) => cubit.setTerms(i, terms),
                      onRemove: state.sending
                          ? null
                          : () => cubit.remove(candidate.talentId),
                    );
                  },
                ),
              ],
              const SizedBox(height: 16),
              BlocBuilder<BuildTeamCubit, BuildTeamState>(
                buildWhen: (a, b) =>
                    a.summary != b.summary || a.sending != b.sending,
                builder: (context, state) => TeamSummaryCard(
                  summary: state.summary,
                  currency: state.currency,
                  currencyName: state.currencyName,
                  sending: state.sending,
                  onConfirm: _confirm,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
