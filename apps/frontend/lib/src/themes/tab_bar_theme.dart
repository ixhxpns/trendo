import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class AppTabBarTheme {
  AppTabBarTheme._();

  static const TabBarThemeData lightMainTabBarTheme = TabBarThemeData(
    dividerHeight: 0,
    indicatorColor: AppColors.night,
    indicatorSize: TabBarIndicatorSize.tab,
    labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
    labelColor: AppColors.jet,
    unselectedLabelColor: AppColors.gray,
  );

  static const TabBarThemeData darkMainTabBarTheme = TabBarThemeData(
    dividerHeight: 0,
    indicatorColor: AppColors.light500,
    indicatorSize: TabBarIndicatorSize.tab,
    labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.light500),
    labelColor: AppColors.light500,
    unselectedLabelColor: AppColors.lightBlue300,
  );
}