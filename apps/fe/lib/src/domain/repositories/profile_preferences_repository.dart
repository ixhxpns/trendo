import 'package:trendo/src/constants/storage_keys.dart';
import 'package:trendo/src/domain/api_clients/profile_preferences_api_client.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_color_type_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';
import 'package:trendo/src/domain/services/storage_service.dart';
import 'package:trendo/src/enums/api_client_tag_enum.dart';
import 'package:trendo/src/enums/data_source_enum.dart';

final class ProfilePreferencesRepository {
  ProfilePreferencesRepository({
    required ProfilePreferencesApiClient profilePreferencesApiClient,
    required AppStorageService appStorageService,
  })  : _profilePreferencesApiClient = profilePreferencesApiClient,
        _appStorageService = appStorageService;

  final ProfilePreferencesApiClient _profilePreferencesApiClient;
  final AppStorageService _appStorageService;

  void clearPreferencesStorage() {
    _appStorageService.removeData(AppStorageKeys.preferencesColorTypes);
    _appStorageService.removeData(AppStorageKeys.preferencesColors);
    _appStorageService.removeData(AppStorageKeys.preferencesClothingStyles);
    _appStorageService.removeData(AppStorageKeys.preferencesChildThemes);
    _appStorageService.removeData(AppStorageKeys.preferencesAesthetics);
    _appStorageService.removeData(AppStorageKeys.preferencesBrands);
    _appStorageService.removeData(AppStorageKeys.preferencesPatterns);
  }

  Future<ProfilePreferencesColorTypeEntity> getColorTypes([DataSource getFrom = DataSource.storage]) async {
    ProfilePreferencesColorTypeEntity? colorTypes;
    if (getFrom == DataSource.storage) {
      colorTypes = await _appStorageService.getData<ProfilePreferencesColorTypeEntity>(
        AppStorageKeys.preferencesColorTypes,
        fromJson: ProfilePreferencesColorTypeEntity.fromJson,
      );
    }
    if (colorTypes == null) {
      final result = await _profilePreferencesApiClient.getColorTypes();
      colorTypes = ProfilePreferencesColorTypeEntity.fromJson(result.body!.data);
      _appStorageService.setData(AppStorageKeys.preferencesColorTypes, colorTypes.toJson());
    }
    return colorTypes;
  }

  Future<List<ProfilePreferencesEntity>> getFavouriteColors([DataSource getFrom = DataSource.storage]) async {
    List<ProfilePreferencesEntity> colors = [];
    if (getFrom == DataSource.storage) {
      colors = await _appStorageService.getDataList<ProfilePreferencesEntity>(
        AppStorageKeys.preferencesColors,
        fromJson: ProfilePreferencesEntity.fromJson,
      );
    }
    if (colors.isEmpty) {
      final result = await _profilePreferencesApiClient.getColors();
      colors = (result.body!.data as List<dynamic>).map((color) => ProfilePreferencesEntity.fromJson(color)).toList();
      _appStorageService.setData(AppStorageKeys.preferencesColors, colors.map((color) => color.toJson()).toList());
    }
    return colors;
  }

  Future<ProfileEntity> updateProfileFavouriteColors(List<int> ids) async {
    final result = await _profilePreferencesApiClient.updateProfileColors(ids.join(','));
    return _parseProfileJson(result.body!.data);
  }

  Future<List<ProfilePreferencesEntity>> getColorPatterns([DataSource getFrom = DataSource.storage]) async {
    List<ProfilePreferencesEntity> patterns = [];
    if (getFrom == DataSource.storage) {
      patterns = await _appStorageService.getDataList<ProfilePreferencesEntity>(
        AppStorageKeys.preferencesPatterns,
        fromJson: ProfilePreferencesEntity.fromJson,
      );
    }
    if (patterns.isEmpty) {
      final result = await _profilePreferencesApiClient.getPatterns();
      patterns = (result.body!.data as List<dynamic>).map((pattern) => ProfilePreferencesEntity.fromJson(pattern)).toList();
      _appStorageService.setData(AppStorageKeys.preferencesPatterns, patterns.map((pattern) => pattern.toJson()).toList());
    }
    return patterns;
  }

  Future<ProfileEntity> updateProfilePatterns(List<int> ids) async {
    final result = await _profilePreferencesApiClient.updateProfilePatterns(ids.join(','));
    return _parseProfileJson(result.body!.data);
  }

