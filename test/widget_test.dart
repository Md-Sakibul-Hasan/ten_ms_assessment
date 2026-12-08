import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ten_ms_assessment/core/theme/app_theme.dart';

void main() {
  test('light and dark themes are Material 3 with matching brightness', () {
    final light = AppTheme.light();
    final dark = AppTheme.dark();

    expect(light.useMaterial3, isTrue);
    expect(light.brightness, Brightness.light);
    expect(dark.useMaterial3, isTrue);
    expect(dark.brightness, Brightness.dark);
  });
}
