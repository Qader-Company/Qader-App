import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_request.dart';
import '../../domain/repositories/hiring_repository.dart';
import '../cubit/hiring_load_cubit.dart';
import '../widgets/hiring_page.dart';
import '../widgets/hiring_request_cards.dart';

typedef _Cubit = HiringLoadCubit<HiringRequestList>;
typedef _State = HiringLoadState<HiringRequestList>;

/// "Hiring Requests" of the workspace. Built from Figma; only the preview
/// routes open it, and the search and filters say they are not connected yet.
class HiringRequestsView extends StatelessWidget {
  const HiringRequestsView({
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
    create: (_) => _Cubit(() => repository.requests(workspaceId))..load(),
    child: Builder(
      builder: (context) => HiringPage(
        workspaceId: workspaceId,
        preview: preview,
        onLocaleChanged: context.read<_Cubit>().load,
        child: BlocBuilder<_Cubit, _State>(
          builder: (context, state) => HiringBody<HiringRequestList>(
            data: state.data,
            failure: state.failure,
            onRetry: context.read<_Cubit>().load,
            builder: (list) => _List(
              list: list,
              onOpen: (request) => context.push(
                AppRouter.hiringRequestsOf(
                  workspaceId,
                  requestId: request.id,
                  preview: preview,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _List extends StatelessWidget {
  const _List({required this.list, required this.onOpen});
  final HiringRequestList list;
  final ValueChanged<HiringRequestSummary> onOpen;

  @override
  Widget build(BuildContext context) {
    final requests = list.requests;
    return ListView.separated(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 96),
      itemCount: requests.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, index) => index == 0
          ? _Header(workspaceName: list.workspaceName)
          : HiringRequestCard(
              request: requests[index - 1],
              onTap: () => onOpen(requests[index - 1]),
            ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.workspaceName});
  final String workspaceName;

  @override
  Widget build(BuildContext context) {
    void pending() => showPendingFeature(context, 'hiring_requests_title');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'hiring_requests_title'.tr(context: context),
          style: const TextStyle(
            fontSize: 20,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (workspaceName.isNotEmpty)
          Text(
            'hiring_active_workspace_name'.tr(
              context: context,
              namedArgs: {'name': workspaceName},
            ),
            style: const TextStyle(
              fontSize: 12,
              height: 1.5,
              color: AppColors.neutral600,
            ),
          ),
        const SizedBox(height: 12),
        TextField(
          readOnly: true,
          onTap: pending,
          style: const TextStyle(fontSize: 14, height: 20 / 14),
          decoration: InputDecoration(
            hintText: 'marketplace_search_hint'.tr(context: context),
            hintStyle: const TextStyle(
              fontSize: 14,
              height: 20 / 14,
              color: AppColors.neutral500,
            ),
            prefixIcon: const Icon(
              Icons.search,
              size: 22,
              color: QaderDesign.ink,
            ),
            suffixIcon: IconButton(
              tooltip: 'marketplace_filters'.tr(context: context),
              onPressed: pending,
              icon: const Icon(
                Icons.tune,
                size: 18,
                color: QaderDesign.primary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _Selector('hiring_all_statuses', onTap: pending)),
            const SizedBox(width: 12),
            Expanded(child: _Selector('hiring_all_dates', onTap: pending)),
          ],
        ),
      ],
    );
  }
}

/// A closed dropdown ("All Statuses"); the choices come with the API.
class _Selector extends StatelessWidget {
  const _Selector(this.labelKey, {required this.onTap});
  final String labelKey;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
      side: const BorderSide(color: AppColors.neutral300),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                labelKey.tr(context: context),
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  height: 20 / 14,
                  color: AppColors.neutral600,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down,
              size: 20,
              color: AppColors.neutral600,
            ),
          ],
        ),
      ),
    ),
  );
}
