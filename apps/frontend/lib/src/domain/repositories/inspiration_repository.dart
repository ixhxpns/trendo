import 'package:trendo/src/constants/storage_keys.dart';
import 'package:trendo/src/domain/api_clients/inspiration_api_client.dart';
import 'package:trendo/src/domain/models/dtos/inspiration_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';
import 'package:trendo/src/domain/models/entities/outfit_check_entity.dart';
import 'package:trendo/src/domain/models/exceptions/custom_http_exception.dart';
import 'package:trendo/src/domain/services/premium_access_service.dart';
import 'package:trendo/src/domain/services/storage_service.dart';
import 'package:trendo/src/enums/api_client_tag_enum.dart';
import 'package:trendo/src/enums/data_source_enum.dart';

final class InspirationRepository {
  InspirationRepository({
    required InspirationApiClient inspirationApiClient,
    required AppStorageService appStorageService,
  })  : _inspirationApiClient = inspirationApiClient,
        _appStorageService = appStorageService;

  final InspirationApiClient _inspirationApiClient;
  final AppStorageService _appStorageService;

  void clearInspirationStorage() {
    _appStorageService.removeData(AppStorageKeys.inspirationImages);
  }

  Future<List<InspirationDto>> getInspirations([DataSource getFrom = DataSource.storage]) async {
    List<InspirationDto> images = [];
    if (getFrom == DataSource.storage) {
      images = await _appStorageService.getDataList<InspirationDto>(
        AppStorageKeys.inspirationImages,
        fromJson: InspirationDto.fromJson,
      );
    }
    if (images.isEmpty) {
      final result = await _inspirationApiClient.getInspirations(tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual));
      if (result.body?.data != null) {
        images = List<InspirationDto>.from(result.body!.data.map((e) => InspirationDto.fromJson(e)));
        setInspirationItemsToStorage(images);
        return images;
      } else {
        final exception = CustomHttpException(result.error ?? 'Something went wrong');
        PremiumAccessService.handleIfNeeded(exception);
        throw exception;
      }
    }
    return images;
  }

  void setInspirationItemsToStorage(List<InspirationDto> items) {
    _appStorageService.setData(AppStorageKeys.inspirationImages, items.map((e) => e.toJson()).toList());
  }

  Future<List<InspirationDto>> searchInspirations(String query) async {
    final result = await _inspirationApiClient.searchInspirations({'query': query}, tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual));
    if (result.body?.data != null) {
      return List<InspirationDto>.from(result.body!.data.map((e) => InspirationDto.fromJson(e)));
    } else {
      final exception = CustomHttpException(result.error ?? 'Something went wrong');
      PremiumAccessService.handleIfNeeded(exception);
      throw exception;
    }
  }

  Future<List<InspirationDto>> getSavedInspirations() async {
    final result = await _inspirationApiClient.getSavedInspirations(tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual));
    if (result.body != null) {
      return List<InspirationDto>.from(result.body!.data['items'].map((e) => InspirationDto.fromJson(e)));
    } else {
      throw result.error ?? Exception('Something went wrong');
    }
  }

  Future<InspirationDto> saveInspiration(String image) async {
    final result = await _inspirationApiClient.saveInspiration({'image': image}, tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual));
    if (result.body != null) {
      return InspirationDto.fromJson(result.body!.data);
    } else {
      throw result.error ?? Exception('Something went wrong');
    }
  }

  Future deleteInspiration(int itemId, {void Function()? onUploading}) async {
    await _inspirationApiClient.deleteInspiration(itemId);
  }

  Future<OutfitAiCheckEntity?> inspirationCheck(String url) async {
    final result = await _inspirationApiClient.inspirationCheck({'url': url}, tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual));
    if (result.body != null) {
      return OutfitAiCheckEntity.fromServerJson(result.body!.data);
    } else {
      final exception = CustomHttpException(result.error ?? 'Something went wrong');
      PremiumAccessService.handleIfNeeded(exception);
      throw exception;
    }
  }
}
