import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/widgets/app_toast.dart';
import '../cubit/expert_opinion_cubit.dart';
import '../cubit/marketplace_profile_cubit.dart';
import 'marketplace_messages.dart';

/// Opens the checkout page, checks the payment when the client comes back
/// to the app, and shows what happened.
class ExpertPurchaseListener extends StatefulWidget {
  const ExpertPurchaseListener({super.key, required this.child});
  final Widget child;
  @override
  State<ExpertPurchaseListener> createState() => _ExpertPurchaseListenerState();
}

class _ExpertPurchaseListenerState extends State<ExpertPurchaseListener> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        final cubit = context.read<ExpertOpinionCubit>();
        if (cubit.state.checkout != null) cubit.checkPayment();
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _onEvent(BuildContext context, ExpertOpinionState state) async {
    if (state.actionFailure case final failure?) {
      showMarketplaceFailure(context, failure);
      return;
    }
    if (state.notice case final notice?) {
      final processing = notice == ExpertNotice.paymentProcessing;
      showAppToast(
        context,
        (processing
                ? 'marketplace_expert_processing'
                : 'marketplace_expert_not_paid')
            .tr(context: context),
        type: processing ? ToastType.info : ToastType.error,
      );
      return;
    }
    final checkout = state.checkout;
    if (checkout == null) return;
    final opened = await launchUrl(
      checkout.url,
      mode: LaunchMode.externalApplication,
    );
    if (opened || !context.mounted) return;
    showAppToast(
      context,
      'marketplace_expert_link_failed'.tr(context: context),
      type: ToastType.error,
    );
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
    listeners: [
      BlocListener<ExpertOpinionCubit, ExpertOpinionState>(
        listenWhen: (a, b) => a.event != b.event,
        listener: _onEvent,
      ),
      BlocListener<MarketplaceProfileCubit, MarketplaceProfileState>(
        listenWhen: (a, b) =>
            b.actionFailure != null && a.actionFailure != b.actionFailure,
        listener: (context, state) =>
            showMarketplaceFailure(context, state.actionFailure!),
      ),
    ],
    child: widget.child,
  );
}
