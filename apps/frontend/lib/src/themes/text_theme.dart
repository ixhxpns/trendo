import 'package:flutter/material.dart';

import 'color_variables.dart';

final class CustomTextTheme {
  const CustomTextTheme._();

  static const TextTheme defaultTextTheme = TextTheme(titleMedium: CustomTextTheme.mainInputTextStyle);

  static const TextStyle appBarTitleStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.jet);
  static const TextStyle bottomNavigationBarTextStyle = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.gray);
  static const TextStyle privacyPolicyTextStyle = TextStyle(color: AppColors.night, fontSize: 12, fontWeight: FontWeight.w400);
  static const TextStyle mainInputLabelStyle = TextStyle(color: AppColors.onyx, fontSize: 14, fontWeight: FontWeight.w500);
  static const TextStyle mainInputTextStyle = TextStyle(color: AppColors.night, fontSize: 16, fontWeight: FontWeight.w400);
  static const TextStyle defaultButtonTextStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600);
  static const TextStyle dialogActionButtonTextStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.blue);
  static const TextStyle profilePreferencesTitleStyle = TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.night);
  static const TextStyle chipLabelTextStyle = TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.silver);
  static const TextStyle darkChipLabelTextStyle = TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.lightBlue300);
  static const TextStyle toastTitleStyle = TextStyle(fontWeight: FontWeight.w600, fontSize: 16, color: AppColors.night);
  static const TextStyle toastMessageStyle = TextStyle(fontWeight: FontWeight.w400, fontSize: 14, color: AppColors.onyx);
  static const TextStyle bottomSheetTitleStyle = TextStyle(fontWeight: FontWeight.w600, fontSize: 24, color: AppColors.night);
  static const TextStyle defaultLabelStyle = TextStyle(fontWeight: FontWeight.w400, fontSize: 14, color: AppColors.night);
  static const TextStyle gridSelectorLabelStyle = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.night);
  static const TextStyle profileInsightsSectionTitleStyle = TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.night);
  static const TextStyle aiStylistHeader = TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.night);
  static const TextStyle aiStylistDescription = TextStyle(fontWeight: FontWeight.w400, fontSize: 16, color: AppColors.onyx);
  static const TextStyle aiStylistItemName = TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.night);
  static const TextStyle insightsSubHeader = TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppColors.jet);
  static const TextStyle whiteText = TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.seaSalt);
  static const TextStyle aiStylistItemHeader = TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.jet);
  static const TextStyle aiStylistInfoHeader = TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.jet);
  static const TextStyle aiStylistInfoDescription = TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.jet);
  static const TextStyle subscriptionPointHeader = TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.night);
  static const TextStyle subscriptionPointDescription = TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.night);
  static const TextStyle subscriptionScreenHeader = TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.night);
  static const TextStyle subscriptionScreenDescription = TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.jet);
  static const TextStyle subscriptionPointTitle = TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.night);
  static const TextStyle subscriptionPrice = TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.gray);
  static const TextStyle cancelReason = TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.night);
}
