import 'package:flutter/material.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/text_theme.dart';
import 'color_variables.dart';

final class CustomAppBarTheme {
  const CustomAppBarTheme._();

  static const AppBarTheme light = AppBarTheme(
    backgroundColor: AppColors.white,
    foregroundColor: AppColors.jet,
    surfaceTintColor: AppColors.white,
    centerTitle: true,
    titleTextStyle: CustomTextTheme.appBarTitleStyle,
    iconTheme: IconThemeData(
      size: 24,
    ),
  );

  static  AppBarTheme dark = AppBarTheme(
    backgroundColor: AppColors.dark2500,
    foregroundColor: AppColors.white,
    surfaceTintColor: AppColors.dark2500,
    centerTitle: true,
    titleTextStyle: CustomTextThemeExtension.dark.appBarTitleStyle,
    iconTheme: IconThemeData(
      size: 24,
    ),
  );
}
