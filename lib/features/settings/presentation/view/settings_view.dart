import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/maybe_read.dart';
import '../../../../core/storage/app_preferences.dart';
import '../../../../core/widgets/app_drawer.dart';
import '../../../../core/widgets/app_page_header.dart';
import '../../../../core/widgets/locale_change_listener.dart';
import '../../../auth/presentation/cubit/auth_session_cubit.dart';
import '../../../talent_profile/domain/repositories/talent_profile_repository.dart';
import '../../../talent_profile/presentation/cubit/talent_profile_cubit.dart';
import '../widgets/delete_account_button.dart';
import '../widgets/settings_identity_card.dart';
import '../widgets/settings_language_section.dart';

/// The talent's settings: who is signed in, the app language and deleting
/// the account. Signed out (the drawer's preview) only the language shows
/// with the guest name; nothing is loaded.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    final loggedIn = context.maybeRead<AppPreferences>()?.isLoggedIn ?? false;
    final repository = context.maybeRead<TalentProfileRepository>();
    if (!loggedIn || repository == null) {
      return _SettingsScaffold(
        identity: _identity(context, loggedIn: false),
        loggedIn: false,
      );
    }
    return BlocProvider(
      create: (_) => TalentProfileCubit(repository)..load(),
      child: BlocBuilder<TalentProfileCubit, TalentProfileState>(
        buildWhen: (previous, current) =>
            previous.profile != current.profile ||
            previous.loading != current.loading,
        builder: (context, state) => LocaleChangeListener(
          // The job title follows the app language.
          onChanged: context.read<TalentProfileCubit>().load,
          child: _SettingsScaffold(
            loggedIn: true,
            identity: state.profile == null && state.loading
                ? const SettingsIdentitySkeleton()
                : _identity(context, loggedIn: true, state: state),
          ),
        ),
      ),
    );
  }

  /// The profile's details first, then the session's, then the ones saved
  /// at sign-in; a failed profile load still shows who is signed in.
  static Widget _identity(
    BuildContext context, {
    required bool loggedIn,
    TalentProfileState? state,
  }) {
    final profile = state?.profile;
    final user = context.maybeRead<AuthSessionCubit>()?.state.user;
    final preferences = context.maybeRead<AppPreferences>();
    String pick(List<String?> values) => values
        .map((value) => value?.trim() ?? '')
        .firstWhere((value) => value.isNotEmpty, orElse: () => '');
    final name = loggedIn
        ? pick([profile?.name, user?.fullName, preferences?.getUserName()])
        : '';
    return SettingsIdentityCard(
      name: name.isEmpty ? 'drawer_guest'.tr(context: context) : name,
      email: loggedIn
          ? pick([profile?.email, user?.email, preferences?.getUserEmail()])
          : '',
      title: profile?.title.trim() ?? '',
      avatarUrl: profile?.avatarUrl,
    );
  }
}

class _SettingsScaffold extends StatelessWidget {
  const _SettingsScaffold({required this.identity, required this.loggedIn});
  final Widget identity;
  final bool loggedIn;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.white,
    drawer: AppDrawer.build(current: AppDrawerItem.settings),
    body: SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              AppPageHeader(title: 'settings_title'.tr(context: context)),
              const SizedBox(height: 16),
              identity,
              const SizedBox(height: 24),
              const SettingsLanguageSection(),
              if (loggedIn) ...[
                const SizedBox(height: 32),
                const DeleteAccountButton(),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
