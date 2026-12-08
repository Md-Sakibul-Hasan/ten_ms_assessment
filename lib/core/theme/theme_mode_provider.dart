import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'theme_mode_provider.g.dart';

/// App-wide theme mode. Defaults to following the system setting.
@riverpod
ThemeMode themeMode(Ref ref) => ThemeMode.system;
