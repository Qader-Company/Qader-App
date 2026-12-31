import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

/// The app sells nothing: store rules forbid paying outside their billing.
void main() {
  for (final file in ['en-US', 'ar-SA']) {
    test('no text in $file offers something to buy', () {
      final texts =
          (jsonDecode(File('assets/translations/$file.json').readAsStringSync())
                  as Map<String, dynamic>)
              .values
              .whereType<String>();
      final selling = RegExp(
        r'one-time payment|buy the|egp \d|\$\d|money-back|دفعة واحدة|اشتر|شراء',
        caseSensitive: false,
      );
      expect(texts.where(selling.hasMatch), isEmpty);
    });
  }
}
