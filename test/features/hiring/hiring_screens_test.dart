import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/hiring/domain/entities/hiring_item.dart';
import 'package:qader/features/hiring/domain/entities/hiring_request.dart';
import 'package:qader/features/hiring/domain/entities/hiring_team.dart';
import 'package:qader/features/hiring/domain/repositories/hiring_repository.dart';
import 'package:qader/features/hiring/presentation/preview/preview_hiring_repository.dart';
import 'package:qader/app/app.dart';
import 'package:qader/app/di/dependencies.dart';
import 'package:qader/core/env/app_env.dart';
import 'package:qader/core/locale/language_manager.dart';
import 'package:qader/core/router/app_router.dart';
import 'package:qader/core/storage/app_preferences.dart';
import 'package:qader/features/hiring/presentation/view/build_team_view.dart';
import 'package:qader/features/hiring/presentation/view/hiring_request_view.dart';
import 'package:qader/features/hiring/presentation/cubit/hiring_requests_cubit.dart';
import 'package:qader/features/hiring/presentation/view/hiring_requests_view.dart';
import 'package:qader/features/talent_marketplace/presentation/view/marketplace_view.dart';
import 'package:qader/features/workspaces/domain/entities/workspace.dart';
import 'package:qader/features/workspaces/domain/repositories/workspaces_repository.dart';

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

  String location() =>
      AppRouter.router.routerDelegate.currentConfiguration.uri.toString();

  testWidgets('Build Your Team follows the Figma frame', (tester) async {
    await start(tester);
    await go(tester, AppRouter.dashboardOf('1', preview: true));
    await tester.tap(find.text('New Hiring Request'));
    await tester.pumpAndSettle();
    expect(find.byType(BuildTeamView), findsOneWidget);
    expect(find.text('Build Your Team'), findsOneWidget);
    await capture(tester, 'hiring_team');

    // One interview choice for the checked talents.
    await tester.tap(find.byType(Checkbox).first);
    await tester.pump();
    expect(
      find.textContaining('(3 selected)', findRichText: true),
      findsOneWidget,
    );
    await tester.tap(find.text('No Interview'));
    await tester.pump();

    final page = find
        .descendant(
          of: find.byType(BuildTeamView),
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Confirm'),
      400,
      scrollable: page,
    );
    expect(find.textContaining('16,200'), findsOneWidget);
    expect(find.textContaining('2,520'), findsNWidgets(2));
    await capture(tester, 'hiring_team_summary');

    // An offer under the talent's range is refused.
    await tester.scrollUntilVisible(
      find.text('6,500').first,
      -300,
      scrollable: page,
    );
    await tester.enterText(find.text('6,500').first, '100');
    await tester.scrollUntilVisible(
      find.text('Confirm'),
      400,
      scrollable: page,
    );
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining("The offer can't be less than"),
      -300,
      scrollable: page,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('every hiring state follows its Figma frame', (tester) async {
    await start(tester);
    Future<void> open(String id) =>
        go(tester, AppRouter.hiringItemOf('1', '1', id, preview: true));

    await open('awaitingResponse');
    expect(find.text('Hiring Progress'), findsOneWidget);
    await capture(tester, 'hiring_item_awaiting');
    await tester.scrollUntilVisible(find.text('Awaiting Talent Response'), 300);
    await capture(tester, 'hiring_item_awaiting_bottom');

    // The menu puts hiring on hold or cancels it.
    await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Put Hiring on Hold'), findsOneWidget);
    await capture(tester, 'hiring_item_menu');
    await tester.tap(find.text('Cancel Hiring'));
    await tester.pumpAndSettle();
    expect(find.text('Cancel Hiring?'), findsOneWidget);
    await capture(tester, 'hiring_item_cancel_sheet');
    await tester.tap(find.text('Keep Hiring'));
    await tester.pumpAndSettle();

    await open('onHold');
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Resume Hiring'), findsOneWidget);
    await tester.tapAt(const Offset(10, 800));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Hiring Process On Hold'), 300);
    await capture(tester, 'hiring_item_on_hold');

    await open('cancelled');
    expect(find.textContaining('Hiring Cancelled'), findsOneWidget);
    expect(find.byTooltip('More'), findsNothing);
    await tester.scrollUntilVisible(find.text('Cancellation Details'), 300);
    await capture(tester, 'hiring_item_cancelled');

    await open('talentRejected');
    expect(find.text('Talent rejected the offer'), findsOneWidget);
    await capture(tester, 'hiring_item_rejected');
    // The backend suggests talents for the empty place.
    await tester.scrollUntilVisible(find.text('Suggested Replacements'), 300);
    expect(find.text('QDR-3120'), findsOneWidget);
    await capture(tester, 'hiring_item_replacements');
    await tester.tap(find.text('QDR-3120'));
    await tester.pumpAndSettle();
    expect(find.text('Use as Replacement'), findsOneWidget);

    await open('waitingForTimes');
    await tester.scrollUntilVisible(
      find.text('Waiting for Available Times'),
      300,
    );
    await capture(tester, 'hiring_item_waiting_times');

    await open('interviewScheduled');
    await tester.scrollUntilVisible(find.text('Join Interview'), 300);
    await capture(tester, 'hiring_item_scheduled');
    // The hold question names the interview it cancels.
    await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Put Hiring on Hold'));
    await tester.pumpAndSettle();
    expect(find.text('Interview — Jun 23, 2025 at 2:00 PM'), findsOneWidget);
    await capture(tester, 'hiring_item_hold_sheet');
    // The preview sends nothing: the sheet closes and says so.
    await tester.tap(find.text('Put on Hold'));
    await tester.pumpAndSettle();
    expect(find.text('Put Hiring on Hold?'), findsNothing);
    expect(find.text('This service is not connected yet.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // The client's own rejection ends at the interview, with the reason.
    await open('clientRejected');
    expect(find.text('Talent rejected the offer'), findsNothing);
    expect(
      find.text('You decided not to proceed with this talent'),
      findsOneWidget,
    );
    expect(find.textContaining('Reason: Looking'), findsOneWidget);
    await capture(tester, 'hiring_item_client_rejected');
    await tester.scrollUntilVisible(find.text('Suggested Replacements'), 300);
    expect(find.text('Proceed with Talent'), findsNothing);
    expect(find.textContaining('decision below'), findsNothing);

    await open('interviewCancelled');
    await tester.scrollUntilVisible(find.text('Current State'), 300);
    await capture(tester, 'hiring_item_interview_cancelled');

    await open('interviewCompleted');
    await tester.scrollUntilVisible(find.text('Proceed with Talent'), 300);
    await capture(tester, 'hiring_item_completed');

    await open('accepted');
    await tester.scrollUntilVisible(find.text('Contracted Status'), 300);
    await capture(tester, 'hiring_item_accepted');

    await tester.element(find.byType(MyApp)).setLocale(arabicLocale);
    await open('interviewScheduled');
    await capture(tester, 'hiring_item_arabic');
    await go(tester, AppRouter.hiringTeamOf('1', preview: true));
    await capture(tester, 'hiring_team_arabic');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('the hiring requests list and one request', (tester) async {
    await start(tester);
    await go(tester, AppRouter.dashboardOf('1', preview: true));
    final dashboard = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(
      find.text('View all').first,
      200,
      scrollable: dashboard,
    );
    await tester.tap(find.text('View all').first);
    await tester.pumpAndSettle();
    expect(find.byType(HiringRequestsView), findsOneWidget);
    expect(find.text('Active Workspace: Q3 Hiring Sprint'), findsOneWidget);
    await capture(tester, 'hiring_requests');
    // The search narrows the list once typing stops.
    await tester.enterText(find.byType(TextField), '2024-001');
    await tester.pump(HiringRequestsCubit.searchDelay);
    await tester.pumpAndSettle();
    expect(find.text('HR-2024-002'), findsNothing);
    await tester.enterText(find.byType(TextField), 'nothing');
    await tester.pump(HiringRequestsCubit.searchDelay);
    await tester.pumpAndSettle();
    expect(find.text('No hiring requests match your search.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '');
    await tester.pump(HiringRequestsCubit.searchDelay);
    await tester.pumpAndSettle();
    await tester.tap(find.text('All Statuses'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Completed').last);
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);
    // Dates open a menu: all of them, or a range.
    await tester.tap(find.text('All Dates'));
    await tester.pumpAndSettle();
    expect(find.text('Choose Dates'), findsOneWidget);
    await tester.tap(find.text('All Dates').last);
    await tester.pumpAndSettle();
    expect(find.text('All Dates'), findsOneWidget);

    await tester.tap(find.text('HR-2024-001'));
    await tester.pumpAndSettle();
    expect(find.byType(HiringRequestView), findsOneWidget);
    expect(find.text('All (5)'), findsOneWidget);
    expect(find.text('In Progress (3)'), findsOneWidget);
    await capture(tester, 'hiring_request');
    await tester.tap(find.text('Cancelled (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Backend Developer'), findsOneWidget);
    expect(find.text('DevOps Engineer'), findsNothing);
    await tester.tap(find.text('All (5)'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View Details').first);
    await tester.pumpAndSettle();
    expect(find.text('Contracted Status', skipOffstage: false), findsOneWidget);

    await tester.element(find.byType(MyApp)).setLocale(arabicLocale);
    await go(
      tester,
      AppRouter.hiringRequestsOf('1', requestId: 'HR-2024-001', preview: true),
    );
    await capture(tester, 'hiring_request_arabic');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a proposed interview time can be accepted or changed', (
    tester,
  ) async {
    await start(tester);
    final preferences = sl<AppPreferences>();
    await preferences.setAccountRole('client');
    await preferences.saveToken('access');
    sl.unregister<HiringRepository>();
    sl.registerSingleton<HiringRepository>(const _ProposedTime());
    sl.unregister<WorkspacesRepository>();
    sl.registerSingleton<WorkspacesRepository>(_OwnWorkspace());
    for (final arabic in [false, true]) {
      if (arabic) {
        await tester.element(find.byType(MyApp)).setLocale(arabicLocale);
      }
      final suffix = arabic ? '_ar' : '';
      await go(tester, AppRouter.hiringItemOf('3', '36', '17'));
      if (!arabic) {
        // The talent's facts, in the app's words.
        for (final fact in ['7 years', 'Male', '30 days', 'Yes']) {
          expect(find.text(fact), findsOneWidget);
        }
        expect(find.textContaining('5,000'), findsOneWidget);
      }
      await capture(tester, 'hiring_item_talent_facts$suffix');
      final accept = find.text(arabic ? 'الموافقة على الموعد' : 'Accept Time');
      await tester.scrollUntilVisible(accept, 300);
      await tester.drag(find.byType(ListView).last, const Offset(0, -200));
      await capture(tester, 'hiring_item_proposed$suffix');
      expect(
        find.text(arabic ? 'طلب موعد جديد' : 'Request New Time'),
        findsOneWidget,
      );
    }
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('signed-in clients get their own requests, never the samples', (
    tester,
  ) async {
    await start(tester);
    await go(tester, AppRouter.hiringTeamOf('3'));
    expect(location(), '${AppRouter.signIn}?role=client');

    final preferences = sl<AppPreferences>();
    await preferences.setAccountRole('client');
    await preferences.saveToken('access');
    sl.unregister<HiringRepository>();
    sl.registerSingleton<HiringRepository>(const _OwnRequests());
    sl.unregister<WorkspacesRepository>();
    sl.registerSingleton<WorkspacesRepository>(_OwnWorkspace());
    // The squad comes from the repository, and Confirm creates the request.
    await go(tester, AppRouter.hiringTeamOf('3'));
    expect(find.byType(BuildTeamView), findsOneWidget);
    expect(
      find.textContaining('QDR-9102', skipOffstage: false),
      findsOneWidget,
    );
    final confirm = find.text('Confirm', skipOffstage: false);
    await tester.ensureVisible(confirm);
    await tester.tap(confirm);
    await tester.pumpAndSettle();
    expect(find.text('This service is not connected yet.'), findsOneWidget);
    expect(location(), AppRouter.hiringTeamOf('3'));

    await go(tester, AppRouter.hiringRequestsOf('3'));
    expect(find.text('HR-OWN-1'), findsOneWidget);
    expect(find.text('Active Workspace: Own Workspace'), findsOneWidget);
    expect(find.text('HR-2024-001'), findsNothing);
    await tester.tap(find.text('HR-OWN-1'));
    await tester.pumpAndSettle();
    expect(find.text('QDR-OWN'), findsOneWidget);
    expect(find.text('QDR-9102'), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('an empty squad leads to the marketplace', (tester) async {
    await start(tester);
    final preferences = sl<AppPreferences>();
    await preferences.setAccountRole('client');
    await preferences.saveToken('access');
    sl.unregister<HiringRepository>();
    sl.registerSingleton<HiringRepository>(const _EmptySquad());
    await go(tester, AppRouter.hiringTeamOf('3'));
    expect(find.text('Confirm', skipOffstage: false), findsNothing);
    expect(find.text('Team Summary', skipOffstage: false), findsNothing);
    await capture(tester, 'hiring_team_empty');
    await tester.tap(find.text('Browse Talent'));
    await tester.pumpAndSettle();
    // Pushed over the team: the marketplace is on top.
    expect(find.byType(MarketplaceView), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

/// A talent whose interview time waits for the client, as the API gives it.
class _ProposedTime extends PreviewHiringRepository {
  const _ProposedTime();

  @override
  Future<Either<Failure, HiringItem>> item(
    String workspaceId,
    String requestId,
    String itemId,
  ) async => Right(
    HiringItem(
      id: itemId,
      talentId: '54',
      talentCode: 'QDR-S3PIU8JM',
      jobTitle: 'Software Engineer',
      seniority: 'Senior',
      profile: const HiringTalentProfile(
        years: 7,
        gender: 'male',
        noticeDays: 30,
        relocates: true,
        salaryMinimum: 5000,
        salaryMaximum: 8000,
        currency: r'$',
      ),
      workType: 'full_time',
      workMode: 'hybrid',
      location: 'Cairo, Egypt',
      status: HiringItemStatus.waitingForTimes,
      offer: const HiringOffer(salary: 6500, currency: r'$'),
      interview: HiringInterview(
        id: '11',
        startsAt: DateTime(2027, 1, 5, 14),
        endsAt: DateTime(2027, 1, 5, 15),
        timeZone: 'GMT+2',
      ),
      actions: const ['accept_schedule', 'request_schedule_change'],
    ),
  );
}

/// A client whose squad is still empty.
class _EmptySquad extends PreviewHiringRepository {
  const _EmptySquad();

  @override
  Future<Either<Failure, HiringTeam>> team(String workspaceId) async =>
      const Right(HiringTeam(candidates: []));
}

class _OwnWorkspace extends Fake implements WorkspacesRepository {
  @override
  Future<Either<Failure, List<Workspace>>> workspaces() async => const Right([
    Workspace(id: '1', name: 'Other'),
    Workspace(id: '3', name: 'Own Workspace'),
  ]);
}

/// A client's own requests, as the API repository gives them.
class _OwnRequests extends PreviewHiringRepository {
  const _OwnRequests();

  @override
  Future<Either<Failure, HiringRequestList>> requests(
    String workspaceId, {
    String search = '',
    HiringRequestStatus? status,
    DateTime? from,
    DateTime? to,
  }) async => const Right(
    HiringRequestList(
      requests: [
        HiringRequestSummary(
          id: '1',
          code: 'HR-OWN-1',
          statusLabel: 'Active',
          talents: 1,
          progress: 0,
        ),
      ],
    ),
  );

  @override
  Future<Either<Failure, HiringRequest>> request(
    String workspaceId,
    String requestId,
  ) async => const Right(
    HiringRequest(
      id: '1',
      code: 'HR-OWN-1',
      statusLabel: 'Active',
      items: [
        HiringRequestItem(
          id: '17',
          talentCode: 'QDR-OWN',
          jobTitle: 'Frontend Developer',
          stage: HiringRequestStage.interviewScheduling,
          statusLabel: 'Interview',
          salary: 26500,
          currency: 'EGP',
        ),
      ],
    ),
  );
}
