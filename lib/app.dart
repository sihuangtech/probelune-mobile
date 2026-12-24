import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';

import 'generated/l10n/app_localizations.dart';
import 'localization.dart';
import 'services/locale.dart';

import 'services/instances.dart';
import 'screens/home.dart';
import 'theme.dart';

class ProbeluneApp extends StatelessWidget {
  const ProbeluneApp({super.key, required this.instances});
  final Instances instances;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<Locale?>(
    valueListenable: preferredLocale,
    builder: (context, locale, _) => ValueListenableBuilder<ThemeMode>(
      valueListenable: preferredTheme,
      builder: (context, themeMode, _) => MaterialApp(
        themeMode: themeMode,
        darkTheme: probeTheme(Brightness.dark),
        locale: locale,
        localeListResolutionCallback: (locales, supported) =>
            resolveDeviceLocale(locales?.firstOrNull ?? const Locale('en')),
        builder: (context, child) {
          Intl.defaultLocale = Localizations.localeOf(context).toLanguageTag();
          return child!;
        },
        onGenerateTitle: (context) => message(context, 'mProbelune972d'),
        debugShowCheckedModeBanner: false,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        theme: probeTheme(Brightness.light),
        home: HomeScreen(instances),
      ),
    ),
  );
}
