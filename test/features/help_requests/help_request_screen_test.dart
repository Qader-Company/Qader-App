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
import 'package:qader/features/help_requests/domain/entities/help_request_options.dart';
import 'package:qader/features/help_requests/domain/repositories/help_requests_repository.dart';
import 'package:qader/features/help_requests/presentation/cubit/help_request_cubit.dart';
import 'package:qader/features/help_requests/presentation/preview/preview_help_requests_repository.dart';
import 'package:qader/features/help_requests/presentation/view/help_request_view.dart';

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

class _Repo extends Fake implements HelpRequestsRepository {
  Failure? failure;
  @override
  Future<Either<Failure, HelpRequestOptions>> options(String id) async =>
      failure == null ? const Right(previewHelpOptions) : Left(failure!);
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
    final cubit = HelpRequestCubit(repo, '1');
    addTearDown(cubit.close);
    await cubit.load();
    expect(cubit.state.failure?.message, 'offline');
    repo.failure = null;
    await cubit.load();
    expect(cubit.state.options?.types, hasLength(3));
    expect(cubit.state.failure, isNull);
  });

  testWidgets('the assistance form follows the Figma frames', (tester) async {
    await start(tester);
    await go(tester, '${AppRouter.dashboardOf('1', preview: true)}&empty=true');
    await tester.scrollUntilVisible(
      find.text('Request Assistance'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // Clear of the support button in the corner.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Request Assistance'));
    await tester.pumpAndSettle();
    expect(find.byType(HelpRequestView), findsOneWidget);
    expect(find.text('Tell us what you need'), findsNothing);
    await capture(tester, 'help_request');

    // Cancel sends nothing and goes back to the dashboard.
    expect(find.textContaining('within 1 business day'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(HelpRequestView), findsNothing);
    await tester.tap(find.text('Request Assistance'));
    await tester.pumpAndSettle();

    // Nothing is sent before the form is filled.
    await tester.tap(find.text('Submit Request'));
    await tester.pumpAndSettle();
    expect(find.text('Request Submitted Successfully'), findsNothing);

    // "Other" asks what the client needs.
    await tester.tap(find.text('select an option'), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Other').last);
    await tester.pumpAndSettle();
    expect(find.text('Tell us what you need'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'A QA engineer');
    await tester.enterText(find.byType(TextFormField).last, 'a@b.co');
    await capture(tester, 'help_request_other');
    // The preview sends nothing: it says so.
    await tester.tap(find.text('Submit Request'));
    await tester.pumpAndSettle();
    expect(find.text('Request Submitted Successfully'), findsNothing);
    expect(find.text('This service is not connected yet.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // WhatsApp takes a phone number instead.
    await tester.tap(find.text('Whatsapp'));
    await tester.pumpAndSettle();
    expect(find.text('+20 100 000 0000'), findsOneWidget);

    await tester.element(find.byType(MyApp)).setLocale(arabicLocale);
    await tester.pumpAndSettle();
    await capture(tester, 'help_request_arabic');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('signed-in clients send their request', (tester) async {
    await start(tester);
    final preferences = sl<AppPreferences>();
    await preferences.setAccountRole('client');
    await preferences.saveToken('access');
    final repository = _Own();
    sl.unregister<HelpRequestsRepository>();
    sl.registerSingleton<HelpRequestsRepository>(repository);
    await go(tester, AppRouter.helpRequestOf('3'));
    expect(find.byType(HelpRequestView), findsOneWidget);
    // The account's own address is filled in.
    expect(find.text('client@qader.test'), findsOneWidget);

    await tester.tap(find.text('select an option'), warnIfMissed: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hiring Support').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Request'));
    await tester.pumpAndSettle();
    expect(repository.sent?.type, 'hiring_support');
    expect(repository.sent?.email, 'client@qader.test');
    expect(find.text('Request Submitted Successfully'), findsOneWidget);
    await capture(tester, 'help_request_sent');
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

/// A client's own form, as the API repository gives it.
class _Own extends PreviewHelpRequestsRepository {
  HelpRequestDraft? sent;

  @override
  Future<Either<Failure, HelpRequestOptions>> options(String id) async =>
      const Right(
        HelpRequestOptions(
          types: [HelpType(value: 'hiring_support', label: 'Hiring Support')],
          email: 'client@qader.test',
        ),
      );

  @override
  Future<Either<Failure, void>> send(
    String workspaceId,
    HelpRequestDraft request,
  ) async {
    sent = request;
    return const Right(null);
  }
}
