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
import 'package:qader/core/router/app_router.dart';
import 'package:qader/core/storage/app_preferences.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/settings/presentation/view/client_account_view.dart';
import 'package:qader/features/workspaces/domain/entities/workspace.dart';
import 'package:qader/features/workspaces/domain/entities/workspace_dashboard.dart';
import 'package:qader/features/workspaces/domain/entities/workspace_lookup.dart';
import 'package:qader/features/talent_marketplace/presentation/view/marketplace_view.dart';
import 'package:qader/features/workspaces/domain/repositories/workspaces_repository.dart';
import 'package:qader/features/workspaces/presentation/preview/preview_workspaces_repository.dart';
import 'package:qader/features/workspaces/presentation/view/workspace_dashboard_view.dart';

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

/// A signed-in client's data: never the samples.
class _Live extends PreviewWorkspacesRepository {
  final names = ['UI Test Workspace'];
  final dashboards = <String>[];

  @override
  Future<Either<Failure, List<Workspace>>> workspaces() async => Right([
    for (final (i, name) in names.indexed)
      Workspace(id: '${i + 3}', name: name),
  ]);

  @override
  Future<Either<Failure, WorkspaceDashboard>> dashboard(
    String workspaceId,
  ) async {
    dashboards.add(workspaceId);
    if (workspaceId != 'busy') {
      return const Right(WorkspaceDashboard(teamMembers: 1));
    }
    return Right(
      WorkspaceDashboard.fromJson(const {
        'team_members': 1,
        'active_hiring_requests': 4,
        'active_contracts': 1,
        'recent_hiring_requests': [
          {
            'id': 53,
            'reference': 'HR-QA-INTERVIEW',
            'status_label': 'Active',
            'items_count': 1,
            'positions': [
              {
                'item_id': 30,
                'job_title': {'id': 2, 'name': 'Frontend Developer'},
                'professional_field': {'id': 1, 'name': 'Software Development'},
                'work_mode': 'hybrid',
              },
            ],
            'created_at': '2026-12-17T14:58:41.000000Z',
          },
        ],
        'team': [
          {
            'id': 29,
            'talent': {'full_name': 'Demo Talent'},
            'job_title': {'name': 'Software Engineer'},
            'hiring_request': {'id': 52},
          },
        ],
      }),
    );
  }
}

