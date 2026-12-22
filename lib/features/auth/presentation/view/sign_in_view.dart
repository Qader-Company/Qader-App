import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/router/app_router.dart';
import '../../domain/entities/account_role.dart';
import 'widgets/auth_layout.dart';
import 'widgets/auth_heading.dart';
import 'widgets/auth_footer.dart';
import 'widgets/sign_in_form.dart';

class SignInView extends StatelessWidget {
  const SignInView({super.key, this.role = AccountRole.talent});
  final AccountRole role;
  @override
  Widget build(BuildContext context) => AuthLayout(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Not as in Figma, where both roles share one heading: a talent on
        // the company sign-in could not tell why their account was refused.
        if (role == AccountRole.client)
          const AuthHeading(
            title: 'sign_in_company',
            subtitle: 'sign_in_company_hint',
          )
        else
          const AuthHeading(title: 'sign_in', subtitle: 'sign_in_hint'),
        const SizedBox(height: 16),
        SignInForm(role: role),
        const SizedBox(height: 16),
        AuthFooter(
          role: role,
          onAction: () => context.push('${AppRouter.signUp}?role=${role.name}'),
          // Companies register through the client sign-up.
          onCompanySignUp: role == AccountRole.client
              ? () => context.push('${AppRouter.signUp}?role=client')
              : null,
        ),
      ],
    ),
  );
}
