import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class AppSliderTheme {
  const AppSliderTheme._();

  static final SliderThemeData lightSliderTheme = SliderThemeData(
    activeTrackColor: AppColors.night,
    inactiveTrackColor: AppColors.flashWhite,
    thumbColor: AppColors.night,
    secondaryActiveTrackColor:AppColors.night

  );

  static final SliderThemeData darkSliderTheme = SliderThemeData(
    activeTrackColor:  AppColors.blue ,
    secondaryActiveTrackColor:AppColors.blue,
    activeTickMarkColor: AppColors.blue,
    thumbColor: AppColors.blue,


    inactiveTrackColor:AppColors.dark2400,
  );
}
