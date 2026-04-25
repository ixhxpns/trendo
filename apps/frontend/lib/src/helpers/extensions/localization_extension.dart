import 'package:flutter/material.dart';
import 'package:trendo/src/localizations/app_localizations.dart';

extension LocalizationExtension on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this)!;
}