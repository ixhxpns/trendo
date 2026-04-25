import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';

@immutable
class CustomTextThemeExtension extends ThemeExtension<CustomTextThemeExtension> {
  final TextStyle appBarTitleStyle;
  final TextStyle bottomNavigationBarTextStyle;
  final TextStyle privacyPolicyTextStyle;
  final TextStyle mainInputLabelStyle;
  final TextStyle mainInputTextStyle;
  final TextStyle defaultButtonTextStyle;
  final TextStyle dialogActionButtonTextStyle;
  final TextStyle profilePreferencesTitleStyle;
  final TextStyle chipLabelTextStyle;
  final TextStyle toastTitleStyle;
  final TextStyle toastMessageStyle;
  final TextStyle bottomSheetTitleStyle;
  final TextStyle bottomSheetDescriptionStyle;
  final TextStyle defaultLabelStyle;
  final TextStyle gridSelectorLabelStyle;
  final TextStyle profileInsightsSectionTitleStyle;
  final TextStyle aiStylistFeedbackSectionTitle;
  final TextStyle aiStylistHeader;
  final TextStyle aiStylistDescription;
  final TextStyle aiStylistItemName;
  final TextStyle insightsSubHeader;
  final TextStyle whiteText;
  final TextStyle aiStylistItemHeader;
  final TextStyle aiStylistInfoHeader;
  final TextStyle aiStylistInfoDescription;
  final TextStyle subscriptionPointHeader;
  final TextStyle subscriptionPointDescription;
  final TextStyle subscriptionScreenHeader;
  final TextStyle subscriptionScreenDescription;
  final TextStyle subscriptionPointTitle;
  final TextStyle subscriptionPrice;
  final TextStyle cancelReason;
  final TextStyle errorTextStyle;
  final TextStyle subtitle;
  final TextStyle labelSubtitle;
  final TextStyle label;
  final TextStyle middleTitle;
  final TextStyle defaultLabel;
  final TextStyle smallTitle;
  final TextStyle cardTitle;
  final TextStyle grayText;
  final TextStyle hintSearch;
  final TextStyle smallText;
  final TextStyle dateStyle;

  const CustomTextThemeExtension({
    required this.appBarTitleStyle,
    required this.bottomNavigationBarTextStyle,
    required this.privacyPolicyTextStyle,
    required this.mainInputLabelStyle,
    required this.mainInputTextStyle,
    required this.defaultButtonTextStyle,
    required this.dialogActionButtonTextStyle,
    required this.profilePreferencesTitleStyle,
    required this.chipLabelTextStyle,
    required this.toastTitleStyle,
    required this.toastMessageStyle,
    required this.bottomSheetTitleStyle,
    required this.bottomSheetDescriptionStyle,
    required this.defaultLabelStyle,
    required this.gridSelectorLabelStyle,
    required this.profileInsightsSectionTitleStyle,
    required this.aiStylistFeedbackSectionTitle,
    required this.aiStylistHeader,
    required this.aiStylistDescription,
    required this.aiStylistItemName,
    required this.insightsSubHeader,
    required this.whiteText,
    required this.aiStylistItemHeader,
    required this.aiStylistInfoHeader,
    required this.aiStylistInfoDescription,
    required this.subscriptionPointHeader,
    required this.subscriptionPointDescription,
    required this.subscriptionScreenHeader,
    required this.subscriptionScreenDescription,
    required this.subscriptionPointTitle,
    required this.subscriptionPrice,
    required this.cancelReason,
    required this.errorTextStyle,
    required this.subtitle,
    required this.labelSubtitle,
    required this.label,
    required this.middleTitle,
    required this.defaultLabel,
    required this.smallTitle,
    required this.cardTitle,
    required this.grayText,
    required this.hintSearch,
    required this.smallText,
    required this.dateStyle,
  });