/// Industry, professional field, country and city dropdowns, in that order.
final _lookup = find.byType(DropdownButton<WorkspaceLookup>);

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
          ignorePluralRules: false,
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

  testWidgets('signed-in clients get their own workspaces, never samples', (
    tester,
  ) async {
    await start(tester);
    final repository = _Live();
    await sl.unregister<WorkspacesRepository>();
    sl.registerSingleton<WorkspacesRepository>(repository);
    // Signed out, the screens open only as a preview.
    await go(tester, AppRouter.workspaces);
    expect(
      AppRouter.router.routerDelegate.currentConfiguration.uri.toString(),
      '${AppRouter.signIn}?role=client',
    );

    final preferences = sl<AppPreferences>();
    await preferences.setAccountRole('client');
    await preferences.saveToken('access');
    await go(tester, '${AppRouter.workspaces}?preview=true');
    expect(find.text('UI Test Workspace'), findsOneWidget);
    expect(find.text('Lomee Florist'), findsNothing);

    // A created workspace appears: the list is loaded again.
    await tester.ensureVisible(find.text('New workspace'));
    await tester.tap(find.text('New workspace'));
    await tester.pumpAndSettle();
    repository.names.add('Second Workspace');
    AppRouter.router.pop(true);
    await tester.pumpAndSettle();
    expect(find.text('Second Workspace'), findsOneWidget);

    await go(tester, '${AppRouter.workspaceDashboard}?id=3');
    expect(repository.dashboards, ['3']);
    // Another workspace on the same path is another dashboard.
    await go(tester, '${AppRouter.workspaceDashboard}?id=4');
    expect(repository.dashboards, ['3', '4']);
    expect(find.text('Build Your Team'), findsOneWidget);
    expect(find.text('Recent Hiring Requests'), findsNothing);
    // Real activity: only the requests have a full list to view.
    await go(tester, '${AppRouter.workspaceDashboard}?id=busy');
    expect(find.text('Frontend Developer'), findsOneWidget);
    expect(find.text('Software Development • Hybrid'), findsOneWidget);
    expect(find.text('Demo Talent'), findsOneWidget);
    expect(find.text('View all'), findsOneWidget);
    await capture(tester, 'workspace_dashboard_live');
    // Without an id there is nothing to open.
    await go(tester, AppRouter.workspaceDashboard);
    expect(
      AppRouter.router.routerDelegate.currentConfiguration.uri.path,
      AppRouter.workspaces,
    );
    // The client has their own account page.
    await go(tester, AppRouter.account);
    expect(find.byType(ClientAccountView), findsOneWidget);
    // Talent screens stay closed to clients.
    await go(tester, AppRouter.offers);
    expect(
      AppRouter.router.routerDelegate.currentConfiguration.uri.path,
      AppRouter.workspaces,
    );
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a client without workspaces is invited to create one', (
    tester,
  ) async {
    await start(tester);
    await go(tester, '${AppRouter.workspaces}?preview=true&empty=true');
    expect(
      find.text("Welcome, Let's create your first workspace"),
      findsOneWidget,
    );
    expect(find.text('Bring your team together'), findsOneWidget);
    await capture(tester, 'workspace_first');

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Create workspace'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Create workspace'));
    await tester.pumpAndSettle();
    expect(find.text('Create Your Workspace'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('picking a workspace opens its dashboard', (tester) async {
    await start(tester);
    await go(tester, '${AppRouter.workspaces}?preview=true');
    expect(find.text('Lomee Florist'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Orascom'), 200);
    await tester.tap(find.text('Orascom'));
    await tester.pumpAndSettle();
    await capture(tester, 'workspace_choose');
    await tester.scrollUntilVisible(find.text('Go to client portal'), 200);
    await tester.tap(find.text('Go to client portal'));
    await tester.pumpAndSettle();
    final dashboard = tester.widget<WorkspaceDashboardView>(
      find.byType(WorkspaceDashboardView),
    );
    expect(dashboard.workspaceId, 'orascom');
    expect(find.text('Welcome to Your Workspace'), findsOneWidget);
    expect(find.text('Recent Hiring Requests'), findsOneWidget);
    await capture(tester, 'workspace_dashboard');

    await tester.element(find.byType(MyApp)).setLocale(arabicLocale);
    await tester.pumpAndSettle();
    await capture(tester, 'workspace_dashboard_arabic');
    await go(tester, '${AppRouter.workspaces}?preview=true');
    await capture(tester, 'workspace_choose_arabic');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('an empty workspace offers ways to build the team', (
    tester,
  ) async {
    await start(tester);
    await go(
      tester,
      '${AppRouter.workspaceDashboard}?id=new&preview=true&empty=true',
    );
    expect(find.text('Build Your Team'), findsOneWidget);
    await capture(tester, 'workspace_dashboard_empty');
    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Start Browse'),
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Start Browse'));
    await tester.pumpAndSettle();
    expect(find.byType(MarketplaceView), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the create form checks its fields, then returns to the list', (
    tester,
  ) async {
    await start(tester);
    await go(tester, '${AppRouter.createWorkspace}?preview=true');
    await capture(tester, 'workspace_create');
    // Figma: 48 px fields, 144 px upload area.
    expect(
      tester.getSize(find.byType(InputDecorator).first).height,
      closeTo(48, 1),
    );
    expect(tester.getSize(_lookup.first).height, lessThanOrEqualTo(48));

    final create = find.widgetWithText(ElevatedButton, 'Create workspace');
    await tester.ensureVisible(create);
    await tester.pumpAndSettle();
    await tester.tap(create);
    await tester.pumpAndSettle();
    // Every required field reports, also those scrolled off the screen:
    // name, industry, professional field, description, country and size.
    expect(find.text('This field is required'), findsNWidgets(6));
    expect(find.byType(WorkspaceDashboardView), findsNothing);

    // A company also gives its tax card and CR number.
    await tester.ensureVisible(find.text('Yes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tax Card', findRichText: true), findsOneWidget);
    expect(
      find.textContaining('CR Number', findRichText: true),
      findsOneWidget,
    );
    await capture(tester, 'workspace_create_company');
    await tester.tap(find.text('No'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Tax Card', findRichText: true), findsNothing);

    await tester.ensureVisible(
      find.textContaining('Workspace Name', findRichText: true),
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Lomee Florist'),
      'Qader Technology',
    );
    await tester.ensureVisible(_lookup.first);
    await tester.pumpAndSettle();
    await tester.tap(_lookup.first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retail').hitTestable().last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(_lookup.at(1));
    await tester.tap(_lookup.at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Design').hitTestable().last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter a description...'),
      'Digital products',
    );
    await tester.ensureVisible(find.text('Select Country'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_lookup.at(2));
    await tester.pumpAndSettle();
    await tester.tap(_lookup.at(2));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Egypt').hitTestable().last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('11-50'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('11-50'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(create);
    await tester.pumpAndSettle();
    await tester.tap(create);
    await tester.pumpAndSettle();
    expect(find.text('Your Workspaces'), findsOneWidget);
    // A preview does not claim that a workspace was created.
    expect(find.text('Your workspace is ready.'), findsNothing);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
