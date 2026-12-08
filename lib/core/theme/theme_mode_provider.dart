import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_mode_provider.g.dart';

/// App-wide theme mode. Defaults to following the system setting and can be
/// changed from the notice board menu.
@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  @override
  ThemeMode build() => ThemeMode.system;

  void setMode(ThemeMode mode) {
    if (state == mode) return;
    state = mode;
  }
}
