import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/hiring_follow_up.dart';
import '../../domain/entities/hiring_item.dart';
import 'hiring_copy.dart';
import 'hiring_widgets.dart';

/// The hired talent's contact details and contract. The contact comes from
/// [hired] once the request is completed; until then only its title and
/// "Available after contracting is completed" show. The contract is the
/// accepted offer, with [hired]'s final salary and start date.
class HiringAcceptedCards extends StatelessWidget {
  const HiringAcceptedCards({super.key, required this.item, this.hired});
  final HiringItem item;
  final HiredTalent? hired;

  HiringContract _contract(BuildContext context) {
    final offer = item.offer;
    final salary = hired?.salary;
    return HiringContract(
      statusLabel: '',
      salary: salary ?? offer.salary,
      currency: salary == null ? offer.currency : hired!.currency,
      workMode: hiringCode(context, offer.workMode),
      workType: hiringCode(context, item.workType),
      workingDays: hiringWorkingDays(context, offer),
      workingHours: hiringWorkingHours(context, offer),
      startDate: hired?.startDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    final contact = hired?.contact ?? item.contact;
    final contract = item.contract ?? _contract(context);
    final locale = context.locale.toString();
    return Column(
      children: [
        if (contact == null)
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
            ],
          )
        else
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
                spacing: 12,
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
                spacing: 12,
                children: [
                  Expanded(
                    child: HiringFact(
                      'hiring_phone',
                      hiringPhone(contact.phone),
                    ),
                  ),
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
                if (contract.statusLabel.isNotEmpty)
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
              spacing: 12,
              children: [
                Expanded(
                  child: HiringFact(
                    'hiring_final_salary',
                    hiringMonthly(context, contract.salary, contract.currency),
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
              spacing: 12,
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
                        : DateFormat.yMMMMd(locale).format(contract.startDate!),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
