import 'package:equatable/equatable.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_brand_category_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';
import 'package:trendo/src/enums/general_status_enum.dart';

class PreferencesState extends Equatable {
  const PreferencesState(
      {this.eyeColors = const [],
      this.skinColors = const [],
      this.hairColors = const [],
      this.colors = const [],
      this.patterns = const [],
      this.clothingStyles = const [],
      this.childThemes = const [],
      this.aesthetics = const [],
      this.brandCategories = const [],
      this.updatingStatus = GeneralStatus.initial});

  final List<ProfilePreferencesEntity> eyeColors;
  final List<ProfilePreferencesEntity> skinColors;
  final List<ProfilePreferencesEntity> hairColors;
  final List<ProfilePreferencesEntity> colors;
  final List<ProfilePreferencesEntity> patterns;
  final List<ProfilePreferencesEntity> clothingStyles;
  final List<ProfilePreferencesEntity> childThemes;
  final List<ProfilePreferencesEntity> aesthetics;
  final List<BrandCategoryProfilePreferencesEntity> brandCategories;
  final GeneralStatus updatingStatus;

  PreferencesState copyWith({
    List<ProfilePreferencesEntity>? eyeColors,
    List<ProfilePreferencesEntity>? skinColors,
    List<ProfilePreferencesEntity>? hairColors,
    List<ProfilePreferencesEntity>? colors,
    List<ProfilePreferencesEntity>? patterns,
    List<ProfilePreferencesEntity>? clothingStyles,
    List<ProfilePreferencesEntity>? childThemes,
    List<ProfilePreferencesEntity>? aesthetics,
    List<BrandCategoryProfilePreferencesEntity>? brandCategories,
    GeneralStatus? updatingStatus,
  }) {
    return PreferencesState(
      eyeColors: eyeColors ?? this.eyeColors,
      skinColors: skinColors ?? this.skinColors,
      hairColors: hairColors ?? this.hairColors,
      colors: colors ?? this.colors,
      patterns: patterns ?? this.patterns,
      clothingStyles: clothingStyles ?? this.clothingStyles,
      childThemes: childThemes ?? this.childThemes,
      aesthetics: aesthetics ?? this.aesthetics,
      brandCategories: brandCategories ?? this.brandCategories,
      updatingStatus: updatingStatus ?? this.updatingStatus,
    );
  }

  @override
  List<Object?> get props => [
        eyeColors,
        skinColors,
        hairColors,
        colors,
        patterns,
        clothingStyles,
        childThemes,
        aesthetics,
        brandCategories,
        updatingStatus,
      ];
}
