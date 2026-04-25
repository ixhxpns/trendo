import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/text_theme.dart';

final class AppBottomNavigationBarTheme {
  AppBottomNavigationBarTheme._();

  static final NavigationBarThemeData light = NavigationBarThemeData(
    backgroundColor: AppColors.white,
    indicatorColor: Colors.transparent,
    indicatorShape: CircleBorder(side: BorderSide.none),
    labelTextStyle: WidgetStateProperty.resolveWith((state) {
      if (state.contains(WidgetState.selected)) {
        return CustomTextTheme.bottomNavigationBarTextStyle.copyWith(
          color: AppColors.blue,
          fontWeight: FontWeight.w600,
        );
      }
      return CustomTextTheme.bottomNavigationBarTextStyle;
    }),
    overlayColor: WidgetStateProperty.all(Colors.transparent),
  );

  static final NavigationBarThemeData dark = NavigationBarThemeData(
    backgroundColor: AppColors.dark2400,
    indicatorColor: Colors.transparent,
    indicatorShape: CircleBorder(side: BorderSide.none),

    labelTextStyle: WidgetStateProperty.resolveWith((state) {
      if (state.contains(WidgetState.selected)) {
        return CustomTextTheme.bottomNavigationBarTextStyle.copyWith(
          color: AppColors.blue,
          fontWeight: FontWeight.w600,
        );
      }
      return  CustomTextThemeExtension.dark.bottomNavigationBarTextStyle;
    }),
    overlayColor: WidgetStateProperty.all(Colors.transparent),
  );
}
