import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qader/core/di/service_locator.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/core/router/app_router.dart';
import 'package:qader/core/storage/app_preferences.dart';
import 'package:qader/features/auth/domain/entities/account_role.dart';
import 'package:qader/features/auth/domain/entities/auth_user.dart';
import 'package:qader/features/auth/presentation/cubit/auth_session_cubit.dart';
import 'package:qader/features/settings/domain/repositories/account_repository.dart';
import 'package:qader/features/settings/presentation/view/settings_view.dart';
import 'package:qader/features/settings/presentation/widgets/settings_identity_card.dart';
import 'package:qader/features/talent_profile/domain/entities/talent_profile.dart';
import 'package:qader/features/talent_profile/domain/repositories/talent_profile_repository.dart';

class _Translations extends AssetLoader {
  const _Translations();
  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async =>
      jsonDecode(
            File(
              '$path/${locale.languageCode}-${locale.countryCode}.json',
            ).readAsStringSync(),
          )
          as Map<String, dynamic>;
}

class _Prefs extends Fake implements AppPreferences {
  _Prefs({this.loggedIn = true});
  final bool loggedIn;
  String language = 'en';
  @override
  bool get isLoggedIn => loggedIn;
  @override
  String getUserName() => 'Saved Name';
  @override
  String getUserEmail() => 'saved@qader.test';
  @override
  Future<void> setAppLanguage(String code) async => language = code;
}

class _Session extends Fake implements AuthSessionCubit {
  int logouts = 0;
  @override
  Future<void> logout() async => logouts++;
  @override
  AuthSessionState get state => const AuthSessionState(
    AuthStatus.authenticated,
    user: AuthUser(
      id: 1,
      role: AccountRole.talent,
      firstName: 'Sara',
      lastName: 'Ali',
      email: 'sara@qader.test',
      isActive: true,
      isEmailVerified: true,
    ),
  );
}

class _Repo extends Fake implements TalentProfileRepository {
  _Repo(this.result);
  final Either<Failure, TalentProfile> result;
  final gate = Completer<void>();
  int loads = 0;
  @override
  Future<Either<Failure, TalentProfile>> load() async {
    loads++;
    await gate.future;
    return result;
  }
}

class _Account implements AccountRepository {
  _Account(this.result, {this.blocker});
  final Either<Failure, String> result;
  final String? blocker;
  int calls = 0;
  @override
  Future<Either<Failure, String?>> deletionBlocker() async => Right(blocker);
  @override
  Future<Either<Failure, String>> deleteAccount() async {
    calls++;
    return result;
  }
}

/// `GET /talent/profile` data with only the fields the header uses.
final _profile = TalentProfile.fromJson({
  'sections': [
    {
      'key': 'personal-information',
      'data': {'full_name': 'Sara Mohamed Ali', 'email': 'sara.m@qader.test'},
    },
    {
      'key': 'skills-and-experiences',
      'data': {
        'job_title': {'id': 3, 'name': 'Flutter Developer'},
      },
    },
  ],
});

