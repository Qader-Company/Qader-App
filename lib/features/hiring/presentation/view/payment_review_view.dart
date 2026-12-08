import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../domain/entities/payment_review.dart';
import '../../domain/repositories/hiring_repository.dart';
import '../cubit/hiring_load_cubit.dart';
import '../widgets/hiring_page.dart';
import '../widgets/hiring_widgets.dart';
import '../widgets/receipt_sheet.dart';

typedef _Cubit = HiringLoadCubit<PaymentReview>;
typedef _State = HiringLoadState<PaymentReview>;

/// "Review and confirm payment" of a hiring request, then the transfer
/// receipt. Built from Figma; only the preview routes open it.
class PaymentReviewView extends StatelessWidget {
  const PaymentReviewView({
    super.key,
    required this.repository,
    required this.workspaceId,
    required this.requestId,
    this.preview = false,
  });
  final HiringRepository repository;
  final String workspaceId;
  final String requestId;
  final bool preview;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        _Cubit(() => repository.paymentReview(workspaceId, requestId))..load(),
    child: Builder(
      builder: (context) => HiringPage(
        workspaceId: workspaceId,
        preview: preview,
        onLocaleChanged: context.read<_Cubit>().load,
        child: BlocBuilder<_Cubit, _State>(
          builder: (context, state) => HiringBody<PaymentReview>(
            data: state.data,
            failure: state.failure,
            onRetry: context.read<_Cubit>().load,
            builder: (review) => _Review(review: review),
          ),
        ),
      ),
    ),
  );
}

class _Review extends StatelessWidget {
  const _Review({required this.review});
  final PaymentReview review;

  @override
  Widget build(BuildContext context) {
    String t(String key) => key.tr(context: context);
    final pending = t('hiring_fees_pending');
    return ListView(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 3, 16, 96),
      children: [
        Text(
          t('hiring_payment_title'),
          style: const TextStyle(
            fontSize: 20,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        Text(
          t('hiring_payment_hint'),
          style: const TextStyle(fontSize: 12, height: 1.5),
        ),
        const SizedBox(height: 4),
        Text.rich(
          TextSpan(
            text: review.requestCode,
            style: const TextStyle(color: QaderDesign.primary),
            children: [
              TextSpan(
                text:
                    '  ·  ${review.requestName}  ·  '
                    '${'hiring_talents_count'.tr(context: context, namedArgs: {'count': '${review.items.length}'})}',
                style: const TextStyle(color: AppColors.neutral600),
              ),
            ],
          ),
          style: const TextStyle(fontSize: 10, height: 1.5),
        ),
        const SizedBox(height: 16),
        for (final item in review.items) ...[
          HiringCard(
            children: [
              Text(
                item.title,
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                '${item.talentCode} · ${item.contractType}',
                style: hiringLabel,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: HiringFact(
                      'hiring_monthly_salary',
                      hiringMonthly(context, item.salary, review.currency),
                    ),
                  ),
                  Expanded(
                    child: HiringFact('hiring_fees', switch (item.fee) {
                      final num fee => hiringMoney(fee, review.currency),
                      null => pending,
                    }),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
        ],
        if (!review.feesConfirmed) ...[
          HiringNotice(
            tone: HiringTone.info,
            icon: Icons.info_outline,
            body: t('hiring_fees_not_set'),
          ),
          const SizedBox(height: 12),
        ],
        if (review.bank case final bank?) ...[
          _BankCard(bank: bank, review: review),
          const SizedBox(height: 12),
        ],
        HiringCard(
          color: AppColors.neutral50,
          border: AppColors.neutral50,
          children: [
            HiringRow(
              '${t('hiring_salary_subtotal')}\n'
              '${'hiring_talents_count'.tr(context: context, namedArgs: {'count': '${review.items.length}'})}',
              hiringMonthly(context, review.salaries, review.currency),
              strong: true,
            ),
            HiringRow(t('hiring_total_fees'), switch (review.totalFees) {
              final num fees => hiringMoney(fees, review.currency),
              null => pending,
            }),
            const Divider(color: AppColors.neutral200),
            if (review.feesConfirmed)
              HiringRow(
                t('hiring_final_total'),
                hiringMoney(
                  review.salaries + (review.totalFees ?? 0),
                  review.currency,
                ),
                strong: true,
              )
            else ...[
              Text(
                t('hiring_final_total'),
                style: const TextStyle(
                  fontSize: 12,
                  height: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                t('hiring_pending_fee_confirmation'),
                style: const TextStyle(fontSize: 12, height: 1.5),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        DefaultButton.compact(
          height: 44,
          isOutlined: true,
          color: AppColors.neutral300,
          textColor: QaderDesign.ink,
          text: t('cancel'),
          onPressed: () => context.pop(),
        ),
        const SizedBox(height: 8),
        DefaultButton.compact(
          height: 44,
          text: t('hiring_confirm_payment'),
          onPressed: () => showReceiptSheet(context),
        ),
      ],
    );
  }
}

class _BankCard extends StatelessWidget {
  const _BankCard({required this.bank, required this.review});
  final BankDetails bank;
  final PaymentReview review;

  @override
  Widget build(BuildContext context) => HiringCard(
    children: [
      Text(
        'hiring_bank_details'.tr(context: context),
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      Text(
        'hiring_bank_method'.tr(
          context: context,
          namedArgs: {'method': bank.method},
        ),
        style: hiringLabel,
      ),
      const Divider(height: 24, color: AppColors.neutral200),
      if (review.amountToTransfer case final amount?) ...[
        HiringFact(
          'hiring_amount_to_transfer',
          hiringMoney(amount, review.currency, cents: true),
          valueStyle: const TextStyle(
            fontSize: 18,
            height: 1.5,
            fontWeight: FontWeight.w600,
          ),
        ),
        const Divider(height: 24, color: AppColors.neutral200),
      ],
      Row(
        children: [
          Expanded(child: HiringFact('hiring_transfer_method', bank.method)),
          Expanded(child: HiringFact('hiring_currency', bank.currencyCode)),
        ],
      ),
      const SizedBox(height: 8),
      HiringFact('hiring_iban', bank.iban),
      const SizedBox(height: 8),
      HiringFact('hiring_account_name', bank.accountName),
      const SizedBox(height: 8),
      HiringFact('hiring_account_number', bank.accountNumber),
    ],
  );
}
