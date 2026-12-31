import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_request.dart';
import 'hiring_copy.dart';
import 'hiring_widgets.dart';

/// `Jan 4, 2025` in the app language, or an empty string.
String hiringDate(BuildContext context, DateTime? date) => date == null
    ? ''
    : DateFormat.yMMMd(context.locale.toLanguageTag()).format(date);

const _labelStyle = TextStyle(
  fontSize: 12,
  height: 1.5,
  color: AppColors.neutral500,
);

/// A request of the "Hiring Requests" list.
class HiringRequestCard extends StatelessWidget {
  const HiringRequestCard({
    super.key,
    required this.request,
    required this.onTap,
  });
  final HiringRequestSummary request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final percent = (request.progress.clamp(0, 1) * 100).round();
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.neutral200),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _CodeRow(
                code: request.code,
                size: 18,
                chip: HiringChip(
                  request.statusLabel,
                  background: AppColors.green50,
                  foreground: AppColors.green700,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _Fact(
                      'hiring_number_of_talents',
                      'hiring_talents_count'.plural(
                        request.talents,
                        context: context,
                      ),
                    ),
                  ),
                  Expanded(
                    child: _Fact(
                      'hiring_created_date',
                      hiringDate(context, request.createdAt),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text('hiring_progress'.tr(context: context), style: _labelStyle),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: request.progress.clamp(0, 1).toDouble(),
                        minHeight: 6,
                        color: QaderDesign.blue,
                        backgroundColor: AppColors.neutral100,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '$percent%',
                    style: const TextStyle(fontSize: 14, height: 1.5),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The top card of a request's page.
class HiringRequestHeader extends StatelessWidget {
  const HiringRequestHeader({super.key, required this.request});
  final HiringRequest request;

  @override
  Widget build(BuildContext context) => HiringCard(
    children: [
      _CodeRow(
        code: request.code,
        size: 20,
        chip: HiringChip(request.statusLabel),
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          _Fact('hiring_created_date', hiringDate(context, request.createdAt)),
          const SizedBox(width: 24),
          Flexible(
            child: _Fact(
              'hiring_active_workspace',
              request.workspaceName,
              valueColor: QaderDesign.primary,
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          _OutlinedChip(
            'hiring_managed_count'.tr(
              context: context,
              namedArgs: {'count': '${request.managed}'},
            ),
            color: QaderDesign.primary,
          ),
          _OutlinedChip(
            'hiring_one_time_count'.tr(
              context: context,
              namedArgs: {'count': '${request.oneTime}'},
            ),
            color: QaderDesign.ink,
            border: AppColors.neutral400,
          ),
        ],
      ),
    ],
  );
}

/// One talent of a request, with "View Details".
class HiringRequestItemCard extends StatelessWidget {
  const HiringRequestItemCard({
    super.key,
    required this.item,
    required this.onDetails,
  });
  final HiringRequestItem item;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (item.stage) {
      HiringRequestStage.completed => (AppColors.green50, AppColors.green700),
      HiringRequestStage.readyForContract => (
        AppColors.purple50,
        AppColors.purple600,
      ),
      HiringRequestStage.interviewScheduling => (
        AppColors.orange50,
        AppColors.orange600,
      ),
      HiringRequestStage.waitingForResponse => (
        AppColors.yellow50,
        AppColors.yellow700,
      ),
      HiringRequestStage.cancelled => (AppColors.red50, AppColors.red600),
    };
    return HiringCard(
      children: [
        Row(
          children: [
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: InkWell(
                  onTap: onDetails,
                  child: Text(
                    item.talentCode,
                    style: const TextStyle(
                      fontSize: 16,
                      height: 1.5,
                      fontWeight: FontWeight.w600,
                      color: QaderDesign.primary,
                      decoration: TextDecoration.underline,
                      decorationColor: QaderDesign.primary,
                    ),
                  ),
                ),
              ),
            ),
            HiringChip(
              item.statusLabel.isNotEmpty
                  ? item.statusLabel
                  : 'hiring_stage_${item.stage.name}'.tr(context: context),
              background: background,
              foreground: foreground,
            ),
          ],
        ),
        Text(
          item.jobTitle,
          style: const TextStyle(
            fontSize: 14,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        _FactRow(
          start: _Fact(
            'hiring_offered_salary',
            hiringMonthly(context, item.salary, item.currency),
            strong: true,
          ),
          end: _Fact(
            'hiring_contract_type',
            hiringContract(context, item.contractType, item.contractCode),
            strong: true,
            end: true,
          ),
        ),
        const SizedBox(height: 12),
        _FactRow(
          start: _Fact(
            'hiring_interview_preference',
            (item.interviewRequired
                    ? 'hiring_interview_preference_required'
                    : 'hiring_interview_preference_none')
                .tr(context: context),
            strong: true,
          ),
          end: _Fact(
            'hiring_last_update',
            hiringDate(context, item.updatedAt),
            strong: true,
            end: true,
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: onDetails,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'hiring_view_details'.tr(context: context),
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                  color: QaderDesign.primary,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.arrow_forward,
                size: 16,
                color: QaderDesign.primary,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CodeRow extends StatelessWidget {
  const _CodeRow({required this.code, required this.size, required this.chip});
  final String code;
  final double size;
  final Widget chip;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          code,
          style: TextStyle(
            fontSize: size,
            height: 1.5,
            fontWeight: FontWeight.w600,
            color: QaderDesign.ink,
          ),
        ),
      ),
      chip,
    ],
  );
}

class _FactRow extends StatelessWidget {
  const _FactRow({required this.start, required this.end});
  final Widget start;
  final Widget end;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(child: start),
      const SizedBox(width: 8),
      Expanded(child: end),
    ],
  );
}

/// A small grey label above its value.
class _Fact extends StatelessWidget {
  const _Fact(
    this.labelKey,
    this.value, {
    this.strong = false,
    this.end = false,
    this.valueColor,
  });
  final String labelKey;
  final String value;
  final bool strong;
  final bool end;
  final Color? valueColor;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: end ? CrossAxisAlignment.end : CrossAxisAlignment.start,
    children: [
      Text(labelKey.tr(context: context), style: _labelStyle),
      const SizedBox(height: 4),
      Text(
        value,
        textAlign: end ? TextAlign.end : TextAlign.start,
        style: TextStyle(
          fontSize: 14,
          height: 1.5,
          fontWeight: strong || valueColor != null
              ? FontWeight.w600
              : FontWeight.w400,
          color: valueColor ?? QaderDesign.ink,
        ),
      ),
    ],
  );
}

class _OutlinedChip extends StatelessWidget {
  const _OutlinedChip(this.text, {required this.color, Color? border})
    : border = border ?? color;
  final String text;
  final Color color;
  final Color border;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(6),
      border: Border.all(color: border),
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 12, height: 1.5, color: color),
    ),
  );
}
