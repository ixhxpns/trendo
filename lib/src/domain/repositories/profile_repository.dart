import 'dart:io';

import 'package:chopper/chopper.dart';
import 'package:mime/mime.dart';
import 'package:trendo/src/constants/storage_keys.dart';
import 'package:trendo/src/domain/api_clients/profile_api_client.dart';
import 'package:trendo/src/domain/models/dtos/auth_token_dto.dart';
import 'package:trendo/src/domain/models/dtos/calendar_outfit_dto.dart';
import 'package:trendo/src/domain/models/dtos/update_child_profile_dto.dart';
import 'package:trendo/src/domain/models/dtos/new_password_dto.dart';
import 'package:trendo/src/domain/models/dtos/profile_update_dto.dart';
import 'package:trendo/src/domain/models/dtos/weather_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';
import 'package:trendo/src/domain/models/entities/calendar_outfit_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_statistics_entity.dart';
import 'package:trendo/src/domain/models/entities/weather_entity.dart';
import 'package:trendo/src/domain/models/exceptions/custom_http_exception.dart';
import 'package:trendo/src/domain/services/camera_service.dart';
import 'package:trendo/src/domain/services/geolocation_service.dart';
import 'package:trendo/src/domain/services/storage_service.dart';
import 'package:trendo/src/enums/api_client_tag_enum.dart';
import 'package:trendo/src/enums/data_source_enum.dart';
import 'package:http/http.dart' show MultipartFile;
import 'package:http_parser/http_parser.dart';

final class ProfileRepository {
  ProfileRepository({
    required ProfileApiClient profileApiClient,
    required AppStorageService appStorageService,
    required GeolocationService geolocationService,
    required CameraService cameraService,
  })  : _profileApiClient = profileApiClient,
        _appStorageService = appStorageService,
        _geolocationService = geolocationService,
        _cameraService = cameraService;

  final ProfileApiClient _profileApiClient;
  final AppStorageService _appStorageService;
  final GeolocationService _geolocationService;
  final CameraService _cameraService;

  void clearProfileStorage() {
    _appStorageService.removeData(AppStorageKeys.myProfile);
    _appStorageService.removeData(AppStorageKeys.children);
    _appStorageService.removeData(AppStorageKeys.selectedChildId);
  }

  Future<void> removeSelectedChild() async {
    await _appStorageService.removeData(AppStorageKeys.selectedChildId);
    await _appStorageService.removeSecureData(AppStorageKeys.childAccessToken);
    await _appStorageService.removeSecureData(AppStorageKeys.childRefreshToken);
  }

  Future<ProfileEntity> getMe([DataSource getFrom = DataSource.server]) async {
    ProfileEntity? profile;
    if (getFrom == DataSource.storage) {
      profile = await _appStorageService.getData<ProfileEntity>(AppStorageKeys.myProfile, fromJson: ProfileEntity.fromJson);
    }
    if (profile == null) {
      final result = await _profileApiClient.get(tag: ApiClientTagEntity(tokenType: ApiClientTokenType.parent));
      profile = ProfileEntity.fromJson(result.body!.data);
      _appStorageService.setData(AppStorageKeys.myProfile, profile.toJson());
    }
    return profile;
  }

  Future<ProfileEntity> getProfile([DataSource getFrom = DataSource.server]) async {
    final selectedChildId = await _appStorageService.getData<int>(AppStorageKeys.selectedChildId);
    if (selectedChildId == null) {
      return getMe(getFrom);
    }
    ProfileEntity? profile;
    if (getFrom == DataSource.storage) {
      final children = await getChildren(getFrom);
      try {
        profile = children.firstWhere((child) => child.id == selectedChildId);
      } catch (_) {}
    }
    if (profile == null) {
      final result = await _profileApiClient.get();
      profile = ProfileEntity.fromJson(result.body!.data);
    }
    return profile;
  }

  Future<ProfileEntity> updateProfile(ProfileUpdateDto data) async {
    final List<PartValue> formData = [];
    data.toJson().forEach((key, value) async {
      if ((key == 'profileImage' || key == 'fullHeightPhoto') && value != null) {
        final multipartFile = await MultipartFile.fromPath(
          key,
          value,
          contentType: MediaType.parse(lookupMimeType(value)!),
        );
        formData.add(PartValueFile(key, multipartFile));
      } else {
        formData.add(PartValue(key, value));
      }
    });
    final result = await _profileApiClient.update(formData);
    final profile = ProfileEntity.fromJson(result.body!.data);
    if (profile.isChild) {
      List<ProfileEntity> children = await _appStorageService.getDataList<ProfileEntity>(AppStorageKeys.children, fromJson: ProfileEntity.fromJson);
      children = children.map((child) => child.id == profile.id ? profile : child).toList();
      _appStorageService.setData(AppStorageKeys.children, children.map((child) => child.toJson()).toList());
    } else {
      _appStorageService.setData(AppStorageKeys.myProfile, profile.toJson());
    }
    return profile;
  }

