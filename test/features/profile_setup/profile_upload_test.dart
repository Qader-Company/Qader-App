import 'dart:convert';
import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qader/features/profile_setup/presentation/widgets/profile_upload.dart';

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
  final form = GlobalKey<FormState>();

  Future<void> pump(
    WidgetTester tester, {
    List<PlatformFile> files = const [],
    Map<String, dynamic>? savedCv,
    ValueChanged<List<PlatformFile>>? onChanged,
  }) async {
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
          builder: (context) => MaterialApp(
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: context.localizationDelegates,
            home: Scaffold(
              body: Form(
                key: form,
                child: ProfileUpload(
                  files: files,
                  savedCv: savedCv,
                  onChanged: onChanged ?? (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final prompt = find.text('Drag & Drop your cv here');

  testWidgets('without a CV it asks for one', (tester) async {
    await pump(tester);
    expect(prompt, findsOneWidget);
    expect(form.currentState!.validate(), isFalse);
  });

  testWidgets('a picked CV replaces the prompt and can be removed', (
    tester,
  ) async {
    List<PlatformFile>? changed;
    await pump(
      tester,
      files: [PlatformFile(name: 'mine.pdf', size: 2048)],
      onChanged: (files) => changed = files,
    );
    expect(prompt, findsNothing);
    expect(find.text('mine.pdf'), findsOneWidget);
    expect(find.text('2 KB'), findsOneWidget);
    expect(find.byTooltip('Replace CV'), findsOneWidget);
    expect(form.currentState!.validate(), isTrue);
    await tester.tap(find.byTooltip('Remove CV'));
    expect(changed, isEmpty);
  });

  testWidgets('a saved CV is not asked for again, even without a name', (
    tester,
  ) async {
    await pump(tester, savedCv: {'id': 2, 'file_name': 'saved.pdf'});
    expect(prompt, findsNothing);
    expect(find.text('saved.pdf'), findsOneWidget);
    expect(find.text('Uploaded'), findsOneWidget);
    expect(find.byTooltip('Remove CV'), findsNothing);
    expect(form.currentState!.validate(), isTrue);

    await pump(tester, savedCv: {'id': 2});
    expect(find.text('CV'), findsOneWidget);
    expect(form.currentState!.validate(), isTrue);
  });
}
