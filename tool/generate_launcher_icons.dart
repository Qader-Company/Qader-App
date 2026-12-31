// Run: flutter test --no-pub tool/generate_launcher_icons.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

const _navy = '#0E1B3D';
const _accent = '#4374FA';

// Center of the mark's bounding box in the logo's own coordinates. It is also
// the ring's axis, so the ring looks centered under every launcher mask.
const _centerX = 394.68;
const _centerY = 158.9;
const _masterScale = 2.05;
const _adaptiveScale = .18;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Generate Qader launcher resources from the logo mark', () async {
    final logo = File('assets/icons/figma/qader_logo.svg').readAsStringSync();
    // The mark is the ring, its two dots and the blue accent. The
    // Arabic/English wordmark is unreadable at launcher sizes.
    final paths = RegExp(
      r'<path id="mark_[^>]+/>',
    ).allMatches(logo).map((match) => match.group(0)!).toList();
    expect(paths.length, 3);
    final whiteMark = paths.join('\n    ').replaceAll(_navy, '#FFFFFF');
    final master =
        '''<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">
  <rect width="1024" height="1024" fill="$_navy"/>
  <g transform="translate(512 512) scale($_masterScale) translate(-$_centerX -$_centerY)">
    $whiteMark
  </g>
</svg>
''';
    Directory('assets/branding').createSync(recursive: true);
    File('assets/branding/launcher_icon.svg').writeAsStringSync(master);
    final picture = await vg.loadPicture(SvgStringLoader(master), null);
    try {
      await _png(picture, 1024, 'assets/branding/launcher_icon.png');
      for (final density in {
        'mdpi': 48,
        'hdpi': 72,
        'xhdpi': 96,
        'xxhdpi': 144,
        'xxxhdpi': 192,
      }.entries) {
        await _png(
          picture,
          density.value,
          'android/app/src/main/res/mipmap-${density.key}/ic_launcher.png',
        );
      }
      final catalog =
          jsonDecode(
                File(
                  'ios/Runner/Assets.xcassets/AppIcon.appiconset/Contents.json',
                ).readAsStringSync(),
              )
              as Map<String, dynamic>;
      final sizes = <String, int>{};
      for (final entry in catalog['images'] as List) {
        final size = double.parse((entry['size'] as String).split('x').first);
        final scale = double.parse(
          (entry['scale'] as String).replaceAll('x', ''),
        );
        sizes[entry['filename'] as String] = (size * scale).round();
      }
      for (final entry in sizes.entries) {
        await _png(
          picture,
          entry.value,
          'ios/Runner/Assets.xcassets/AppIcon.appiconset/${entry.key}',
        );
      }
    } finally {
      picture.picture.dispose();
    }

    // 108dp adaptive viewport: the entire mark fits within the central 66dp
    // safe circle, including its detached dot, under every launcher mask.
    String adaptivePaths({required bool monochrome}) => paths
        .map((path) {
          final data = RegExp(r'\sd="([^"]+)"').firstMatch(path)!.group(1)!;
          expect(data, startsWith('M'));
          final color = !monochrome && path.contains(_accent)
              ? _accent
              : '#FFFFFF';
          return '    <path android:fillColor="$color" android:fillType="evenOdd"\n'
              '        android:pathData="$data"/>';
        })
        .join('\n');
    // Themed icons are tinted by the system, so they get a one-color layer.
    for (final layer in {'foreground': false, 'monochrome': true}.entries) {
      _write(
        'android/app/src/main/res/drawable/ic_launcher_${layer.key}.xml',
        '''<?xml version="1.0" encoding="utf-8"?>
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp" android:height="108dp"
    android:viewportWidth="108" android:viewportHeight="108">
  <group android:translateX="${(54 - _centerX * _adaptiveScale).toStringAsFixed(3)}"
      android:translateY="${(54 - _centerY * _adaptiveScale).toStringAsFixed(3)}"
      android:scaleX="$_adaptiveScale" android:scaleY="$_adaptiveScale">
${adaptivePaths(monochrome: layer.value)}
  </group>
</vector>
''',
      );
    }
    _write(
      'android/app/src/main/res/values/launcher_colors.xml',
      '''<?xml version="1.0" encoding="utf-8"?>
<resources>
  <color name="ic_launcher_background">$_navy</color>
</resources>
''',
    );
    for (final version in [26, 33]) {
      _write(
        'android/app/src/main/res/mipmap-anydpi-v$version/ic_launcher.xml',
        '''<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
  <background android:drawable="@color/ic_launcher_background"/>
  <foreground android:drawable="@drawable/ic_launcher_foreground"/>
${version >= 33 ? '  <monochrome android:drawable="@drawable/ic_launcher_monochrome"/>\n' : ''}</adaptive-icon>
''',
      );
    }
  });
}

void _write(String path, String contents) {
  final file = File(path);
  file.parent.createSync(recursive: true);
  file.writeAsStringSync(contents);
}

Future<void> _png(PictureInfo picture, int size, String path) async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder)..scale(size / 1024);
  canvas.drawPicture(picture.picture);
  final drawing = recorder.endRecording();
  final image = await drawing.toImage(size, size);
  drawing.dispose();
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    expect(data, isNotNull);
    final file = File(path);
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
    expect(file.lengthSync(), greaterThan(64));
  } finally {
    image.dispose();
  }
}
