import 'package:flutter/material.dart';
import 'package:trendo/src/themes/app_bar_theme.dart';
import 'package:trendo/src/themes/bottom_navigation_bar_theme.dart';
import 'package:trendo/src/themes/button_theme.dart';
import 'package:trendo/src/themes/chip_theme.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/form_theme.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/list_tile_theme.dart';
import 'package:trendo/src/themes/slider_theme.dart';
import 'package:trendo/src/themes/tab_bar_theme.dart';
import 'package:trendo/src/themes/text_theme.dart';
import 'color_variables.dart';

final class CustomAppTheme {
  const CustomAppTheme._();

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.blue, brightness: Brightness.light),
    canvasColor: Colors.transparent,
    appBarTheme: CustomAppBarTheme.light,
    navigationBarTheme: AppBottomNavigationBarTheme.light,
    scaffoldBackgroundColor: AppColors.white,
    filledButtonTheme: CustomButtonTheme.lightFilledTheme,
    textButtonTheme: CustomButtonTheme.lightTextTheme,
    outlinedButtonTheme: CustomButtonTheme.lightOutlinedTheme,
    elevatedButtonTheme: CustomButtonTheme.defaultElevatedTheme,
    inputDecorationTheme: CustomFormTheme.lightInputTheme,
    checkboxTheme: CustomFormTheme.lightCheckBoxTheme,
    radioTheme: CustomFormTheme.lightRadioTheme,
    chipTheme: AppChipTheme.lightChipTheme,
    textTheme: CustomTextTheme.defaultTextTheme,
    tabBarTheme: AppTabBarTheme.lightMainTabBarTheme,
    extensions: [CustomTextThemeExtension.light, IconColorsThemeExtension.light],
    iconTheme: AppIconTheme.lightIconTheme,
    listTileTheme: AppListTileTheme.lightListTileThemeData,
    sliderTheme: AppSliderTheme.lightSliderTheme,
  );

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    fontFamily: 'Inter',
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.blue, brightness: Brightness.dark),
    canvasColor: Colors.transparent,
    appBarTheme: CustomAppBarTheme.dark,
    navigationBarTheme: AppBottomNavigationBarTheme.dark,
    scaffoldBackgroundColor: AppColors.dark2500,
    filledButtonTheme: CustomButtonTheme.darkFilledTheme,
    textButtonTheme: CustomButtonTheme.darkTextTheme,
    outlinedButtonTheme: CustomButtonTheme.darkOutlinedTheme,
    elevatedButtonTheme: CustomButtonTheme.defaultElevatedTheme,
    inputDecorationTheme: CustomFormTheme.darkInputTheme,
    checkboxTheme: CustomFormTheme.darkCheckBoxTheme,
    radioTheme: CustomFormTheme.darkRadioTheme,
    chipTheme: AppChipTheme.darkChipTheme,
    textTheme: CustomTextTheme.defaultTextTheme,
    tabBarTheme: AppTabBarTheme.darkMainTabBarTheme,
    extensions: [CustomTextThemeExtension.dark, IconColorsThemeExtension.dark],
    iconTheme: AppIconTheme.darkIconTheme,
    listTileTheme: AppListTileTheme.darkListTileThemeData,
    sliderTheme: AppSliderTheme.darkSliderTheme,
  );
}
