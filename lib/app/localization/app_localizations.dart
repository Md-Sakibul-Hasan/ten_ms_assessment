import 'package:flutter/widgets.dart';

/// Localization configuration shared by the app bootstrap and widgets.
abstract final class AppLocalization {
  static const String path = 'assets/translations';
  static const Locale fallbackLocale = Locale('en');
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('bn'),
  ];
}
