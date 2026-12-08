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
import 'package:qader/features/hiring/presentation/view/build_team_view.dart';
import 'package:qader/features/talent_marketplace/presentation/view/expert_report_view.dart';
import 'package:qader/core/storage/app_preferences.dart';
import 'package:qader/features/talent_marketplace/domain/entities/marketplace_query.dart';
import 'package:qader/features/talent_marketplace/domain/entities/marketplace_talent.dart';
import 'package:qader/features/talent_marketplace/domain/repositories/marketplace_repository.dart';
import 'package:qader/features/talent_marketplace/presentation/preview/preview_marketplace_repository.dart';
import 'package:qader/features/talent_marketplace/presentation/view/marketplace_view.dart';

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

/// A signed-in client's marketplace: one talent, and a squad.
class _Live extends PreviewMarketplaceRepository {
  final queries = <MarketplaceQuery>[];
  final workspaces = <String>{};
  bool selected = false;

  MarketplaceTalent get _one => MarketplaceTalent(
    id: '10',
    code: 'QDR-LIVE',
    jobTitle: 'QA Engineer',
    seniority: 'Mid-Level',
    actions: {'view_profile', selected ? 'remove_from_squad' : 'add_to_squad'},
  );

  @override
  Future<Either<Failure, MarketplacePage>> talents(
    String workspaceId,
    MarketplaceQuery query, {
    int page = 1,
  }) async {
    queries.add(query);
    workspaces.add(workspaceId);
    return Right(MarketplacePage(talents: [_one], total: 1));
  }

  @override
  Future<Either<Failure, MarketplaceProfile>> profile(
    String workspaceId,
    String talentId,
  ) async => Right(MarketplaceProfile(talent: _one));

