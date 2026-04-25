import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:trendo/src/bloc/preferences/preferences_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/interfaces/reset_state_interface.dart';
import 'package:trendo/src/domain/models/dtos/profile_update_dto.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_brand_category_entity.dart';
import 'package:trendo/src/domain/repositories/profile_preferences_repository.dart';
import 'package:trendo/src/domain/services/logger_service.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/data_source_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';

final class PreferencesCubit extends Cubit<PreferencesState> implements ResetStateInterface {
  PreferencesCubit({
    required ProfilePreferencesRepository profilePreferencesRepository,
  })  : _profilePreferencesRepository = profilePreferencesRepository,
        super(const PreferencesState());

  final ProfilePreferencesRepository _profilePreferencesRepository;
  final LoggerService _logger = LoggerService(name: 'Preferences Cubit');

  @override
  void resetState({bool clearStorage = true}) {
    if (clearStorage) {
      _profilePreferencesRepository.clearPreferencesStorage();
    }
    emit(const PreferencesState());
  }

  Future<void> getBodyColors([DataSource getFrom = DataSource.storage]) async {
    try {
      final colors = await _profilePreferencesRepository.getColorTypes(getFrom);
      emit(state.copyWith(
        eyeColors: colors.eyes,
        skinColors: colors.skin,
        hairColors: colors.hair,
      ));
    } catch (error) {
      _logger.logError(method: 'getBodyColors', message: error.toString());
    }
  }

  Future<void> getColors([DataSource getFrom = DataSource.storage]) async {
    try {
      final colors = await _profilePreferencesRepository.getFavouriteColors(getFrom);
      emit(state.copyWith(colors: colors));
    } catch (error) {
      _logger.logError(method: 'getColors', message: error.toString());
    }
  }

  Future<void> getPatterns([DataSource getFrom = DataSource.storage]) async {
    try {
      final patterns = await _profilePreferencesRepository.getColorPatterns(getFrom);
      emit(state.copyWith(patterns: patterns));
    } catch (error) {
      _logger.logError(method: 'getPatterns', message: error.toString());
    }
  }

  Future<void> getClothingStyles([DataSource getFrom = DataSource.storage]) async {
    try {
      final styles = await _profilePreferencesRepository.getClothingStyle(getFrom);
      emit(state.copyWith(clothingStyles: styles));
    } catch (error) {
      _logger.logError(method: 'getClothingStyles', message: error.toString());
    }
  }

  Future<void> getChildThemes([DataSource getFrom = DataSource.storage]) async {
    try {
      final themes = await _profilePreferencesRepository.getChildThemes(getFrom);
      emit(state.copyWith(childThemes: themes));
    } catch (error) {
      _logger.logError(method: 'getChildThemes', message: error.toString());
    }
  }

  Future<void> getAesthetics([DataSource getFrom = DataSource.storage]) async {
    try {
      final aesthetics = await _profilePreferencesRepository.getAesthetics(getFrom);
      emit(state.copyWith(aesthetics: aesthetics));
    } catch (error) {
      _logger.logError(method: 'getAesthetics', message: error.toString());
    }
  }

  Future<void> getBrandCategories([DataSource getFrom = DataSource.storage]) async {
    try {
      final brands = await _profilePreferencesRepository.getBrands(getFrom);
      final List<BrandCategoryProfilePreferencesEntity> sortedBrandsByCategory = [];
      for (var brand in brands) {
        final String categoryName = brand.category!.name;
        final int categoryIndex = sortedBrandsByCategory.indexWhere((item) => item.name == categoryName);
        if (categoryIndex != -1) {
          sortedBrandsByCategory[categoryIndex].brands.add(brand);
        } else {
          final category = BrandCategoryProfilePreferencesEntity(name: categoryName, brands: [brand]);
          sortedBrandsByCategory.add(category);
        }
      }
      emit(state.copyWith(brandCategories: sortedBrandsByCategory));
    } catch (error) {
      _logger.logError(method: 'getBrandCategories', message: error.toString());
    }
  }

  void getAllPreferences({bool getChildThemes = false}) {
    getBodyColors();
    getColors();
    getPatterns();
    getClothingStyles();
    getAesthetics(DataSource.server);
    getBrandCategories();
    if (getChildThemes) {
      this.getChildThemes();
    }
  }

