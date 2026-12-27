import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

const Locale appLocale = Locale('ar');
const List<Locale> appSupportedLocales = [appLocale];
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];