  @override
  CustomTextThemeExtension copyWith({
    TextStyle? appBarTitleStyle,
    TextStyle? bottomNavigationBarTextStyle,
    TextStyle? privacyPolicyTextStyle,
    TextStyle? mainInputLabelStyle,
    TextStyle? mainInputTextStyle,
    TextStyle? defaultButtonTextStyle,
    TextStyle? dialogActionButtonTextStyle,
    TextStyle? profilePreferencesTitleStyle,
    TextStyle? chipLabelTextStyle,
    TextStyle? toastTitleStyle,
    TextStyle? toastMessageStyle,
    TextStyle? bottomSheetTitleStyle,
    TextStyle? bottomSheetDescriptionStyle,
    TextStyle? defaultLabelStyle,
    TextStyle? gridSelectorLabelStyle,
    TextStyle? profileInsightsSectionTitleStyle,
    TextStyle? aiStylistFeedbackSectionTitle,
    TextStyle? aiStylistHeader,
    TextStyle? aiStylistDescription,
    TextStyle? aiStylistItemName,
    TextStyle? insightsSubHeader,
    TextStyle? whiteText,
    TextStyle? aiStylistItemHeader,
    TextStyle? aiStylistInfoHeader,
    TextStyle? aiStylistInfoDescription,
    TextStyle? subscriptionPointHeader,
    TextStyle? subscriptionPointDescription,
    TextStyle? subscriptionScreenHeader,
    TextStyle? subscriptionScreenDescription,
    TextStyle? subscriptionPointTitle,
    TextStyle? subscriptionPrice,
    TextStyle? cancelReason,
    TextStyle? errorTextStyle,
    TextStyle? subtitle,
    TextStyle? labelSubtitle,
    TextStyle? label,
    TextStyle? middleTitle,
    TextStyle? defaultLabel,
    TextStyle? smallTitle,
    TextStyle? cardTitle,
    TextStyle? grayText,
    TextStyle? hintSearch,
    TextStyle? smallText,
    TextStyle? dateStyle,
  }) {
    return CustomTextThemeExtension(
      appBarTitleStyle: appBarTitleStyle ?? this.appBarTitleStyle,
      bottomNavigationBarTextStyle: bottomNavigationBarTextStyle ?? this.bottomNavigationBarTextStyle,
      privacyPolicyTextStyle: privacyPolicyTextStyle ?? this.privacyPolicyTextStyle,
      mainInputLabelStyle: mainInputLabelStyle ?? this.mainInputLabelStyle,
      mainInputTextStyle: mainInputTextStyle ?? this.mainInputTextStyle,
      defaultButtonTextStyle: defaultButtonTextStyle ?? this.defaultButtonTextStyle,
      dialogActionButtonTextStyle: dialogActionButtonTextStyle ?? this.dialogActionButtonTextStyle,
      profilePreferencesTitleStyle: profilePreferencesTitleStyle ?? this.profilePreferencesTitleStyle,
      chipLabelTextStyle: chipLabelTextStyle ?? this.chipLabelTextStyle,
      toastTitleStyle: toastTitleStyle ?? this.toastTitleStyle,
      toastMessageStyle: toastMessageStyle ?? this.toastMessageStyle,
      bottomSheetTitleStyle: bottomSheetTitleStyle ?? this.bottomSheetTitleStyle,
      bottomSheetDescriptionStyle: bottomSheetDescriptionStyle ?? this.bottomSheetDescriptionStyle,
      defaultLabelStyle: defaultLabelStyle ?? this.defaultLabelStyle,
      gridSelectorLabelStyle: gridSelectorLabelStyle ?? this.gridSelectorLabelStyle,
      profileInsightsSectionTitleStyle: profileInsightsSectionTitleStyle ?? this.profileInsightsSectionTitleStyle,
      aiStylistFeedbackSectionTitle: aiStylistFeedbackSectionTitle ?? this.aiStylistFeedbackSectionTitle,
      aiStylistHeader: aiStylistHeader ?? this.aiStylistHeader,
      aiStylistDescription: aiStylistDescription ?? this.aiStylistDescription,
      aiStylistItemName: aiStylistItemName ?? this.aiStylistItemName,
      insightsSubHeader: insightsSubHeader ?? this.insightsSubHeader,
      whiteText: whiteText ?? this.whiteText,
      aiStylistItemHeader: aiStylistItemHeader ?? this.aiStylistItemHeader,
      aiStylistInfoHeader: aiStylistInfoHeader ?? this.aiStylistInfoHeader,
      aiStylistInfoDescription: aiStylistInfoDescription ?? this.aiStylistInfoDescription,
      subscriptionPointHeader: subscriptionPointHeader ?? this.subscriptionPointHeader,
      subscriptionPointDescription: subscriptionPointDescription ?? this.subscriptionPointDescription,
      subscriptionScreenHeader: subscriptionScreenHeader ?? this.subscriptionScreenHeader,
      subscriptionScreenDescription: subscriptionScreenDescription ?? this.subscriptionScreenDescription,
      subscriptionPointTitle: subscriptionPointTitle ?? this.subscriptionPointTitle,
      subscriptionPrice: subscriptionPrice ?? this.subscriptionPrice,
      cancelReason: cancelReason ?? this.cancelReason,
      errorTextStyle: errorTextStyle ?? this.errorTextStyle,
      subtitle: subtitle ?? this.subtitle,
      labelSubtitle: labelSubtitle ?? this.labelSubtitle,
      label: label ?? this.label,
      middleTitle: middleTitle ?? this.middleTitle,
      defaultLabel: defaultLabel ?? this.defaultLabel,
      smallTitle: smallTitle ?? this.smallTitle,
      cardTitle: cardTitle ?? this.cardTitle,
      grayText: grayText ?? this.grayText,
      hintSearch: hintSearch ?? this.hintSearch,
      smallText: smallText ?? this.smallText,
      dateStyle: dateStyle ?? this.dateStyle,
    );
  }

