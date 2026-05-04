import 'dart:convert';
import 'dart:io';
import 'package:chopper/chopper.dart';
import 'package:http/http.dart' show MultipartFile;
import 'package:mime/mime.dart';
import 'package:trendo/src/constants/storage_keys.dart';
import 'package:trendo/src/domain/api_clients/ai_stylist_api_client.dart';
import 'package:trendo/src/domain/api_clients/non_auth_ai_stylist_api_client.dart';
import 'package:trendo/src/domain/models/dtos/ai_stylist_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';
import 'package:trendo/src/domain/models/entities/outfit_check_entity.dart';
import 'package:trendo/src/domain/models/exceptions/custom_http_exception.dart';
import 'package:trendo/src/domain/services/camera_service.dart';
import 'package:trendo/src/domain/services/premium_access_service.dart';
import 'package:http/http.dart';
import 'package:http_parser/http_parser.dart';
import 'package:trendo/src/domain/services/storage_service.dart';
import 'package:trendo/src/enums/api_client_tag_enum.dart';

final class AiStylistRepository {
  AiStylistRepository({
    required AiStylistApiClient aiStylistApiClient,
    required CameraService cameraService,
    required AppStorageService appStorageService,
    required NonAuthAiStylistApiClient nonAuthAiStylistApiClient,
  })  : _cameraService = cameraService,
        _aiStylistApiClient = aiStylistApiClient,
        _appStorageService = appStorageService,
        _nonAuthAiStylistApiClient = nonAuthAiStylistApiClient;

  final AiStylistApiClient _aiStylistApiClient;
  final AppStorageService _appStorageService;
  final CameraService _cameraService;
  final NonAuthAiStylistApiClient _nonAuthAiStylistApiClient;

  Future<File?> selectImage(bool fromCamera) async {
    final picture = fromCamera ? await _cameraService.takePicture() : await _cameraService.getPictureFromGallery();
    if (picture == null) return null;
    return File(picture.path);
  }

  Future<OutfitAiCheckEntity?> getAiStylistCheck(AiStylistDto outfitAiCheckDto) async {
    final List<PartValue> formData = [];
    outfitAiCheckDto.toJson().forEach((key, value) async {
      if ((key == 'image') && value != null) {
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
    final result = await _aiStylistApiClient.aiStylistCheck(
      outfitAiCheckDto.occasionId!,
      formData,
      tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual),
    );
    if (result.body?.data != null) {
      return OutfitAiCheckEntity.fromServerJson(result.body!.data);
    } else {
      final exception = CustomHttpException(result.error ?? 'Something went wrong');
      PremiumAccessService.handleIfNeeded(exception);
      throw exception;
    }
  }

  Future<OutfitAiCheckEntity?> saveOutfitCheck(OutfitAiCheckEntity outfitAiCheckDto) async {
    final result = await _aiStylistApiClient.saveOutfitCheck(outfitAiCheckDto.toServerJson(), tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual));
    if (result.body != null) {
      return OutfitAiCheckEntity.fromServerJson(result.body!.data);
    } else {
      return null;
    }
  }

  Future<List<OutfitAiCheckEntity>?> getAllOutfitChecks() async {
    final result = await _aiStylistApiClient.getAllOutfitCheck();
    if (result.body != null) {
      return List<OutfitAiCheckEntity>.from(result.body!.data['items'].map((e) => OutfitAiCheckEntity.fromServerJson(e)));
    } else {
      return null;
    }
  }

  Future<void> deleteOutfitCheck(int outfitId) async {
    await _aiStylistApiClient.deleteOutfitCheck(outfitId, tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual));
  }

  Future<OutfitAiCheckEntity?> getNonAuthAiStylistCheck(AiStylistDto outfitAiCheckDto) async {
    final List<PartValue> formData = [];
    outfitAiCheckDto.toJson().forEach((key, value) async {
      if ((key == 'image') && value != null) {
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
    final result = await _nonAuthAiStylistApiClient.nonAuthAiStylistCheck(
      outfitAiCheckDto.occasionId!,
       formData,
      tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual),
    );
    if (result.body?.data != null) {
      final outfitCheck = OutfitAiCheckEntity.fromServerJson(result.body!.data);
      await _appStorageService.setSecureData(AppStorageKeys.aiCheckJson, jsonEncode(outfitCheck.toJson()));
      return outfitCheck;
    } else {
      return null;
    }
  }

  Future<OutfitAiCheckEntity?> getSavedOutfitChecks({bool isChild = false}) async {
    final String? json = await _appStorageService.getSecureData(AppStorageKeys.aiCheckJson);
    if (json != null) {
      return OutfitAiCheckEntity.fromJson(jsonDecode(json));
    } else {
      return null;
    }
  }
}
