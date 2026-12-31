import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qader/app/app.dart';
import 'package:qader/app/di/dependencies.dart';
import 'package:qader/core/env/app_env.dart';
import 'package:qader/core/locale/language_manager.dart';
import 'package:qader/core/router/app_router.dart';
import 'package:qader/core/storage/app_preferences.dart';
import 'package:qader/features/application_quiz/presentation/widgets/quiz_timer.dart';
import 'package:qader/features/profile_setup/presentation/cubit/profile_setup_cubit.dart';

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

  /// Finishes the page's animations. The quiz timer ticks for as long as a
  /// question is open, so `pumpAndSettle` would never return.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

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
    await settle(tester);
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
    await settle(tester);
  }

  test('the time left is easy to read', () {
    expect(formatQuizTime(1800), '30:00');
    expect(formatQuizTime(59), '00:59');
    expect(formatQuizTime(3661), '1:01:01');
  });

  testWidgets('the whole quiz, from the home to the end', (tester) async {
    await start(tester);
    await go(tester, '/home?preview=true&quiz=true');
    await capture(tester, 'quiz_home');
    await tester.tap(find.text('Go to Quiz'));
    await settle(tester);
    await capture(tester, 'quiz_intro');
    await tester.tap(find.text('Start Quiz'));
    await settle(tester);
    expect(find.text('Question 1 of 5'), findsOneWidget);
    expect(find.text('0 of 5 answered'), findsOneWidget);

    await tester.tap(find.text('BlocSelector'));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(find.text('1 of 5 answered'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    await capture(tester, 'quiz_question');

    await tester.tap(find.text('Next'));
    await settle(tester);
    await tester.tap(find.text('Next'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'I added logs first.');
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    await capture(tester, 'quiz_question_text');

    // The answer is still there after moving away and back.
    await tester.tap(find.text('Next'));
    await settle(tester);
    await tester.tap(find.text('Previous'));
    await settle(tester);
    expect(find.text('I added logs first.'), findsOneWidget);

    for (final button in ['Next', 'Next', 'Review Answers']) {
      await tester.tap(find.text(button));
      await settle(tester);
    }
    expect(find.text('Questions without an answer: 3'), findsOneWidget);
    await capture(tester, 'quiz_review');

    await tester.tap(find.text('Submit Quiz'));
    await settle(tester);
    await capture(tester, 'quiz_submit_dialog');
    await tester.tap(find.text('Keep Working'));
    await settle(tester);
    // A number opens its question.
    await tester.tap(find.text('2'));
    await settle(tester);
    expect(find.text('Question 2 of 5'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await settle(tester);
    }
    await tester.tap(find.text('Review Answers'));
    await settle(tester);
    await tester.tap(find.text('Submit Quiz'));
    await settle(tester);
    await tester.tap(find.text('Submit Quiz').last);
    await settle(tester);
    expect(find.text('Quiz submitted'), findsOneWidget);
    await capture(tester, 'quiz_submitted');
    await tester.tap(find.text('Back to Home'));
    await settle(tester);
    // The quiz is done: the home moves on to the review.
    expect(find.text('Go to Quiz'), findsNothing);
    expect(find.text('Your Profile Is Being Reviewed'), findsOneWidget);
  });

  testWidgets('leaving an open quiz asks first', (tester) async {
    await start(tester);
    await go(tester, '/home?preview=true&quiz=true');
    await tester.tap(find.text('Go to Quiz'));
    await settle(tester);
    await tester.tap(find.text('Start Quiz'));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Leave the quiz?'), findsOneWidget);
    // Nothing answered, nothing saved.
    expect(find.text('Saved'), findsNothing);
    // Staying is the main button, above leaving.
    expect(
      tester.getCenter(find.text('Keep Working')).dy,
      lessThan(tester.getCenter(find.text('Leave')).dy),
    );
    await capture(tester, 'quiz_leave_dialog');
    await tester.tap(find.text('Keep Working'));
    await settle(tester);
    expect(find.text('Question 1 of 5'), findsOneWidget);
    await tester.tap(find.text('BlocSelector'));
    await settle(tester);
    await tester.tap(find.byIcon(Icons.close));
    await settle(tester);
    await tester.tap(find.text('Leave'));
    await settle(tester);

    // The home shows the time running, and continues the same attempt.
    expect(find.byType(QuizTimer), findsOneWidget);
    await capture(tester, 'quiz_home_open');
    await tester.tap(find.text('Continue Quiz'));
    await settle(tester);
    expect(find.text('Question 1 of 5'), findsOneWidget);
    expect(find.text('1 of 5 answered'), findsOneWidget);
  });

  for (final (language, open, later, home, submit) in const [
    ('en', 'Go to Quiz', 'Later', 'Next Step: Your Quiz', 'Start Quiz'),
    (
      'ar',
      'الانتقال إلى الكويز',
      'لاحقًا',
      'خطوتك التالية: الكويز',
      'ابدأ الكويز',
    ),
  ]) {
    testWidgets('a submitted profile offers the quiz ($language)', (
      tester,
    ) async {
      await start(tester);
      if (language == 'ar') {
        await tester
            .element(find.byType(Navigator).first)
            .setLocale(arabicLocale);
        await settle(tester);
      }
      Future<void> confirmation() async {
        await go(tester, '/profile-setup?quiz=true');
        // Straight to the last step: the forms have their own tests.
        tester
            .widget<BlocBuilder<ProfileSetupCubit, ProfileSetupState>>(
              find
                  .byType(BlocBuilder<ProfileSetupCubit, ProfileSetupState>)
                  .first,
            )
            .bloc!
            .go(4);
        await settle(tester);
        expect(find.text(open), findsOneWidget);
      }

      await confirmation();
      await capture(tester, 'quiz_profile_submitted_$language');
      await tester.tap(find.text(later));
      await settle(tester);
      expect(find.text(home), findsOneWidget);

      await confirmation();
      await tester.tap(find.text(open));
      await settle(tester);
      expect(find.text(submit), findsOneWidget);
      // Leaving before the start: the quiz still waits on the home.
      await tester.tap(find.byType(BackButton));
      await settle(tester);
      expect(find.text(home), findsOneWidget);
    });
  }

  testWidgets('Arabic, on a small phone', (tester) async {
    await start(tester);
    tester.view.physicalSize = const Size(320, 640);
    await tester.element(find.byType(Navigator).first).setLocale(arabicLocale);
    await settle(tester);
    await go(tester, '/home?preview=true&quiz=true');
    await capture(tester, 'quiz_home_arabic');
    await go(tester, '/quiz?preview=true');
    await capture(tester, 'quiz_intro_arabic');
    await tester.tap(find.text('ابدأ الكويز'));
    await settle(tester);
    await capture(tester, 'quiz_question_arabic');
    // Through the home: the same path would keep the open quiz.
    await go(tester, '/home?preview=true');
    await go(tester, '/quiz?preview=true&status=expired');
    expect(find.text('انتهى الوقت'), findsOneWidget);
    await capture(tester, 'quiz_expired_arabic');
  });
}
