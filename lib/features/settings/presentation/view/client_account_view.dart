import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/maybe_read.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/default_button.dart';
import '../../../../core/widgets/qader_design.dart';
import '../../../auth/presentation/cubit/auth_session_cubit.dart';
import '../../domain/repositories/account_repository.dart';
import '../widgets/delete_account_button.dart';
import '../widgets/settings_identity_card.dart';
import '../widgets/settings_scaffold.dart';

/// The client's account, in the look of the talent's settings: who is signed
/// in, the app language, signing out and deleting the account.
class ClientAccountView extends StatefulWidget {
  const ClientAccountView({super.key, required this.repository});

  /// The client's account; the app-wide repository is the talent's.
  final AccountRepository repository;

  @override
  State<ClientAccountView> createState() => _ClientAccountViewState();
}

class _ClientAccountViewState extends State<ClientAccountView> {
  late final _session = context.read<AuthSessionCubit>();

  @override
  void initState() {
    super.initState();
    if (_session.state.status != AuthStatus.authenticated) _session.restore();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<AuthSessionCubit, AuthSessionState>(
        bloc: _session,
        listenWhen: (_, current) => current.failure != null,
        listener: (context, state) {
          final message = state.failure?.message ?? '';
          showAppToast(
            context,
            message.startsWith('auth_')
                ? message.tr(context: context)
                : message,
            type: ToastType.error,
          );
        },
        builder: (context, state) => SettingsScaffold(
          header: const _Header(),
          identity: _identity(context, state),
          actions: [
            DefaultButton.compact(
              height: 48,
              isOutlined: true,
              color: AppColors.neutral300,
              textColor: QaderDesign.ink,
              icon: const Icon(
                Icons.logout_rounded,
                size: 20,
                color: QaderDesign.ink,
              ),
              text: 'auth_sign_out'.tr(context: context),
              onPressed: state.status == AuthStatus.loading
                  ? null
                  : _session.logout,
            ),
            const SizedBox(height: 12),
            DeleteAccountButton(repository: widget.repository),
          ],
        ),
      );

  /// The session's details, or the ones saved at sign-in while it loads or
  /// when it fails to.
  static Widget _identity(BuildContext context, AuthSessionState state) {
    final preferences = context.maybeRead<AppPreferences>();
    final name = state.user?.fullName ?? preferences?.getUserName() ?? '';
    if (name.trim().isEmpty && state.status == AuthStatus.loading) {
      return const SettingsIdentitySkeleton();
    }
    return SettingsIdentityCard(
      name: name,
      email: state.user?.email ?? preferences?.getUserEmail() ?? '',
    );
  }
}

/// Back and the centered title. No bell: a client's notifications belong to
/// a workspace, and none is open here.
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (context.canPop())
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: BackButton(),
          ),
        Text(
          'auth_my_account'.tr(context: context),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}
