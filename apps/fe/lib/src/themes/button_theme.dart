import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/text_theme.dart';

final class CustomButtonTheme {
  const CustomButtonTheme._();

  static final FilledButtonThemeData lightFilledTheme = FilledButtonThemeData(
    style: FilledButton.styleFrom(
      alignment: Alignment.center,
      backgroundColor: AppColors.jet,
      disabledBackgroundColor: AppColors.flashWhite,
      foregroundColor: AppColors.white,
      disabledForegroundColor: AppColors.silver,
      minimumSize: const Size.fromHeight(50),
      maximumSize: const Size.fromHeight(50),
      iconSize: 22,
      iconColor: AppColors.white,
      enableFeedback: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      side: BorderSide.none,
      textStyle: CustomTextTheme.defaultButtonTextStyle,
    ),
  );

  static final FilledButtonThemeData darkFilledTheme = FilledButtonThemeData(
    style: FilledButton.styleFrom(
      alignment: Alignment.center,
      backgroundColor: AppColors.blue,
      disabledBackgroundColor: AppColors.blueGray,
      foregroundColor: AppColors.light500,
      disabledForegroundColor: AppColors.silver,
      minimumSize: const Size.fromHeight(50),
      maximumSize: const Size.fromHeight(50),
      iconSize: 22,
      iconColor: AppColors.light500,
      enableFeedback: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      side: BorderSide.none,
      textStyle: CustomTextTheme.defaultButtonTextStyle,
    ),
  );

  static final TextButtonThemeData lightTextTheme = TextButtonThemeData(
    style: TextButton.styleFrom(
      alignment: Alignment.center,
      overlayColor: Colors.transparent,
      foregroundColor: AppColors.night,
      disabledForegroundColor: AppColors.silver,
      padding: EdgeInsets.zero,
      enableFeedback: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: CustomTextTheme.defaultButtonTextStyle,
    ),
  );

  static final TextButtonThemeData darkTextTheme = TextButtonThemeData(
    style: TextButton.styleFrom(
      alignment: Alignment.center,
      overlayColor: Colors.transparent,
      foregroundColor: AppColors.white,
      disabledForegroundColor: AppColors.gray,
      padding: EdgeInsets.zero,
      enableFeedback: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      textStyle: CustomTextTheme.defaultButtonTextStyle,
    ),
  );

  static final OutlinedButtonThemeData lightOutlinedTheme = OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      alignment: Alignment.center,
      overlayColor: Colors.transparent,
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.night,
      disabledForegroundColor: AppColors.silver,
      minimumSize: const Size.fromHeight(50),
      maximumSize: const Size.fromHeight(50),
      iconSize: 22,
      iconColor: AppColors.night,
      padding: EdgeInsets.zero,
      enableFeedback: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      side: const BorderSide(width: 1, color: AppColors.flashWhite, style: BorderStyle.solid),
      textStyle: CustomTextTheme.defaultButtonTextStyle,
    )
  );
  static final OutlinedButtonThemeData darkOutlinedTheme = OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        alignment: Alignment.center,
        overlayColor: Colors.transparent,
        backgroundColor: AppColors.darkBlue400,
        foregroundColor: AppColors.light500,
        disabledBackgroundColor: AppColors.blueGray,
        disabledForegroundColor: AppColors.darkBlue400,
        minimumSize: const Size.fromHeight(50),
        maximumSize: const Size.fromHeight(50),
        iconSize: 22,
        iconColor: AppColors.night,
        padding: EdgeInsets.zero,
        enableFeedback: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        side: const BorderSide(width: 1, color: Colors.transparent, style: BorderStyle.solid),
        textStyle: CustomTextTheme.defaultButtonTextStyle,
      )
  );

  static final ElevatedButtonThemeData defaultElevatedTheme = ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      alignment: Alignment.center,
      backgroundColor: AppColors.white,
      foregroundColor: AppColors.night,
      disabledForegroundColor: AppColors.silver,
      minimumSize: const Size.fromHeight(50),
      maximumSize: const Size.fromHeight(50),
      iconSize: 22,
      iconColor: AppColors.night,
      padding: EdgeInsets.zero,
      enableFeedback: true,
      textStyle: CustomTextTheme.defaultButtonTextStyle,
    )
  );
}