  @override
  CustomTextThemeExtension lerp(ThemeExtension<CustomTextThemeExtension>? other, double t) {
    if (other is! CustomTextThemeExtension) return this;

    return CustomTextThemeExtension(
      appBarTitleStyle: TextStyle.lerp(appBarTitleStyle, other.appBarTitleStyle, t)!,
      bottomNavigationBarTextStyle: TextStyle.lerp(bottomNavigationBarTextStyle, other.bottomNavigationBarTextStyle, t)!,
      privacyPolicyTextStyle: TextStyle.lerp(privacyPolicyTextStyle, other.privacyPolicyTextStyle, t)!,
      mainInputLabelStyle: TextStyle.lerp(mainInputLabelStyle, other.mainInputLabelStyle, t)!,
      mainInputTextStyle: TextStyle.lerp(mainInputTextStyle, other.mainInputTextStyle, t)!,
      defaultButtonTextStyle: TextStyle.lerp(defaultButtonTextStyle, other.defaultButtonTextStyle, t)!,
      dialogActionButtonTextStyle: TextStyle.lerp(dialogActionButtonTextStyle, other.dialogActionButtonTextStyle, t)!,
      profilePreferencesTitleStyle: TextStyle.lerp(profilePreferencesTitleStyle, other.profilePreferencesTitleStyle, t)!,
      chipLabelTextStyle: TextStyle.lerp(chipLabelTextStyle, other.chipLabelTextStyle, t)!,
      toastTitleStyle: TextStyle.lerp(toastTitleStyle, other.toastTitleStyle, t)!,
      toastMessageStyle: TextStyle.lerp(toastMessageStyle, other.toastMessageStyle, t)!,
      bottomSheetTitleStyle: TextStyle.lerp(bottomSheetTitleStyle, other.bottomSheetTitleStyle, t)!,
      bottomSheetDescriptionStyle: TextStyle.lerp(bottomSheetDescriptionStyle, other.bottomSheetDescriptionStyle, t)!,
      defaultLabelStyle: TextStyle.lerp(defaultLabelStyle, other.defaultLabelStyle, t)!,
      gridSelectorLabelStyle: TextStyle.lerp(gridSelectorLabelStyle, other.gridSelectorLabelStyle, t)!,
      profileInsightsSectionTitleStyle: TextStyle.lerp(profileInsightsSectionTitleStyle, other.profileInsightsSectionTitleStyle, t)!,
      aiStylistFeedbackSectionTitle: TextStyle.lerp(aiStylistFeedbackSectionTitle, other.aiStylistFeedbackSectionTitle, t)!,
      aiStylistHeader: TextStyle.lerp(aiStylistHeader, other.aiStylistHeader, t)!,
      aiStylistDescription: TextStyle.lerp(aiStylistDescription, other.aiStylistDescription, t)!,
      aiStylistItemName: TextStyle.lerp(aiStylistItemName, other.aiStylistItemName, t)!,
      insightsSubHeader: TextStyle.lerp(insightsSubHeader, other.insightsSubHeader, t)!,
      whiteText: TextStyle.lerp(whiteText, other.whiteText, t)!,
      aiStylistItemHeader: TextStyle.lerp(aiStylistItemHeader, other.aiStylistItemHeader, t)!,
      aiStylistInfoHeader: TextStyle.lerp(aiStylistInfoHeader, other.aiStylistInfoHeader, t)!,
      aiStylistInfoDescription: TextStyle.lerp(aiStylistInfoDescription, other.aiStylistInfoDescription, t)!,
      subscriptionPointHeader: TextStyle.lerp(subscriptionPointHeader, other.subscriptionPointHeader, t)!,
      subscriptionPointDescription: TextStyle.lerp(subscriptionPointDescription, other.subscriptionPointDescription, t)!,
      subscriptionScreenHeader: TextStyle.lerp(subscriptionScreenHeader, other.subscriptionScreenHeader, t)!,
      subscriptionScreenDescription: TextStyle.lerp(subscriptionScreenDescription, other.subscriptionScreenDescription, t)!,
      subscriptionPointTitle: TextStyle.lerp(subscriptionPointTitle, other.subscriptionPointTitle, t)!,
      subscriptionPrice: TextStyle.lerp(subscriptionPrice, other.subscriptionPrice, t)!,
      cancelReason: TextStyle.lerp(cancelReason, other.cancelReason, t)!,
      errorTextStyle: TextStyle.lerp(errorTextStyle, other.errorTextStyle, t)!,
      subtitle: TextStyle.lerp(subtitle, other.subtitle, t)!,
      labelSubtitle: TextStyle.lerp(labelSubtitle, other.labelSubtitle, t)!,
      label: TextStyle.lerp(label, other.label, t)!,
      middleTitle: TextStyle.lerp(middleTitle, other.middleTitle, t)!,
      defaultLabel: TextStyle.lerp(defaultLabel, other.defaultLabel, t)!,
      smallTitle: TextStyle.lerp(smallTitle, other.smallTitle, t)!,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t)!,
      grayText: TextStyle.lerp(grayText, other.grayText, t)!,
      hintSearch: TextStyle.lerp(hintSearch, other.hintSearch, t)!,
      smallText: TextStyle.lerp(smallText, other.smallText, t)!,
      dateStyle: TextStyle.lerp(dateStyle, other.dateStyle, t)!,
    );
  }

  static const CustomTextThemeExtension light = CustomTextThemeExtension(
    appBarTitleStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.jet),
    bottomNavigationBarTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.gray),
    privacyPolicyTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.night),
    mainInputLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.jet),
    mainInputTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.night),
    defaultButtonTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    dialogActionButtonTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.blue),
    profilePreferencesTitleStyle: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.night),
    chipLabelTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.silver),
    toastTitleStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.night),
    toastMessageStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.onyx),
    bottomSheetTitleStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.night),
    bottomSheetDescriptionStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.onyx),
    defaultLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.night),
    gridSelectorLabelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.night),
    profileInsightsSectionTitleStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.night),
    aiStylistFeedbackSectionTitle: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.night),
    aiStylistHeader: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.night),
    aiStylistDescription: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.onyx),
    aiStylistItemName: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.night),
    insightsSubHeader: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.jet),
    whiteText: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.seaSalt),
    aiStylistItemHeader: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.jet),
    aiStylistInfoHeader: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.jet),
    aiStylistInfoDescription: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.jet),
    subscriptionPointHeader: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.night),
    subscriptionPointDescription: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.night),
    subscriptionScreenHeader: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.night),
    subscriptionScreenDescription: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.jet),
    subscriptionPointTitle: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.night),
    subscriptionPrice: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.night),
    cancelReason: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.night),
    errorTextStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.amaranth),
    subtitle: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.onyx),
    labelSubtitle: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.jet),
    label: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.night),
    middleTitle: TextStyle(fontSize: 24, fontWeight: FontWeight.w400, color: AppColors.onyx),
    defaultLabel: TextStyle(fontWeight: FontWeight.w400, color: AppColors.onyx),
    smallTitle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.jet),
    cardTitle: TextStyle(
      fontWeight: FontWeight.w500,
      fontSize: 16,
      color: AppColors.jet,
    ),
    grayText: TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 16,
      color: AppColors.gray,
    ),
    hintSearch: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: AppColors.gray,
    ),
    smallText: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.night),
    dateStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.silver),
  );

  static const CustomTextThemeExtension dark = CustomTextThemeExtension(
    appBarTitleStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.white),
    bottomNavigationBarTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.lightBlue300),
    privacyPolicyTextStyle: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.white),
    mainInputLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.white),
    mainInputTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.white),
    defaultButtonTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.white),
    dialogActionButtonTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.white),
    profilePreferencesTitleStyle: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.white),
    chipLabelTextStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.lightBlue300),
    toastTitleStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.white),
    toastMessageStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.white),
    bottomSheetTitleStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.white),
    bottomSheetDescriptionStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: AppColors.white),
    defaultLabelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.white),
    gridSelectorLabelStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.white),
    profileInsightsSectionTitleStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.white),
    aiStylistFeedbackSectionTitle: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.white),
    aiStylistHeader: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.light500),
    aiStylistDescription: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.blueGray),
    aiStylistItemName: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.white),
    insightsSubHeader: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.light500),
    whiteText: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.white),
    aiStylistItemHeader: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.white),
    aiStylistInfoHeader: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.lightBlueDarkTheme),
    aiStylistInfoDescription: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.lightBlueDarkTheme),
    subscriptionPointHeader: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.white),
    subscriptionPointDescription: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.white),
    subscriptionScreenHeader: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.white),
    subscriptionScreenDescription: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.white),
    subscriptionPointTitle: TextStyle(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.white),
    subscriptionPrice: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.white),
    cancelReason: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.white),
    errorTextStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.redDM500),
    subtitle: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.white),
    labelSubtitle: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.white),
    label: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.white),
    middleTitle: TextStyle(fontSize: 24, fontWeight: FontWeight.w400, color: AppColors.white),
    defaultLabel: TextStyle(fontWeight: FontWeight.w400, color: AppColors.white),
    smallTitle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.white),
    cardTitle: TextStyle(
      fontWeight: FontWeight.w500,
      fontSize: 16,
      color: AppColors.white,
    ),
    grayText: TextStyle(
      fontWeight: FontWeight.w400,
      fontSize: 16,
      color: AppColors.lightBlueDarkTheme,
    ),
    hintSearch: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.lightBlue300),
    smallText: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.white),
    dateStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.blueGray),
  );
}
