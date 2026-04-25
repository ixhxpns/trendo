import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class AppIconTheme {
  const AppIconTheme._();

  static final IconThemeData lightIconTheme = IconThemeData(color: AppColors.night);

  static final IconThemeData darkIconTheme = IconThemeData(color: AppColors.white);
}

final class IconColorsThemeExtension extends ThemeExtension<IconColorsThemeExtension> {
  final Color? darkBlueLightNull;
  final Color? darkBlueLightJet;
  final Color? darkWhiteLightNull;
  final Color? darkBlue300LightNull;
  final Color? darkBlue300LightOnyx;
  final Color? darkBlue400LightWhite;
  final Color? dark2500LightWhite;
  final Color? darkBlue300LightSilver;
  final Color? darkWhiteLightJet;
  final Color? darkWhiteLightGrey;
  final Color? darkJetLightWhite;
  final Color? darkWhiteLightNight;
  final Color? darkLight500LightJet;
  final Color? darkBlueLightOnyx;
  final Color? dark2300LightWhite;
  final Color? dark2400LightPastel;
  final Color? dark2300LightPastel;
  final Color? dark2300LightSalt;

  const IconColorsThemeExtension({
    required this.darkBlueLightNull,
    required this.darkBlueLightJet,
    required this.darkWhiteLightNull,
    required this.darkBlue300LightNull,
    required this.darkBlue300LightOnyx,
    required this.darkBlue400LightWhite,
    required this.dark2500LightWhite,
    required this.darkBlue300LightSilver,
    required this.darkWhiteLightJet,
    required this.darkWhiteLightGrey,
    required this.darkJetLightWhite,
    required this.darkWhiteLightNight,
    required this.darkLight500LightJet,
    required this.darkBlueLightOnyx,
    required this.dark2300LightWhite,
    required this.dark2400LightPastel,
    required this.dark2300LightPastel,
    required this.dark2300LightSalt,
  });

  @override
  IconColorsThemeExtension copyWith({
    Color? darkBlueLightNull,
    Color? darkBlueLightJet,
    Color? darkWhiteLightNull,
    Color? darkBlue300LightNull,
    Color? darkBlue300LightOnyx,
    Color? darkBlue400LightWhite,
    Color? dark2500LightWhite,
    Color? darkBlue300LightSilver,
    Color? darkWhiteLightJet,
    Color? darkWhiteLightGrey,
    Color? darkJetLightWhite,
    Color? darkWhiteLightNight,
    Color? darkLight500LightJet,
    Color? darkBlueLightOnyx,
    Color? dark2300LightWhite,
    Color? dark2400LightPastel,
    Color? dark2300LightPastel,
    Color? dark2300LightSalt,
  }) {
    return IconColorsThemeExtension(
      darkBlueLightNull: darkBlueLightNull ?? this.darkBlueLightNull,
      darkBlueLightJet: darkBlueLightJet ?? this.darkBlueLightJet,
      darkBlue300LightNull: darkBlue300LightNull ?? this.darkBlue300LightNull,
      darkWhiteLightNull: darkWhiteLightNull ?? this.darkWhiteLightNull,
      darkBlue300LightOnyx: darkBlue300LightOnyx ?? this.darkBlue300LightOnyx,
      darkBlue400LightWhite: darkBlue400LightWhite ?? this.darkBlue400LightWhite,
      dark2500LightWhite: dark2500LightWhite ?? this.dark2500LightWhite,
      darkBlue300LightSilver: darkBlue300LightSilver ?? this.darkBlue300LightSilver,
      darkWhiteLightJet: darkWhiteLightJet ?? this.darkWhiteLightJet,
      darkWhiteLightGrey: darkWhiteLightGrey ?? this.darkWhiteLightGrey,
      darkJetLightWhite: darkJetLightWhite ?? this.darkJetLightWhite,
      darkWhiteLightNight: darkWhiteLightNight ?? this.darkWhiteLightNight,
      darkLight500LightJet: darkLight500LightJet ?? this.darkLight500LightJet,
      darkBlueLightOnyx: darkBlueLightOnyx ?? this.darkBlueLightOnyx,
      dark2300LightWhite: dark2300LightWhite ?? this.dark2300LightWhite,
      dark2400LightPastel: dark2400LightPastel ?? this.dark2400LightPastel,
      dark2300LightPastel: dark2300LightPastel ?? this.dark2300LightPastel,
      dark2300LightSalt: dark2300LightSalt ?? this.dark2300LightSalt,
    );
  }

