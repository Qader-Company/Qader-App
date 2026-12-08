import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_item.dart';
import 'hiring_widgets.dart';

/// The hired talent's contact details and contract.
class HiringAcceptedCards extends StatelessWidget {
  const HiringAcceptedCards({super.key, required this.item});
  final HiringItem item;

  @override
  Widget build(BuildContext context) {
    final contact = item.contact;
    final contract = item.contract;
    final locale = context.locale.toString();
    return Column(
      children: [
        if (contact != null)
          HiringCard(
            children: [
              Text(
                'hiring_contact_title'.tr(context: context),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              HiringChip(
                'hiring_contact_after_contract'.tr(context: context),
                background: AppColors.neutral100,
                foreground: AppColors.neutral600,
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: HiringFact('hiring_full_name', contact.fullName),
                  ),
                  Expanded(child: HiringFact('hiring_email', contact.email)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: HiringFact('hiring_phone', contact.phone)),
                  Expanded(
                    child: HiringFact('hiring_country', contact.location),
                  ),
                ],
              ),
              if (contact.linkedIn.isNotEmpty) ...[
                const SizedBox(height: 8),
                HiringFact(
                  'hiring_linkedin',
                  contact.linkedIn,
                  valueStyle: const TextStyle(
                    fontSize: 12,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: QaderDesign.primary,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ],
          ),
        if (contract != null) ...[
          const SizedBox(height: 16),
          HiringCard(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'hiring_contract_status'.tr(context: context),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  HiringChip(
                    contract.statusLabel,
                    background: AppColors.orange50,
                    foreground: AppColors.orange600,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: HiringFact(
                      'hiring_final_salary',
                      hiringMonthly(
                        context,
                        contract.salary,
                        contract.currency,
                      ),
                    ),
                  ),
                  Expanded(
                    child: HiringFact('hiring_work_mode', contract.workMode),
                  ),
                  Expanded(
                    child: HiringFact('hiring_work_type', contract.workType),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: HiringFact(
                      'hiring_working_days',
                      contract.workingDays,
                    ),
                  ),
                  Expanded(
                    child: HiringFact(
                      'hiring_working_hours',
                      contract.workingHours,
                    ),
                  ),
                  Expanded(
                    child: HiringFact(
                      'hiring_start_date',
                      contract.startDate == null
                          ? '-'
                          : DateFormat.yMMMMd(
                              locale,
                            ).format(contract.startDate!),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ],
    );
  }
}
