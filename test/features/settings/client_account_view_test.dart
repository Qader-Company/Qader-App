import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/core/resources/theme_manager.dart';
import 'package:qader/core/storage/app_preferences.dart';
import 'package:qader/features/auth/domain/entities/account_role.dart';
import 'package:qader/features/auth/domain/entities/auth_user.dart';
import 'package:qader/features/auth/presentation/cubit/auth_session_cubit.dart';
import 'package:qader/features/settings/domain/repositories/account_repository.dart';
import 'package:qader/features/settings/presentation/view/client_account_view.dart';
import 'package:qader/features/settings/presentation/widgets/settings_identity_card.dart';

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
  _Prefs(this.name);
  final String name;
  @override
  String getUserName() => name;
  @override
  String getUserEmail() => name.isEmpty ? '' : 'saved@qader.test';
}

class _Session extends Cubit<AuthSessionState> implements AuthSessionCubit {
  _Session(super.initialState);
  int logouts = 0, restores = 0;
  @override
  Future<void> logout() async => logouts++;
  @override
  Future<void> restore() async => restores++;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Account implements AccountRepository {
  static const reason = 'Delete or leave all workspaces first.';
  int deletes = 0;
  @override
  Future<Either<Failure, String?>> deletionBlocker() async =>
      const Right(reason);
  @override
  Future<Either<Failure, String>> deleteAccount() async {
    deletes++;
    return const Right('');
  }
}

const _signedIn = AuthSessionState(
  AuthStatus.authenticated,
  user: AuthUser(
    id: 1,
    role: AccountRole.client,
    firstName: 'Demo',
    lastName: 'Client',
    email: 'demo@example.test',
    isActive: true,
    isEmailVerified: true,
  ),
);

final _captureKey = GlobalKey();

Future<void> _pump(
  WidgetTester tester,
  _Session session, {
  _Account? account,
  String savedName = 'Saved Name',
  Locale locale = const Locale('en', 'US'),
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(session.close);
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();
  for (final family in ['Poppins', 'Rubik']) {
    final loader = FontLoader(family);
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(rootBundle.load('assets/fonts/$family-$weight.ttf'));
    }
    await loader.load();
  }
  await (FontLoader(
    'MaterialIcons',
  )..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'))).load();
  final router = GoRouter(
    initialLocation: '/drawer/account',
    routes: [
      GoRoute(
        path: '/drawer',
        builder: (_, _) => const Scaffold(body: Text('workspace page')),
        routes: [
          GoRoute(
            path: 'account',
            builder: (_, _) =>
                ClientAccountView(repository: account ?? _Account()),
          ),
        ],
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _captureKey,
      child: EasyLocalization(
        supportedLocales: const [Locale('en', 'US'), Locale('ar', 'SA')],
        startLocale: locale,
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const _Translations(),
        child: Builder(
          builder: (context) => MultiRepositoryProvider(
            providers: [
              RepositoryProvider<AppPreferences>.value(
                value: _Prefs(savedName),
              ),
              RepositoryProvider<AuthSessionCubit>.value(value: session),
            ],
            child: ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (_, _) => MaterialApp.router(
                debugShowCheckedModeBanner: false,
                theme: ThemeManager.getTheme(context.locale),
                routerConfig: router,
                locale: context.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: context.localizationDelegates,
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

Future<void> _capture(WidgetTester tester, String name) =>
    tester.runAsync(() async {
      final boundary =
          _captureKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('build/design_review/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });

void main() {
  testWidgets('shows the client, signs out and goes back', (tester) async {
    final session = _Session(_signedIn);
    await _pump(tester, session);
    await tester.pumpAndSettle();
    expect(session.restores, 0);
    expect(find.text('Demo Client'), findsOneWidget);
    expect(find.text('demo@example.test'), findsOneWidget);
    expect(find.text('DC'), findsOneWidget);
    await _capture(tester, 'client_account');
    await tester.tap(find.text('Sign out'));
    expect(session.logouts, 1);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('workspace page'), findsOneWidget);
  });

  testWidgets('a blocked delete says why and deletes nothing', (tester) async {
    final account = _Account();
    await _pump(tester, _Session(_signedIn), account: account);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete account'));
    await tester.pumpAndSettle();
    expect(find.text(_Account.reason), findsOneWidget);
    expect(find.text('Delete your account?'), findsNothing);
    expect(account.deletes, 0);
  });

  testWidgets('restores the session, with the saved details meanwhile', (
    tester,
  ) async {
    final session = _Session(const AuthSessionState(AuthStatus.loading));
    await _pump(tester, session);
    expect(session.restores, 1);
    expect(find.text('Saved Name'), findsOneWidget);
    // No signing out in the middle of it.
    await tester.tap(find.text('Sign out'));
    expect(session.logouts, 0);
    session.emit(
      const AuthSessionState(
        AuthStatus.failure,
        failure: ServerFailure(message: 'Server is down'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Server is down'), findsOneWidget);
    expect(find.text('Saved Name'), findsOneWidget);
  });

  testWidgets('nothing saved: a skeleton until the session loads', (
    tester,
  ) async {
    await _pump(
      tester,
      _Session(const AuthSessionState(AuthStatus.loading)),
      savedName: '',
    );
    expect(find.byType(SettingsIdentitySkeleton), findsOneWidget);
  });

  testWidgets('Arabic is right to left', (tester) async {
    await _pump(tester, _Session(_signedIn), locale: const Locale('ar', 'SA'));
    await tester.pumpAndSettle();
    expect(find.text('حسابي'), findsOneWidget);
    expect(
      tester.getCenter(find.byType(BackButton)).dx,
      greaterThan(tester.getCenter(find.text('حسابي')).dx),
    );
    await _capture(tester, 'client_account_arabic');
  });
}
