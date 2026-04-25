import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/text_theme.dart';

final class AppChipTheme {
  const AppChipTheme._();

  static final ChipThemeData lightChipTheme = ChipThemeData(
    backgroundColor: Colors.transparent,
    elevation: 0,
    labelStyle: CustomTextTheme.chipLabelTextStyle,
    secondaryLabelStyle: CustomTextTheme.chipLabelTextStyle,
    selectedColor: AppColors.jet,
    selectedShadowColor: AppColors.jet,
    labelPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    padding: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    side: BorderSide.none,
    showCheckmark: false,
  );

  static final ChipThemeData darkChipTheme = ChipThemeData(
    backgroundColor: Colors.transparent,
    elevation: 0,
    labelStyle: CustomTextTheme.darkChipLabelTextStyle,
    secondaryLabelStyle: CustomTextTheme.darkChipLabelTextStyle,
    selectedColor: AppColors.white,
    selectedShadowColor: AppColors.white,
    labelPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    padding: EdgeInsets.zero,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    side: BorderSide.none,
    showCheckmark: false,
  );
}
