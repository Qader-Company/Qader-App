import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qader/app/app.dart';
import 'package:qader/app/di/dependencies.dart';
import 'package:qader/core/env/app_env.dart';
import 'package:qader/core/locale/language_manager.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/core/router/app_router.dart';
import 'package:qader/core/storage/app_preferences.dart';
import 'package:qader/features/access_control/domain/entities/team_roles.dart';
import 'package:qader/features/access_control/domain/repositories/access_control_repository.dart';
import 'package:qader/features/access_control/presentation/cubit/team_roles_cubit.dart';
import 'package:qader/features/access_control/presentation/preview/preview_access_control_repository.dart';
import 'package:qader/features/access_control/presentation/view/team_members_view.dart';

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

class _Repo extends Fake implements AccessControlRepository {
  Failure? failure;
  @override
  Future<Either<Failure, TeamRoles>> roles(
    String id, {
    String search = '',
    bool? active,
  }) async => failure == null ? Right(previewTeamRoles) : Left(failure!);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GlobalKey captureKey;

  Future<void> start(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    AppEnv.init(Environment.dev);
    await EasyLocalization.ensureInitialized();
    await initServiceLocator(
      preferencesOverride: AppPreferencesImpl(
        await SharedPreferences.getInstance(),
      ),
    );
    addTearDown(sl.reset);
    for (final family in ['Poppins', 'Rubik']) {
      final loader = FontLoader(family);
      for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
        loader.addFont(rootBundle.load('assets/fonts/$family-$weight.ttf'));
      }
      await loader.load();
    }
    final icons = FontLoader('MaterialIcons')
      ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
    await icons.load();
    captureKey = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: captureKey,
        child: EasyLocalization(
          supportedLocales: const [englishLocale, arabicLocale],
          path: assetPathLanguage,
          startLocale: englishLocale,
          saveLocale: false,
          assetLoader: const _Translations(),
          child: const MyApp(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> capture(WidgetTester tester, String name) async {
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      final boundary =
          captureKey.currentContext!.findRenderObject()!
              as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final file = File('build/design_review/$name.png');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  Future<void> go(WidgetTester tester, String location) async {
    AppRouter.router.go(location);
    await tester.pumpAndSettle();
  }

  test('a failed load can be retried', () async {
    final repo = _Repo()..failure = const NetworkFailure(message: 'offline');
    final cubit = TeamRolesCubit(repo, '1');
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.failure?.message, 'offline');
    repo.failure = null;
    await cubit.load();
    expect(cubit.state.roles?.roles, hasLength(3));
    expect(cubit.state.failure, isNull);
  });

  testWidgets('the roles follow the Figma frames', (tester) async {
    await start(tester);
    await go(tester, AppRouter.dashboardOf('1', preview: true));
    await tester.tap(find.byTooltip('Menu'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(Drawer),
        matching: find.text('Team Members'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(TeamMembersView), findsOneWidget);
    expect(find.text('Recruiter'), findsNWidgets(2));
    await capture(tester, 'team_members');

    // The preview sends nothing: it says so.
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
    expect(find.text('This service is not connected yet.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add new role'));
    await tester.pumpAndSettle();
    expect(find.text('Create New Role'), findsOneWidget);
    // An area's box grants all of its permissions.
    expect(find.text('Applications'), findsOneWidget);
    await tester.tap(find.text('Applications'));
    await tester.pump();
    final boxes = tester.widgetList<Checkbox>(find.byType(Checkbox)).toList();
    expect(boxes.take(3).map((box) => box.value), [true, true, true]);
    await capture(tester, 'team_members_create');
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sales').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Role'), findsOneWidget);
    await tester.tap(find.text('Delete Role'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Role?'), findsOneWidget);
    await capture(tester, 'team_members_delete');
    await tester.tap(find.text('No, Keep it'));
    await tester.pumpAndSettle();
    expect(find.text('Delete Role?'), findsNothing);
    await tester.tap(find.text('Delete Role'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes, Delete!'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Role'), findsNothing);
    expect(find.text('This service is not connected yet.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    await tester.element(find.byType(MyApp)).setLocale(arabicLocale);
    await tester.pumpAndSettle();
    await capture(tester, 'team_members_arabic');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('signed-in clients see their own roles', (tester) async {
    await start(tester);
    final preferences = sl<AppPreferences>();
    await preferences.setAccountRole('client');
    await preferences.saveToken('access');
    sl.unregister<AccessControlRepository>();
    sl.registerSingleton<AccessControlRepository>(_OwnRoles());
    await go(tester, AppRouter.teamMembersOf('3'));
    expect(find.byType(TeamMembersView), findsOneWidget);
    // The name and the user type, which is the key translated ("owner").
    expect(find.text('Owner'), findsNWidgets(2));
    expect(find.text('owner'), findsNothing);
    expect(find.text('Recruiter'), findsNothing);

    // The owner's role is protected.
    await tester.tap(find.text('Owner').first);
    await tester.pumpAndSettle();
    expect(find.text('Edit Role'), findsNothing);
    expect(find.text("The owner's role can't be changed."), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

/// A client's own roles, as the API repository gives them.
class _OwnRoles extends PreviewAccessControlRepository {
  @override
  Future<Either<Failure, TeamRoles>> roles(
    String workspaceId, {
    String search = '',
    bool? active,
  }) async => const Right(
    TeamRoles(
      groups: [],
      roles: [
        TeamRole(
          id: '3',
          name: 'Owner',
          nameEn: 'Owner',
          userType: 'owner',
          users: 1,
          protected: true,
        ),
      ],
    ),
  );
}
