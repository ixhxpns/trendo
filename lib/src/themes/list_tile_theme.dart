import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class AppListTileTheme {
  const AppListTileTheme._();

  static final ListTileThemeData lightListTileThemeData = ListTileThemeData(
    tileColor: AppColors.seaSalt,
  );

  static final ListTileThemeData darkListTileThemeData = ListTileThemeData(
    tileColor: AppColors.dark2400,
  );
}
