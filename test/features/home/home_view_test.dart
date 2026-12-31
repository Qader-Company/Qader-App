import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qader/core/network/either.dart';
import 'package:qader/core/network/failure.dart';
import 'package:qader/features/home/domain/repositories/application_repository.dart';
import 'package:qader/features/home/domain/entities/talent_application.dart';
import 'package:qader/features/home/presentation/cubit/application_cubit.dart';
import 'package:qader/features/home/presentation/view/application_status_view.dart';
import 'package:qader/features/home/presentation/view/home_view.dart';
import 'package:qader/features/home/presentation/view/widgets/application_review_banner.dart';
import 'package:qader/features/home/presentation/view/widgets/home_skeleton.dart';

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

/// Returns queued results for `load()`, one per call.
class _Repo extends Fake implements ApplicationRepository {
  _Repo(this.results);
  final List<Either<Failure, TalentApplication>> results;
  int loads = 0;
  Completer<void>? gate;

  @override
  Future<Either<Failure, TalentApplication>> load() async {
    loads++;
    await gate?.future;
    return results.length > 1 ? results.removeAt(0) : results.single;
  }
}

Either<Failure, TalentApplication> _app(
  String screenState, {
  List<Map<String, dynamic>> faqs = const [],
  Map<String, dynamic>? statusMessage,
  bool? interviewRequired,
}) => Right(
  TalentApplication.fromJson({
    'id': 1,
    'status': 'x',
    'status_label': 'Label',
    'screen_state': screenState,
    'faqs': faqs,
    'status_message': statusMessage,
    'interview_required': interviewRequired,
  }),
);

void main() {
  Future<void> pump(WidgetTester tester, _Repo repo) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en', 'US'), Locale('ar', 'SA')],
        startLocale: const Locale('en', 'US'),
        saveLocale: false,
        path: 'assets/translations',
        assetLoader: const _Translations(),
        child: Builder(
          builder: (context) => RepositoryProvider<ApplicationRepository>.value(
            value: repo,
            child: MaterialApp(
              locale: context.locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: context.localizationDelegates,
              home: const HomeView(preview: false),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('under review shows the dashboard with the API FAQs', (
    tester,
  ) async {
    final repo = _Repo([
      _app(
        'under_review',
        faqs: [
          {
            'question': 'What does "Under Review" mean?',
            'answer': 'We are reviewing it.',
            'screen_states': ['under_review'],
            'display_order': 1,
          },
          {
            'question': 'Only for rejected',
            'answer': '-',
            'screen_states': ['rejected'],
            'display_order': 0,
          },
        ],
      ),
    ]);
    await pump(tester, repo);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(ApplicationReviewBanner), findsOneWidget);
    expect(find.byType(ApplicationStatusView), findsNothing);
    expect(find.text('What does "Under Review" mean?'), findsOneWidget);
    expect(find.text('Only for rejected'), findsNothing);
    // No status_message: the design's text.
    final context = tester.element(find.byType(ApplicationReviewBanner));
    expect(find.text('submitted_notice'.tr(context: context)), findsOneWidget);
  });

  testWidgets('the interviews step follows interview_required', (tester) async {
    await pump(
      tester,
      _Repo([
        _app('under_review', interviewRequired: true),
        _app('under_review', interviewRequired: false),
        _app('quiz_required', interviewRequired: false),
        _app('accepted', interviewRequired: false),
      ]),
    );
    await tester.pumpAndSettle();
    final cubit = tester
        .element(find.byType(ApplicationReviewBanner))
        .read<ApplicationCubit>();
    expect(find.text('Interviews'), findsOneWidget);

    // The reviewers turn it off while the home is open: a refresh shows it.
    await cubit.load();
    await tester.pumpAndSettle();
    expect(find.text('Interviews'), findsNothing);
    expect(find.text('Under Review'), findsOneWidget);
    expect(find.text('Accepted'), findsOneWidget);

    await cubit.load();
    await tester.pumpAndSettle();
    expect(find.text('Interviews'), findsNothing);
    expect(find.text('Quiz'), findsOneWidget);

    await cubit.load();
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationStatusView), findsOneWidget);
    expect(find.text('Interviews'), findsNothing);
    expect(find.textContaining('passed the interview'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('under review shows the backend status_message', (tester) async {
    await pump(
      tester,
      _Repo([
        _app(
          'under_review',
          statusMessage: {
            'key': 'under_review',
            'type': 'info',
            'title': 'Your profile is under review',
            'message': 'A Qader reviewer opened your application.',
          },
        ),
      ]),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Your profile is under review'), findsOneWidget);
    expect(
      find.text('A Qader reviewer opened your application.'),
      findsOneWidget,
    );
    final context = tester.element(find.byType(ApplicationReviewBanner));
    expect(find.text('submitted_notice'.tr(context: context)), findsNothing);
  });

  testWidgets('other screen states open the matching status screen', (
    tester,
  ) async {
    await pump(tester, _Repo([_app('interview_confirmed')]));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final view = tester.widget<ApplicationStatusView>(
      find.byType(ApplicationStatusView),
    );
    expect(view.initialStatus.name, 'confirmed');
    expect(view.application?.screenState, 'interview_confirmed');
  });

  testWidgets('shows loading, then an error with a working retry', (
    tester,
  ) async {
    final repo = _Repo([
      const Left(NetworkFailure(message: 'offline')),
      _app('under_review'),
    ])..gate = Completer<void>();
    await pump(tester, repo);
    await tester.pump();
    expect(find.byType(HomeSkeleton), findsOneWidget);

    repo.gate!.complete();
    repo.gate = null;
    await tester.pumpAndSettle();
    expect(
      find.text("We couldn't load your application status."),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(repo.loads, 2);
    expect(find.byType(ApplicationReviewBanner), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no FAQ card when the backend sends none for the screen', (
    tester,
  ) async {
    await pump(tester, _Repo([_app('under_review')]));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationReviewBanner), findsOneWidget);
    expect(find.text('Review Process — FAQ'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await pump(tester, _Repo([_app('accepted')]));
    await tester.pumpAndSettle();
    expect(find.byType(ApplicationStatusView), findsOneWidget);
    expect(find.text('Review Process — FAQ'), findsNothing);
    expect(find.text('Interview Req'), findsNothing);
  });

  testWidgets('changing the language reloads the application', (tester) async {
    final repo = _Repo([_app('under_review')]);
    await pump(tester, repo);
    await tester.pumpAndSettle();
    expect(repo.loads, 1);
    await tester
        .element(find.byType(HomeView))
        .setLocale(const Locale('ar', 'SA'));
    await tester.pumpAndSettle();
    expect(repo.loads, 2);
    expect(tester.takeException(), isNull);
  });
}
