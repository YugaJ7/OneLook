import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:onelook/components/style/text.dart';

/// Tests draw text as boxes unless the font is loaded; with it, texts have
/// their real size.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  final loader = FontLoader(TextStyles.fontFamily);
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    loader.addFont(rootBundle.load('assets/fonts/NotoSans-$weight.ttf'));
  }
  await loader.load();
  await testMain();
}