  @override
  IconColorsThemeExtension lerp(ThemeExtension<IconColorsThemeExtension>? other, double t) {
    if (other is! IconColorsThemeExtension) return this;

    return IconColorsThemeExtension(
      darkBlueLightNull: Color.lerp(darkBlueLightNull, other.darkBlueLightNull, t)!,
      darkBlueLightJet: Color.lerp(darkBlueLightJet, other.darkBlueLightJet, t)!,
      darkWhiteLightNull: Color.lerp(darkWhiteLightNull, other.darkWhiteLightNull, t)!,
      darkBlue300LightOnyx: Color.lerp(darkBlue300LightOnyx, other.darkBlue300LightOnyx, t)!,
      darkBlue300LightNull: Color.lerp(darkBlue300LightNull, other.darkBlue300LightNull, t)!,
      darkBlue400LightWhite: Color.lerp(darkBlue400LightWhite, other.darkBlue400LightWhite, t)!,
      dark2500LightWhite: Color.lerp(dark2500LightWhite, other.dark2500LightWhite, t)!,
      darkBlue300LightSilver: Color.lerp(darkBlue300LightSilver, other.darkBlue300LightSilver, t)!,
      darkWhiteLightJet: Color.lerp(darkWhiteLightJet, other.darkWhiteLightJet, t)!,
      darkWhiteLightGrey: Color.lerp(darkWhiteLightGrey, other.darkWhiteLightGrey, t)!,
      darkJetLightWhite: Color.lerp(darkJetLightWhite, other.darkJetLightWhite, t)!,
      darkWhiteLightNight: Color.lerp(darkWhiteLightNight, other.darkWhiteLightNight, t)!,
      darkLight500LightJet: Color.lerp(darkLight500LightJet, other.darkLight500LightJet, t)!,
      darkBlueLightOnyx: Color.lerp(darkBlueLightOnyx, other.darkBlueLightOnyx, t)!,
      dark2300LightWhite: Color.lerp(dark2300LightWhite, other.dark2300LightWhite, t)!,
      dark2400LightPastel: Color.lerp(dark2400LightPastel, other.dark2400LightPastel, t)!,
      dark2300LightPastel: Color.lerp(dark2300LightPastel, other.dark2300LightPastel, t)!,
      dark2300LightSalt: Color.lerp(dark2300LightSalt, other.dark2300LightSalt, t)!,
    );
  }

  static const IconColorsThemeExtension light = IconColorsThemeExtension(
    darkBlueLightNull: null,
    darkBlueLightJet: AppColors.jet,
    darkWhiteLightNull: null,
    darkBlue300LightNull: null,
    darkBlue300LightOnyx: AppColors.onyx,
    darkBlue400LightWhite: AppColors.flashWhite,
    dark2500LightWhite: AppColors.white,
    darkBlue300LightSilver: AppColors.silver,
    darkWhiteLightJet: AppColors.jet,
    darkWhiteLightGrey: AppColors.gray,
    darkJetLightWhite: AppColors.white,
    darkWhiteLightNight: AppColors.night,
    darkLight500LightJet: AppColors.jet,
    darkBlueLightOnyx: AppColors.onyx,
    dark2300LightWhite: AppColors.flashWhite,
    dark2400LightPastel: AppColors.pastelBlue,
    dark2300LightPastel: AppColors.pastelBlue,
    dark2300LightSalt: AppColors.seaSalt,
  );

  static const IconColorsThemeExtension dark = IconColorsThemeExtension(
    darkBlueLightNull: AppColors.lightBlueDarkTheme,
    darkBlueLightJet: AppColors.lightBlueDarkTheme,
    darkWhiteLightNull: AppColors.white,
    darkBlue300LightNull: AppColors.lightBlue300,
    darkBlue300LightOnyx: AppColors.lightBlue300,
    darkBlue400LightWhite: AppColors.darkBlue400,
    dark2500LightWhite: AppColors.dark2500,
    darkBlue300LightSilver: AppColors.lightBlue300,
    darkWhiteLightJet: AppColors.white,
    darkWhiteLightGrey: AppColors.white,
    darkJetLightWhite: AppColors.jet,
    darkWhiteLightNight: AppColors.white,
    darkLight500LightJet: AppColors.light500,
    darkBlueLightOnyx: AppColors.lightBlueDarkTheme,
    dark2300LightWhite: AppColors.dark2300,
    dark2400LightPastel: AppColors.dark2400,
    dark2300LightPastel: AppColors.dark2300,
    dark2300LightSalt: AppColors.dark2400,
  );
}
