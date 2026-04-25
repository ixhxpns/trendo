import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class CustomFormTheme {
  const CustomFormTheme._();

  static final InputDecorationTheme lightInputTheme = InputDecorationTheme(
    border: CustomFormTheme.lightOutlinedInputBorder,
    enabledBorder: CustomFormTheme.lightOutlinedInputBorder,
    focusedBorder: CustomFormTheme.lightOutlinedInputBorder.copyWith(borderSide: CustomFormTheme.lightOutlinedInputBorder.borderSide.copyWith(color: AppColors.gray)),
    errorBorder: CustomFormTheme.lightOutlinedInputBorder.copyWith(borderSide: CustomFormTheme.lightOutlinedInputBorder.borderSide.copyWith(color: AppColors.red)),
    disabledBorder: CustomFormTheme.lightOutlinedInputBorder,
    floatingLabelBehavior: FloatingLabelBehavior.never,
    isCollapsed: true,
    filled: true,
    fillColor: AppColors.white,
    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
    hintStyle: TextStyle(fontWeight: FontWeight.w400, color: AppColors.gray),
  );

  static final OutlineInputBorder lightOutlinedInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(
      width: 1,
      color: AppColors.flashWhite,
      style: BorderStyle.solid,
    ),
  );

  static final InputDecorationTheme darkInputTheme = InputDecorationTheme(
    border: CustomFormTheme.darkOutlinedInputBorder,
    enabledBorder: CustomFormTheme.darkOutlinedInputBorder,
    focusedBorder: CustomFormTheme.darkOutlinedInputBorder,
    errorBorder: CustomFormTheme.darkOutlinedInputBorder.copyWith(borderSide: CustomFormTheme.darkOutlinedInputBorder.borderSide.copyWith(color: AppColors.redDM500)),
    disabledBorder: CustomFormTheme.darkOutlinedInputBorder,
    floatingLabelBehavior: FloatingLabelBehavior.never,
    isCollapsed: true,
    filled: true,
    fillColor: AppColors.dark2500,
    contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
    hintStyle: TextStyle(fontWeight: FontWeight.w400, color: AppColors.blueGray400),
  );

  static final OutlineInputBorder darkOutlinedInputBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(
      width: 1,
      color: AppColors.darkBlue400,
      style: BorderStyle.solid,
    ),
  );

  static final CheckboxThemeData lightCheckBoxTheme = CheckboxThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    side: BorderSide(color: AppColors.flashWhite, width: 1, style: BorderStyle.solid),
    fillColor: WidgetStatePropertyAll(AppColors.white),
  );

  static final CheckboxThemeData darkCheckBoxTheme = CheckboxThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
    side: BorderSide(color: AppColors.flashWhite, width: 1, style: BorderStyle.solid),
    fillColor: WidgetStatePropertyAll(AppColors.night),
  );

  static final RadioThemeData lightRadioTheme = RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith((state) {
      if (state.contains(WidgetState.selected)) {
        return AppColors.night;
      }
      return AppColors.flashWhite;
    }),
  );

  static final RadioThemeData darkRadioTheme = RadioThemeData(
    fillColor: WidgetStateProperty.resolveWith((state) {
      if (state.contains(WidgetState.selected)) {
        return AppColors.white;
      }
      return AppColors.flashWhite;
    }),
  );
}