  Future<void> deleteProfile() async {
    await _profileApiClient.delete(tag: ApiClientTagEntity(tokenType: ApiClientTokenType.parent));
  }

  Future<void> changePassword(NewPasswordDto data) async {
    await _profileApiClient.changePassword(data.toJson(), tag: ApiClientTagEntity(tokenType: ApiClientTokenType.parent));
  }

  Future<WeatherEntity> getWeatherForecast({required int from, required int to}) async {
    final locationData = await _geolocationService.getCurrentGeolocation();
    final WeatherDto payload = WeatherDto(lat: locationData.latitude!, lon: locationData.longitude!, from: from, to: to);
    final result = await _profileApiClient.getWeatherForecast(payload.toJson(), tag: ApiClientTagEntity(tokenType: ApiClientTokenType.parent));
    return WeatherEntity.fromJson(result.body!.data);
  }

  Future<List<CalendarOutfitEntity>> getCalendarOutfits(int date) async {
    final result = await _profileApiClient.getCalendarOutfits(date);
    return (result.body!.data as List<dynamic>).where((item) => item['outfit'] != null).map((item) => CalendarOutfitEntity.fromJson(item)).toList();
  }

  Future<void> addOutfitToCalendar(CalendarOutfitDto outfitDto) async {
    await _profileApiClient.addOutfitToCalendar(outfitDto.toJson());
  }

  Future<void> deleteOutfitFromCalendar(int outfitId) async {
    await _profileApiClient.deleteOutfitFromCalendar(outfitId);
  }

  Future<ProfileStatisticsEntity> getAllStatistics() async {
    final result = await _profileApiClient.getAllStatistics();
    return ProfileStatisticsEntity.fromJson(result.body!.data);
  }

  Future<List<ProfileEntity>> getChildren([DataSource getFrom = DataSource.server]) async {
    List<ProfileEntity> children = [];
    if (getFrom == DataSource.storage) {
      children = await _appStorageService.getDataList<ProfileEntity>(AppStorageKeys.children, fromJson: ProfileEntity.fromJson);
    }
    if (children.isEmpty) {
      final result = await _profileApiClient.getAllChildren(tag: ApiClientTagEntity(tokenType: ApiClientTokenType.parent));
      children = (result.body!.data as List<dynamic>).map((item) => ProfileEntity.fromJson(item)).toList();
      _appStorageService.setData(AppStorageKeys.children, children.map((child) => child.toJson()).toList());
    }
    return children;
  }

  Future<int> createChild(UpdateChildProfileDto body) async {
    final result = await _profileApiClient.createChild(body.toJson(), tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual, tokenType: ApiClientTokenType.parent));
    if (result.error != null) {
      if (result.statusCode == HttpStatus.forbidden) {
        throw CustomHttpException(result.statusCode.toString());
      } else {
        throw result.error!;
      }
    } else {
      final int childId = result.body!.data['id'];
      await _appStorageService.setData<int>(AppStorageKeys.selectedChildId, childId);
      return childId;
    }
  }

  Future<ProfileEntity> updateChild(int childId, UpdateChildProfileDto body) async {
    final List<PartValue> formData = [];
    body.toJson().forEach((key, value) async {
      if (key == 'profileImage' && value != null) {
        final multipartFile = await MultipartFile.fromPath(
          key,
          value.path,
          contentType: MediaType.parse(lookupMimeType(value.path)!),
        );
        formData.add(PartValueFile(key, multipartFile));
      } else {
        formData.add(PartValue(key, value));
      }
    });
    final result = await _profileApiClient.updateChild(childId, body.toJson(), tag: ApiClientTagEntity(tokenType: ApiClientTokenType.parent));
    final childProfile = ProfileEntity.fromJson(result.body!.data);
    // _appStorageService.setData(AppStorageKeys.childProfile, childProfile.toJson());
    return childProfile;
  }

  Future<void> signInAsChild(int childId) async {
    final result = await _profileApiClient.signInAsChild(childId);
    if (result.body != null) {
      final AuthTokenDto tokens = AuthTokenDto.fromJson(result.body!.data);
      await _appStorageService.setSecureData(AppStorageKeys.childAccessToken, tokens.accessToken);
      await _appStorageService.setSecureData(AppStorageKeys.childRefreshToken, tokens.refreshToken);
      await _appStorageService.setData<int>(AppStorageKeys.selectedChildId, childId);
    } else {
      throw CustomHttpException(result.error);
    }
  }

  Future<String?> selectProfileImage(bool fromCamera) async {
    final picture = fromCamera ? await _cameraService.takePicture() : await _cameraService.getPictureFromGallery();
    return picture?.path;
  }
}
