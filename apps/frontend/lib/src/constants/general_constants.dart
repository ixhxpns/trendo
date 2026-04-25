import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class GeneralConstants {
  const GeneralConstants._();

  static const int minPasswordLength = 8;
  static const int maxClothingStyleOptionsCount = 3;
  static const int maxLifestyleOptionsCount = 3;
  static const int maxAestheticOptionsCount = 5;
  static const String defaultDateFormat = 'dd-MM-yyyy';
  static const List<Color> statisticColors = [AppColors.blue, AppColors.malibu, AppColors.amber, AppColors.vanilla, AppColors.green];
  static const String subscriptionId = 'trendo_pro';
}
