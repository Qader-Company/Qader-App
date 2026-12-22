import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/maybe_read.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../../auth/presentation/cubit/auth_session_cubit.dart';
import '../../domain/repositories/account_repository.dart';
import '../cubit/delete_account_cubit.dart';

/// "Delete account", behind a confirmation. Once deleted the backend has
/// already revoked the tokens, so the session ends and the user goes back
/// to choosing a role, as after logging out.
class DeleteAccountButton extends StatelessWidget {
  const DeleteAccountButton({super.key, this.repository});

  /// The account to delete; the talent's from the app when `null`.
  final AccountRepository? repository;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (context) =>
        DeleteAccountCubit(repository ?? context.read<AccountRepository>()),
    child: BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
      listenWhen: (previous, current) =>
          current.failure != null ||
          current.blocker != null ||
          (current.deleted && !previous.deleted),
      listener: _onResult,
      builder: (context, state) => DefaultButton.compact(
        height: 48,
        isOutlined: true,
        isLoading: state.busy,
        color: AppColors.red600,
        textColor: AppColors.red600,
        icon: const Icon(
          Icons.delete_outline_rounded,
          size: 20,
          color: AppColors.red600,
        ),
        text: 'settings_delete_account'.tr(context: context),
        onPressed: () async {
          final cubit = context.read<DeleteAccountCubit>();
          if (!await cubit.check() || !context.mounted) return;
          if (await confirmDeleteAccount(context)) await cubit.delete();
        },
      ),
    ),
  );

  static Future<void> _onResult(
    BuildContext context,
    DeleteAccountState state,
  ) async {
    if (state.blocker ?? state.failure?.message case final message?) {
      showAppToast(
        context,
        message.startsWith('settings_')
            ? message.tr(context: context)
            : message,
        type: ToastType.error,
      );
      return;
    }
    final message = state.deletedMessage ?? '';
    showAppToast(
      context,
      message.isNotEmpty
          ? message
          : 'settings_delete_done'.tr(context: context),
      type: ToastType.success,
    );
    final router = GoRouter.of(context);
    await context.maybeRead<AuthSessionCubit>()?.logout();
    router.go(AppRouter.chooseRole);
  }
}

/// "Delete your account?": true when the user confirms.
Future<bool> confirmDeleteAccount(BuildContext context) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.warning_amber_rounded,
                size: 28,
                color: AppColors.red600,
              ),
              const SizedBox(height: 8),
              Text(
                'settings_delete_title'.tr(context: context),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.5,
                  fontWeight: FontWeight.w500,
                  color: QaderDesign.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'settings_delete_body'.tr(context: context),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.neutral600,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: DefaultButton.compact(
                      height: 44,
                      isOutlined: true,
                      color: AppColors.neutral300,
                      textColor: QaderDesign.ink,
                      text: 'settings_delete_cancel'.tr(context: context),
                      onPressed: () => Navigator.pop(context, false),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DefaultButton.compact(
                      height: 44,
                      color: AppColors.red600,
                      text: 'settings_delete_confirm'.tr(context: context),
                      onPressed: () => Navigator.pop(context, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ) ??
    false;
