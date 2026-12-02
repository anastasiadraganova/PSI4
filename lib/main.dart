import 'package:flutter/material.dart';

import 'platform_io.dart';
import 'rates_repository.dart';
import 'telemetry.dart';
import 'ui/home_page.dart';
import 'ui/theme.dart';

void main() {
  final telemetry = LangfuseTelemetry.fromEnvironment();
  runApp(CurrencyApp(
    repository: RatesRepository(fetch: httpFetch, store: PrefsStore(), telemetry: telemetry),
    telemetry: telemetry,
  ));
}

class CurrencyApp extends StatelessWidget {
  const CurrencyApp({super.key, required this.repository, this.telemetry = const NoopTelemetry()});

  final RatesRepository repository;
  final Telemetry telemetry;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Курсы валют',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: HomePage(repository: repository, telemetry: telemetry),
    );
  }
}