  Future<List<ProfilePreferencesEntity>> getClothingStyle([DataSource getFrom = DataSource.storage]) async {
    List<ProfilePreferencesEntity> styles = [];
    if (getFrom == DataSource.storage) {
      styles = await _appStorageService.getDataList<ProfilePreferencesEntity>(
        AppStorageKeys.preferencesClothingStyles,
        fromJson: ProfilePreferencesEntity.fromJson,
      );
    }
    if (styles.isEmpty) {
      final result = await _profilePreferencesApiClient.getClothingStyles();
      styles = (result.body!.data as List<dynamic>).map((style) => ProfilePreferencesEntity.fromJson(style)).toList();
      _appStorageService.setData(AppStorageKeys.preferencesClothingStyles, styles.map((style) => style.toJson()).toList());
    }
    return styles;
  }

  Future<ProfileEntity> updateProfileClothingStyle(List<int> ids) async {
    final result = await _profilePreferencesApiClient.updateProfileClothingStyles(ids.join(','));
    return _parseProfileJson(result.body!.data);
  }

  Future<List<ProfilePreferencesEntity>> getAesthetics([DataSource getFrom = DataSource.storage]) async {
    List<ProfilePreferencesEntity> aesthetics = [];
    if (getFrom == DataSource.storage) {
      aesthetics = await _appStorageService.getDataList<ProfilePreferencesEntity>(
        AppStorageKeys.preferencesAesthetics,
        fromJson: ProfilePreferencesEntity.fromJson,
      );
    }
    if (aesthetics.isEmpty) {
      final result = await _profilePreferencesApiClient.getAesthetics();
      aesthetics = (result.body!.data as List<dynamic>).map((aesthetic) => ProfilePreferencesEntity.fromJson(aesthetic)).toList();
      _appStorageService.setData(AppStorageKeys.preferencesAesthetics, aesthetics.map((aesthetic) => aesthetic.toJson()).toList());
    }
    return aesthetics;
  }

  Future<ProfileEntity> updateProfileAesthetic(List<int> ids) async {
    final result = await _profilePreferencesApiClient.updateProfileAesthetic(ids.join(','));
    return _parseProfileJson(result.body!.data);
  }

  Future<List<ProfilePreferencesEntity>> getBrands([DataSource getFrom = DataSource.storage]) async {
    List<ProfilePreferencesEntity> brands = [];
    if (getFrom == DataSource.storage) {
      brands = await _appStorageService.getDataList<ProfilePreferencesEntity>(
        AppStorageKeys.preferencesBrands,
        fromJson: ProfilePreferencesEntity.fromJson,
      );
    }
    if (brands.isEmpty) {
      final result = await _profilePreferencesApiClient.getBrands();
      brands = (result.body!.data as List<dynamic>).map((brand) => ProfilePreferencesEntity.fromJson(brand)).toList();
      _appStorageService.setData(AppStorageKeys.preferencesBrands, brands.map((brand) => brand.toJson()).toList());
    }
    return brands;
  }

  Future<ProfileEntity> updateProfileBrands(List<int> ids) async {
    final result = await _profilePreferencesApiClient.updateProfileBrands(ids.join(','));
    return _parseProfileJson(result.body!.data);
  }

  Future<List<ProfilePreferencesEntity>> getChildThemes([DataSource getFrom = DataSource.storage]) async {
    List<ProfilePreferencesEntity> themes = [];
    if (getFrom == DataSource.storage) {
      themes = await _appStorageService.getDataList<ProfilePreferencesEntity>(
        AppStorageKeys.preferencesChildThemes,
        fromJson: ProfilePreferencesEntity.fromJson,
      );
    }
    if (themes.isEmpty) {
      final result = await _profilePreferencesApiClient.getChildThemes(tag: ApiClientTagEntity(tokenType: ApiClientTokenType.parent));
      themes = (result.body!.data as List<dynamic>).map((theme) => ProfilePreferencesEntity.fromJson(theme)).toList();
      _appStorageService.setData(AppStorageKeys.preferencesChildThemes, themes.map((theme) => theme.toJson()).toList());
    }
    return themes;
  }

  Future<ProfileEntity> updateChildProfileThemes(List<int> ids) async {
    final result = await _profilePreferencesApiClient.updateChildProfileTheme(ids.join(','));
    return _parseProfileJson(result.body!.data);
  }

  Future<ProfileEntity> _parseProfileJson(Map<String, dynamic> profileJson) async {
    final profile = ProfileEntity.fromJson(profileJson);
    if (profile.isChild) {
      List<ProfileEntity> children = await _appStorageService.getDataList<ProfileEntity>(AppStorageKeys.children, fromJson: ProfileEntity.fromJson);
      children = children.map((child) => child.id == profile.id ? profile : child).toList();
      _appStorageService.setData(AppStorageKeys.children, children.map((child) => child.toJson()).toList());
    } else {
      _appStorageService.setData(AppStorageKeys.myProfile, profile.toJson());
    }
    return profile;
  }
}