Future<void> _pump(
  WidgetTester tester, {
  required _Prefs prefs,
  _Repo? repo,
  _Account? account,
  _Session? session,
  Locale locale = const Locale('en', 'US'),
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  await sl.reset();
  sl.registerSingleton<AppPreferences>(prefs);
  addTearDown(sl.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const SettingsView()),
      GoRoute(
        path: AppRouter.chooseRole,
        builder: (_, _) => const Scaffold(body: Text('page choose role')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en', 'US'), Locale('ar', 'SA')],
      startLocale: locale,
      saveLocale: false,
      path: 'assets/translations',
      assetLoader: const _Translations(),
      child: Builder(
        builder: (context) => MultiRepositoryProvider(
          providers: [
            RepositoryProvider<AppPreferences>.value(value: prefs),
            RepositoryProvider<AuthSessionCubit>.value(
              value: session ?? _Session(),
            ),
            RepositoryProvider<AccountRepository>.value(
              value: account ?? _Account(const Right('')),
            ),
            if (repo != null)
              RepositoryProvider<TalentProfileRepository>.value(value: repo),
          ],
          child: ScreenUtilInit(
            designSize: const Size(390, 844),
            builder: (_, _) => MaterialApp.router(
              routerConfig: router,
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

void main() {
  testWidgets('shows a skeleton, then the profile name, title and email', (
    tester,
  ) async {
    final repo = _Repo(Right(_profile));
    await _pump(tester, prefs: _Prefs(), repo: repo);
    expect(find.byType(SettingsIdentitySkeleton), findsOneWidget);

    repo.gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
    expect(find.text('Sara Mohamed Ali'), findsOneWidget);
    expect(find.text('Flutter Developer'), findsOneWidget);
    expect(find.text('sara.m@qader.test'), findsOneWidget);
    expect(find.text('SM'), findsOneWidget);
    expect(find.text('Delete account'), findsOneWidget);
  });

  testWidgets('a failed profile load still shows the session details', (
    tester,
  ) async {
    final repo = _Repo(const Left(ServerFailure(message: 'x')));
    await _pump(tester, prefs: _Prefs(), repo: repo);
    repo.gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Sara Ali'), findsOneWidget);
    expect(find.text('sara@qader.test'), findsOneWidget);
  });

  testWidgets('signed out: guest, language only, nothing loaded', (
    tester,
  ) async {
    final repo = _Repo(Right(_profile));
    await _pump(tester, prefs: _Prefs(loggedIn: false), repo: repo);
    await tester.pumpAndSettle();
    expect(repo.loads, 0);
    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Delete account'), findsNothing);
    expect(find.text('English'), findsOneWidget);
  });

  testWidgets('choosing Arabic switches the app to RTL and saves it', (
    tester,
  ) async {
    final prefs = _Prefs(loggedIn: false);
    await _pump(tester, prefs: prefs);
    await tester.pumpAndSettle();
    // The current language does nothing.
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    expect(prefs.language, 'en');

    await tester.tap(find.text('العربية'));
    await tester.pumpAndSettle();
    expect(prefs.language, 'ar');
    expect(find.text('الإعدادات'), findsWidgets);
    expect(
      Directionality.of(tester.element(find.byType(SettingsIdentityCard))),
      TextDirection.rtl,
    );
  });

  testWidgets('delete asks first; cancel keeps the screen', (tester) async {
    final repo = _Repo(Right(_profile))..gate.complete();
    await _pump(tester, prefs: _Prefs(), repo: repo);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    expect(find.text('Delete your account?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Delete your account?'), findsNothing);
    expect(find.text('Coming soon'), findsNothing);
  });

  testWidgets('a confirmed delete calls the API, signs out and leaves', (
    tester,
  ) async {
    final account = _Account(const Right('Scheduled for deletion.'));
    final session = _Session();
    final repo = _Repo(Right(_profile))..gate.complete();
    await _pump(
      tester,
      prefs: _Prefs(),
      repo: repo,
      account: account,
      session: session,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, delete'));
    await tester.pump();
    await tester.pump();
    expect(account.calls, 1);
    expect(find.text('Scheduled for deletion.'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(session.logouts, 1);
    expect(find.text('page choose role'), findsOneWidget);
  });

  testWidgets('a blocked delete says why and never asks to confirm', (
    tester,
  ) async {
    const reason =
        'Delete or leave all workspaces before deleting your account.';
    final account = _Account(const Right('Never.'), blocker: reason);
    await _pump(
      tester,
      prefs: _Prefs(),
      repo: _Repo(Right(_profile))..gate.complete(),
      account: account,
      session: _Session(),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    expect(find.text(reason), findsOneWidget);
    expect(find.text('Delete your account?'), findsNothing);
    expect(account.calls, 0);
  });

  testWidgets('a refused delete shows the backend message and stays', (
    tester,
  ) async {
    const message =
        'Your account cannot be deleted while it belongs to a workspace.';
    final session = _Session();
    final repo = _Repo(Right(_profile))..gate.complete();
    await _pump(
      tester,
      prefs: _Prefs(),
      repo: repo,
      account: _Account(
        const Left(ServerFailure(message: message, statusCode: 409)),
      ),
      session: session,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, delete'));
    await tester.pumpAndSettle();
    expect(find.text(message), findsOneWidget);
    expect(session.logouts, 0);
    expect(find.byType(SettingsView), findsOneWidget);
  });
}
