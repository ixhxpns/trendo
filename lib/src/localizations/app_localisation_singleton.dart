import 'package:trendo/src/localizations/app_localizations.dart';

final class AppLocalisationSingleton {
  const AppLocalisationSingleton._();

  static AppLocalizations? l10n;
  static void init() {
    AppLocalizations.delegate.load(AppLocalizations.supportedLocales.first).then((localisation) => AppLocalisationSingleton.l10n = localisation);
  }
}