  @override
  Future<Either<Failure, void>> addToSquad(String w, String t) async {
    selected = true;
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> removeFromSquad(String w, String t) async {
    selected = false;
    return const Right(null);
  }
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

  String location() =>
      AppRouter.router.routerDelegate.currentConfiguration.uri.toString();

  testWidgets('the preview follows the Figma frames', (tester) async {
    await start(tester);
    await go(tester, AppRouter.marketplaceOf('1', preview: true));
    expect(find.text('3 Talents found'), findsOneWidget);
    await capture(tester, 'marketplace_list');
    expect(tester.getSize(find.byType(TextField)).height, closeTo(40, 1));
    // A preview changes no squad.
    await tester.tap(find.text('Add to squad').first);
    await tester.pumpAndSettle();
    expect(find.text('This service is not connected yet.'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();
    await capture(tester, 'marketplace_filters');
    // A salary needs a currency, as the server insists.
    final minimum = find.byType(TextFormField).at(1);
    await tester.ensureVisible(minimum);
    await tester.enterText(minimum, '5000');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(
      find.text('Select a currency when filtering or sorting by salary.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Cancel'));
    await tester.pumpAndSettle();

    await go(
      tester,
      AppRouter.marketplaceOf('1', talentId: '2847', preview: true),
    );
    expect(find.text('Professional Summary'), findsOneWidget);
    await capture(tester, 'marketplace_profile');
    await tester.scrollUntilVisible(find.text('Work Experience'), 300);
    expect(find.textContaining('1 yr 9 mos'), findsOneWidget);
    await capture(tester, 'marketplace_profile_experience');

    await go(
      tester,
      AppRouter.marketplaceOf(
        '1',
        talentId: '2847',
        expertOpinion: true,
        preview: true,
      ),
    );
    expect(find.text('Expert Evaluation Scores'), findsOneWidget);
    // No API answer carries a price yet.
    expect(find.textContaining('EGP'), findsNothing);
    await capture(tester, 'marketplace_expert');

    await go(
      tester,
      '${AppRouter.marketplaceOf('1', preview: true)}&empty=true',
    );
    expect(find.text('No talents found'), findsOneWidget);
    await capture(tester, 'marketplace_empty');

    await tester.element(find.byType(MyApp)).setLocale(arabicLocale);
    await go(tester, AppRouter.marketplaceOf('1', preview: true));
    await capture(tester, 'marketplace_list_arabic');
    await go(
      tester,
      AppRouter.marketplaceOf('1', talentId: '2847', preview: true),
    );
    await capture(tester, 'marketplace_profile_arabic');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the preview shows the screens that wait for the API', (
    tester,
  ) async {
    await start(tester);
    // "New Hiring Request" turns the squad into a request.
    await go(tester, AppRouter.marketplaceOf('1', preview: true));
    await tester.tap(find.text('New Hiring Request'));
    await tester.pumpAndSettle();
    expect(find.byType(BuildTeamView), findsOneWidget);

    // A project opens in full.
    await go(
      tester,
      AppRouter.marketplaceOf('1', talentId: '2847', preview: true),
    );
    await tester.scrollUntilVisible(find.text('FinanceHub Dashboard'), 300);
    await tester.tap(find.text('FinanceHub Dashboard'));
    await tester.pumpAndSettle();
    expect(find.text('Project Description'), findsOneWidget);
    await capture(tester, 'marketplace_project');
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Project Description'), findsNothing);

    // A replacement starts from the last offer's terms.
    await go(
      tester,
      AppRouter.marketplaceOf(
        '1',
        talentId: '2847',
        replacement: true,
        preview: true,
      ),
    );
    expect(find.text('Add to squad'), findsNothing);
    await tester.scrollUntilVisible(find.text('Use as Replacement'), 300);
    await tester.tap(find.text('Use as Replacement'));
    await tester.pumpAndSettle();
    expect(find.text('Replacement Offer'), findsOneWidget);
    expect(find.text('6,500'), findsOneWidget);
    expect(find.text('Hybrid Days'), findsNothing);
    await capture(tester, 'marketplace_replacement');
    await tester.tap(
      find.descendant(of: find.byType(Dialog), matching: find.text('Hybrid')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hybrid Days'), findsOneWidget);
    await tester.tap(find.text('Create New Offer'));
    await tester.pumpAndSettle();
    expect(find.text('6,500'), findsNothing);
    expect(
      find.text(
        'These are the terms from your last offer to the previous talent.',
      ),
      findsNothing,
    );
    await tester.tap(find.text('Send Replacement Offer'));
    await tester.pumpAndSettle();
    expect(find.text('This service is not connected yet.'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Replacement Offer'), findsNothing);

    // Buying the Expert Opinion shows the report.
    await go(
      tester,
      AppRouter.marketplaceOf(
        '1',
        talentId: '2847',
        expertOpinion: true,
        preview: true,
      ),
    );
    await tester.scrollUntilVisible(find.text('Buy Expert Review'), 300);
    await tester.tap(find.text('Buy Expert Review'));
    await tester.pumpAndSettle();
    expect(find.byType(ExpertReportView), findsOneWidget);
    expect(find.text('Evaluation Criteria'), findsOneWidget);
    expect(find.bySemanticsLabel('Score 4 of 5'), findsWidgets);
    await capture(tester, 'marketplace_expert_report');
    await tester.scrollUntilVisible(find.text('Final Feedback *'), 300);
    await capture(tester, 'marketplace_expert_report_feedback');

    await tester.element(find.byType(MyApp)).setLocale(arabicLocale);
    await tester.pumpAndSettle();
    await capture(tester, 'marketplace_expert_report_arabic');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('signed-in clients search, filter and build their squad', (
    tester,
  ) async {
    await start(tester);
    final repository = _Live();
    await sl.unregister<MarketplaceRepository>();
    sl.registerSingleton<MarketplaceRepository>(repository);
    await go(tester, AppRouter.marketplaceOf('3'));
    expect(location(), '${AppRouter.signIn}?role=client');

    final preferences = sl<AppPreferences>();
    await preferences.setAccountRole('client');
    await preferences.saveToken('access');
    await go(tester, AppRouter.marketplaceOf('3'));
    expect(repository.workspaces, {'3'});
    expect(find.text('QDR-LIVE'), findsOneWidget);
    expect(find.text('QDR-2847'), findsNothing);

    // Another workspace is another list.
    await go(tester, AppRouter.marketplaceOf('4'));
    expect(repository.workspaces, {'3', '4'});
    await go(tester, AppRouter.marketplaceOf('3'));

    // Typing searches once, after a pause.
    final asked = repository.queries.length;
    await tester.enterText(find.byType(TextField), 'qa');
    await tester.pump(const Duration(milliseconds: 200));
    await tester.enterText(find.byType(TextField), 'qa eng');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(repository.queries.skip(asked).map((q) => q.search), ['qa eng']);

    // Filters keep the search text; clearing them too.
    await tester.tap(find.byTooltip('Filters'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Remote').last);
    await tester.tap(find.text('Remote').last);
    await tester.pump();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(repository.queries.last.search, 'qa eng');
    expect(repository.queries.last.multi, {
      'work_modes': {'remote'},
    });
    await tester.tap(find.text('Clear Filters'));
    await tester.pumpAndSettle();
    expect(repository.queries.last.isFiltered, isFalse);
    expect(repository.queries.last.search, 'qa eng');

    // Squad: the card shows what the server says after each change.
    await tester.tap(find.text('Add to squad'));
    await tester.pumpAndSettle();
    expect(find.text('Remove'), findsOneWidget);
    expect(find.text('Add to squad'), findsNothing);

    // Changing it in the profile reloads the list behind.
    await tester.tap(find.text('View Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Remove'));
    await tester.tap(find.text('Remove'));
    await tester.pumpAndSettle();
    expect(find.text('Add to squad'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(MarketplaceView), findsOneWidget);
    expect(find.text('Add to squad'), findsOneWidget);

    // What waits for the API stays out of a signed-in client's way.
    await go(
      tester,
      AppRouter.marketplaceOf('3', talentId: '1', replacement: true),
    );
    expect(find.text('Use as Replacement'), findsNothing);
    await go(
      tester,
      AppRouter.marketplaceOf('3', talentId: '1', expertReport: true),
    );
    expect(location(), AppRouter.dashboardOf('3'));
    await go(tester, AppRouter.marketplaceOf('3'));
    await tester.tap(find.text('New Hiring Request'));
    await tester.pumpAndSettle();
    expect(find.text('This service is not connected yet.'), findsOneWidget);
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();

    // Without a workspace there is nothing to show.
    await go(tester, AppRouter.marketplace);
    expect(location(), AppRouter.workspaces);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