  void updateProfileBodyType({required GlobalKey<FormBuilderState> profileForm, required void Function(ProfileUpdateDto dto) updateProfile}) {
    final bodyTypeField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.bodyType]!;
    if (bodyTypeField.validate()) {
      final profileDto = ProfileUpdateDto(bodyShape: bodyTypeField.value);
      updateProfile(profileDto);
    } else {
      OverlayService.showToastNotification(message: bodyTypeField.errorText!);
    }
  }

  void updateProfileColorTypes({required GlobalKey<FormBuilderState> profileForm, required void Function(ProfileUpdateDto dto) updateProfile}) {
    final eyesColorField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.eyesColor]!;
    final skinColorField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.skinColor]!;
    final hairColorField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.hairColor]!;
    if (eyesColorField.validate() && skinColorField.validate() && hairColorField.validate()) {
      final profileDto = ProfileUpdateDto(
        eyeColor: eyesColorField.value,
        skinColor: skinColorField.value,
        hairColor: hairColorField.value,
      );
      updateProfile(profileDto);
    } else {
      String errorMessage = eyesColorField.errorText ?? skinColorField.errorText ?? hairColorField.errorText ?? '';
      OverlayService.showToastNotification(message: errorMessage);
    }
  }

  void updateProfileLifestyle({required GlobalKey<FormBuilderState> profileForm, required void Function(ProfileUpdateDto dto) updateProfile}) {
    final lifestyleField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.lifestyle]!;
    if (lifestyleField.validate()) {
      final profileDto = ProfileUpdateDto(lifestyle: lifestyleField.value);
      updateProfile(profileDto);
    } else {
      OverlayService.showToastNotification(message: lifestyleField.errorText!);
    }
  }

  void updateProfileCulturalClothing({required GlobalKey<FormBuilderState> profileForm, required void Function(ProfileUpdateDto dto) updateProfile}) {
    final culturalClothingField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.culturalClothing]!;
    if (culturalClothingField.validate()) {
      final profileDto = ProfileUpdateDto(cultural: culturalClothingField.value);
      updateProfile(profileDto);
    } else {
      OverlayService.showToastNotification(message: culturalClothingField.errorText!);
    }
  }

  void updateProfileFullHeightPhoto({required GlobalKey<FormBuilderState> profileForm, required void Function(ProfileUpdateDto dto) updateProfile}) {
    final fullHeightPhotoField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.fullHeightPhoto]!;
    if (fullHeightPhotoField.validate()) {
      final profileDto = ProfileUpdateDto(fullHeightPhoto: fullHeightPhotoField.value);
      updateProfile(profileDto);
    } else {
      OverlayService.showToastNotification(message: fullHeightPhotoField.errorText!);
    }
  }

  Future<void> updateProfileColorPatterns(GlobalKey<FormBuilderState> profileForm) async {
    final colorField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.favouriteColors]!;
    final patternField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.colorPatterns]!;
    if (colorField.validate() && patternField.validate()) {
      emit(state.copyWith(updatingStatus: GeneralStatus.loading));
      try {
        await _profilePreferencesRepository.updateProfileFavouriteColors(colorField.value);
        await _profilePreferencesRepository.updateProfilePatterns(patternField.value);
        emit(state.copyWith(updatingStatus: GeneralStatus.success));
      } catch (error) {
        _logger.logError(method: 'updateProfileColorPatterns', message: error.toString());
        emit(state.copyWith(updatingStatus: GeneralStatus.error));
      }
    } else {
      String errorMessage = colorField.errorText ?? patternField.errorText ?? '';
      OverlayService.showToastNotification(message: errorMessage);
      emit(state.copyWith(updatingStatus: GeneralStatus.error));
    }
  }

  Future<void> updateProfileClothingStyles(GlobalKey<FormBuilderState> profileForm) async {
    final clothingStyleField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.clothingStyle]!;
    if (clothingStyleField.validate()) {
      emit(state.copyWith(updatingStatus: GeneralStatus.loading));
      try {
        await _profilePreferencesRepository.updateProfileClothingStyle(clothingStyleField.value);
        emit(state.copyWith(updatingStatus: GeneralStatus.success));
      } catch (error) {
        _logger.logError(method: 'updateProfileClothingStyles', message: error.toString());
        emit(state.copyWith(updatingStatus: GeneralStatus.error));
      }
    } else {
      String errorMessage = clothingStyleField.errorText ?? '';
      OverlayService.showToastNotification(message: errorMessage);
      emit(state.copyWith(updatingStatus: GeneralStatus.error));
    }
  }

  Future<void> updateChildProfileThemes(GlobalKey<FormBuilderState> profileForm) async {
    final themeField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.childTheme]!;
    if (themeField.validate()) {
      emit(state.copyWith(updatingStatus: GeneralStatus.loading));
      try {
        await _profilePreferencesRepository.updateChildProfileThemes(themeField.value);
        emit(state.copyWith(updatingStatus: GeneralStatus.success));
      } catch (error) {
        _logger.logError(method: 'updateChildProfileThemes', message: error.toString());
        emit(state.copyWith(updatingStatus: GeneralStatus.error));
      }
    } else {
      String errorMessage = themeField.errorText ?? '';
      OverlayService.showToastNotification(message: errorMessage);
      emit(state.copyWith(updatingStatus: GeneralStatus.error));
    }
  }

  Future<void> updateProfileAesthetics(GlobalKey<FormBuilderState> profileForm) async {
    final aestheticField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.aesthetic]!;
    if (aestheticField.validate()) {
      emit(state.copyWith(updatingStatus: GeneralStatus.loading));
      try {
        await _profilePreferencesRepository.updateProfileAesthetic(aestheticField.value);
        emit(state.copyWith(updatingStatus: GeneralStatus.success));
      } catch (error) {
        _logger.logError(method: 'updateProfileAesthetics', message: error.toString());
        emit(state.copyWith(updatingStatus: GeneralStatus.error));
      }
    } else {
      String errorMessage = aestheticField.errorText ?? '';
      OverlayService.showToastNotification(message: errorMessage);
      emit(state.copyWith(updatingStatus: GeneralStatus.error));
    }
  }

  Future<void> updateProfileBrands(GlobalKey<FormBuilderState> profileForm) async {
    final brandField = profileForm.currentState!.fields[ProfilePreferencesFormKeys.brands]!;
    if (brandField.validate()) {
      emit(state.copyWith(updatingStatus: GeneralStatus.loading));
      try {
        await _profilePreferencesRepository.updateProfileBrands(brandField.value);
        emit(state.copyWith(updatingStatus: GeneralStatus.success));
      } catch (error) {
        _logger.logError(method: 'updateProfileBrands', message: error.toString());
        emit(state.copyWith(updatingStatus: GeneralStatus.error));
      }
    } else {
      String errorMessage = brandField.errorText ?? '';
      OverlayService.showToastNotification(message: errorMessage);
      emit(state.copyWith(updatingStatus: GeneralStatus.error));
    }
  }
}
