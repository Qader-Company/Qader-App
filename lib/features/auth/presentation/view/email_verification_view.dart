import 'package:easy_localization/easy_localization.dart';
import '../../../../core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/default_button.dart';
import '../../domain/entities/email_verification_challenge.dart';
import '../../domain/repositories/auth_repository.dart';
import '../cubit/email_verification_cubit.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_skeletons.dart';
import 'widgets/auth_heading.dart';
import 'widgets/otp_code_field.dart';
import 'widgets/otp_resend_link.dart';
import '../../domain/entities/account_role.dart';

class EmailVerificationView extends StatefulWidget {
  const EmailVerificationView({super.key, required this.challenge});
  final EmailVerificationChallenge challenge;
  @override
  State<EmailVerificationView> createState() => _EmailVerificationViewState();
}

class _EmailVerificationViewState extends State<EmailVerificationView> {
  final _code = TextEditingController();
  late final _cubit = EmailVerificationCubit(
    context.read<AuthRepository>(),
    widget.challenge,
  );
  @override
  void dispose() {
    _code.dispose();
    _cubit.close();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    _cubit.submit(_code.text);
  }

  /// Clients follow their own Figma frame: the email sits in the subtitle,
  /// and resending is a link.
  bool get _client => widget.challenge.role == AccountRole.client;

  @override
  Widget build(BuildContext context) => AuthLayout(
    child: BlocConsumer<EmailVerificationCubit, EmailVerificationState>(
      bloc: _cubit,
      // Verified: go straight to sign in, no intermediate page.
      listenWhen: (previous, current) =>
          previous.status != current.status &&
          current.status == EmailVerificationStatus.success,
      listener: (context, state) {
        showAppToast(
          context,
          'auth_email_verified'.tr(context: context),
          type: ToastType.success,
        );
        context.go('${AppRouter.signIn}?role=${widget.challenge.role.name}');
      },
      builder: (context, state) {
        if (state.status == EmailVerificationStatus.success) {
          return const OtpFormSkeleton();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_client)
              AuthHeading(
                title: 'auth_verify_email_title',
                subtitle: 'auth_verify_email_sent',
                subtitleArgs: {'email': widget.challenge.email},
              )
            else ...[
              const AuthHeading(
                title: 'otp_title',
                subtitle: 'auth_verify_email_hint',
              ),
              Text(widget.challenge.email, textAlign: TextAlign.center),
            ],
            const SizedBox(height: 16),
            OtpCodeField(
              controller: _code,
              codeLength: 6,
              onSubmitted: (_) => _submit(),
            ),
            if (state.failure case final failure?) ...[
              const SizedBox(height: 12),
              Text(
                failure.message.startsWith('auth_')
                    ? failure.message.tr(context: context)
                    : failure.message,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            DefaultButton.compact(
              text: (_client ? 'auth_verify_code' : 'otp_done').tr(
                context: context,
              ),
              isLoading: state.status == EmailVerificationStatus.loading,
              onPressed: state.status == EmailVerificationStatus.resending
                  ? null
                  : _submit,
            ),
            const SizedBox(height: 12),
            if (_client)
              OtpResendLink(
                onPressed:
                    state.status == EmailVerificationStatus.loading ||
                        state.status == EmailVerificationStatus.resending
                    ? null
                    : _cubit.resend,
              )
            else
              DefaultButton.compact(
                text: 'otp_resend'.tr(context: context),
                isOutlined: true,
                isLoading: state.status == EmailVerificationStatus.resending,
                onPressed: state.status == EmailVerificationStatus.loading
                    ? null
                    : _cubit.resend,
              ),
            if (state.status == EmailVerificationStatus.resent) ...[
              const SizedBox(height: 12),
              Text(
                'auth_otp_resent'.tr(context: context),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        );
      },
    ),
  );
}
