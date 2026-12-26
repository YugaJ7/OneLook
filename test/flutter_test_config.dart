import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_fonts/src/google_fonts_base.dart' as google_fonts;

const _fontPrefix = 'test_fonts/';

/// Google Fonts downloads Noto Sans at runtime, which tests can't do. Serve
/// the Roboto that ships with Flutter in its place, for realistic text sizes.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  final roboto = ByteData.sublistView(
      File('$flutterRoot/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf')
          .readAsBytesSync());

  google_fonts.assetManifest = _FontManifest();
  final assets = Platform.environment['UNIT_TEST_ASSETS']!;
  binding.defaultBinaryMessenger.setMockMessageHandler('flutter/assets',
      (message) async {
    final key = Uri.decodeFull(utf8.decode(Uint8List.sublistView(message!)));
    if (key.startsWith(_fontPrefix)) return roboto;
    final file = File('$assets/$key');
    if (!file.existsSync()) return null;
    return ByteData.sublistView(file.readAsBytesSync());
  });

  // Load every weight the app uses now, so none loads in the middle of a test.
  await GoogleFonts.pendingFonts([
    for (final weight in [
      FontWeight.normal,
      FontWeight.w500,
      FontWeight.w600,
      FontWeight.bold
    ])
      GoogleFonts.notoSans(fontWeight: weight),
  ]);

  await testMain();
}

class _FontManifest implements AssetManifest {
  @override
  List<String> listAssets() => [
        for (final style in ['Regular', 'Medium', 'SemiBold', 'Bold'])
          '${_fontPrefix}NotoSans-$style.ttf'
      ];

  @override
  List<AssetMetadata>? getAssetVariants(String key) => null;
}
