import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pigmara/core/app_info.dart';

void main() {
  test('the shown version matches pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull);
    expect(appVersion, match!.group(1));
  });
}
