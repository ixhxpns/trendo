import 'package:chopper/chopper.dart';
import 'package:mime/mime.dart';
import 'package:trendo/src/constants/storage_keys.dart';
import 'package:trendo/src/domain/api_clients/wardrobe_api_client.dart';
import 'package:trendo/src/domain/models/dtos/wardrobe_new_item_dto.dart';
import 'package:trendo/src/domain/models/dtos/wardrobe_new_outfit_dto.dart';
import 'package:trendo/src/domain/models/entities/api_client_tag_entity.dart';
import 'package:trendo/src/domain/models/entities/pagination_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_base_category_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_category_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_item_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_occasion_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_outfit_draft_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_outfit_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_subcategory_entity.dart';
import 'package:trendo/src/domain/models/exceptions/custom_http_exception.dart';
import 'package:trendo/src/domain/services/camera_service.dart';
import 'package:trendo/src/domain/services/premium_access_service.dart';
import 'package:trendo/src/domain/services/storage_service.dart';
import 'package:trendo/src/enums/api_client_tag_enum.dart';
import 'package:http/http.dart' show MultipartFile;
import 'package:http_parser/http_parser.dart';
import 'package:trendo/src/enums/data_source_enum.dart';

final class WardrobeRepository {
  WardrobeRepository({
    required WardrobeApiClient wardrobeApiClient,
    required CameraService cameraService,
    required AppStorageService appStorageService,
  })  : _wardrobeApiClient = wardrobeApiClient,
        _cameraService = cameraService,
        _appStorageService = appStorageService;

  final WardrobeApiClient _wardrobeApiClient;
  final CameraService _cameraService;
  final AppStorageService _appStorageService;

  void clearWardrobeStorage() {
    _appStorageService.removeData(AppStorageKeys.wardrobeCategories);
    _appStorageService.removeData(AppStorageKeys.wardrobeSubcategories);
    _appStorageService.removeData(AppStorageKeys.wardrobeOccasions);
  }

  Future<List<WardrobeBaseCategoryEntity>> getAllItemBaseCategories([DataSource getFrom = DataSource.storage]) async {
    List<WardrobeBaseCategoryEntity> categories = [];
    if (getFrom == DataSource.storage) {
      categories = await _appStorageService.getDataList<WardrobeBaseCategoryEntity>(
        AppStorageKeys.wardrobeBaseCategories,
        fromJson: WardrobeBaseCategoryEntity.fromJson,
      );
    }
    if (categories.isEmpty) {
      final result = await _wardrobeApiClient.getAllItemBaseCategories();
      categories = (result.body!.data as List<dynamic>).map((category) => WardrobeBaseCategoryEntity.fromJson(category)).toList();
      _appStorageService.setData(AppStorageKeys.wardrobeBaseCategories, categories.map((category) => category.toJson()).toList());
    }
    return categories;
  }

  Future<List<WardrobeCategoryEntity>> getAllItemCategories([DataSource getFrom = DataSource.storage]) async {
    List<WardrobeCategoryEntity> categories = [];
    if (getFrom == DataSource.storage) {
      categories = await _appStorageService.getDataList<WardrobeCategoryEntity>(
        AppStorageKeys.wardrobeCategories,
        fromJson: WardrobeCategoryEntity.fromJson,
      );
    }
    if (categories.isEmpty) {
      final result = await _wardrobeApiClient.getAllItemCategories();
      categories = (result.body!.data as List<dynamic>).map((category) => WardrobeCategoryEntity.fromJson(category)).toList();
      _appStorageService.setData(AppStorageKeys.wardrobeCategories, categories.map((category) => category.categoryToJson()).toList());
    }
    return categories;
  }

  Future<List<WardrobeBaseCategoryEntity>> getProfileItemCategories() async {
    final result = await _wardrobeApiClient.getProfileItemBaseCategories();
    return (result.body!.data as List<dynamic>).map((category) => WardrobeBaseCategoryEntity.fromJson(category)).toList();
  }

  Future<List<WardrobeSubcategoryEntity>> getAllItemSubcategories([DataSource getFrom = DataSource.storage]) async {
    List<WardrobeSubcategoryEntity> subcategories = [];
    if (getFrom == DataSource.storage) {
      subcategories = await _appStorageService.getDataList<WardrobeSubcategoryEntity>(
        AppStorageKeys.wardrobeSubcategories,
        fromJson: WardrobeSubcategoryEntity.fromJson,
      );
    }
    if (subcategories.isEmpty) {
      final result = await _wardrobeApiClient.getAllItemSubcategories();
      subcategories = (result.body!.data as List<dynamic>).map((category) => WardrobeSubcategoryEntity.fromJson(category)).toList();
      _appStorageService.setData(AppStorageKeys.wardrobeSubcategories, subcategories.map((category) => category.subcategoryToJson()).toList());
    }
    return subcategories;
  }

  Future<List<WardrobeSubcategoryEntity>> getProfileItemSubcategories() async {
    final result = await _wardrobeApiClient.getProfileItemSubcategories();
    return (result.body!.data as List<dynamic>).map((category) => WardrobeSubcategoryEntity.fromJson(category)).toList();
  }

  Future<List<WardrobeOccasionEntity>> getAllOccasions([DataSource getFrom = DataSource.storage]) async {
    List<WardrobeOccasionEntity> occasions = [];
    if (getFrom == DataSource.storage) {
      occasions = await _appStorageService.getDataList<WardrobeOccasionEntity>(
        AppStorageKeys.wardrobeOccasions,
        fromJson: WardrobeOccasionEntity.fromJson,
      );
    }
    if (occasions.isEmpty) {
      final result = await _wardrobeApiClient.getAllOccasions();
      occasions = (result.body!.data as List<dynamic>).map((occasion) => WardrobeOccasionEntity.fromJson(occasion)).toList();
      _appStorageService.setData(AppStorageKeys.wardrobeOccasions, occasions.map((occasion) => occasion.toJson()).toList());
    }
    return occasions;
  }

  Future<List<WardrobeOccasionEntity>> getProfileOccasions() async {
    final result = await _wardrobeApiClient.getProfileOccasions();
    return (result.body!.data as List<dynamic>).map((category) => WardrobeOccasionEntity.fromJson(category)).toList();
  }

  Future<PaginationEntity<WardrobeItemEntity>> getBasicItems({int? categoryId}) async {
    Map<String, dynamic>? queryParams;
    if (categoryId != null && categoryId > 0) {
      queryParams = {'where[subcategory][category][supercategory][id]': categoryId};
    }
    final result = await _wardrobeApiClient.getBasicItems(queryParams: queryParams);
    return PaginationEntity.fromJson(result.body!.data, (json) => WardrobeItemEntity.fromJson(json as Map<String, dynamic>));
  }

  Future<PaginationEntity<WardrobeItemEntity>> getProfileItems({int? categoryId}) async {
    Map<String, dynamic> queryParams = {};
    // if (userId != null) {
    //   queryParams['id'] = userId;
    // }
    if (categoryId != null && categoryId > 0) {
      queryParams['where[subcategory][category][supercategory][id]'] = categoryId;
    }
    final result = await _wardrobeApiClient.getProfileItems(queryParams: queryParams);
    final paginatedItems = PaginationEntity.fromJson(result.body!.data, (json) => WardrobeItemEntity.fromJson(json as Map<String, dynamic>));
    return paginatedItems;
  }

  Future<WardrobeNewItemDto?> selectNewProfileItem(bool fromCamera, {void Function()? onUploading}) async {
    final picture = fromCamera ? await _cameraService.takePicture() : await _cameraService.getPictureFromGallery();
    if (picture == null) return null;
    if (onUploading != null) onUploading();
    final multipartFile = await MultipartFile.fromPath(
      'image',
      picture.path,
      contentType: MediaType.parse(lookupMimeType(picture.path)!),
    );
    final result = await _wardrobeApiClient.analyzeItemByAI(multipartFile, tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual));
    if (result.body != null) {
      return WardrobeNewItemDto.fromJson(result.body!.data);
    }
    throw result.error ?? Exception('No data');
  }

  Future<WardrobeItemEntity> saveNewProfileItem(WardrobeNewItemDto itemData) async {
    final List<PartValue> itemFormData = [];
    itemData.toJson().forEach((key, value) => itemFormData.add(PartValue(key, value)));
    final result = await _wardrobeApiClient.addProfileItem(itemFormData);
    return WardrobeItemEntity.fromJson(result.body!.data);
  }

  Future<WardrobeItemEntity> updateProfileItem(int itemId, WardrobeNewItemDto itemData) async {
    final List<PartValue> itemFormData = [];
    itemData.toJson().forEach((key, value) => itemFormData.add(PartValue(key, value)));
    final result = await _wardrobeApiClient.updateProfileItem(itemId, itemFormData);
    return WardrobeItemEntity.fromJson(result.body!.data);
  }

  Future<void> addDefaultItemsToProfile(List<int> defaultIds) async {
    await _wardrobeApiClient.addBasicItemsToProfile({'defaultItemIds': defaultIds});
  }

  Future<void> removeProfileItem(int id) async {
    await _wardrobeApiClient.deleteProfileItem(id);
  }

  Future<WardrobeItemEntity?> getWardrobeItemDetails(int itemId) async {
    final result = await _wardrobeApiClient.getProfileItem(itemId);
    return WardrobeItemEntity.fromJson(result.body!.data);
  }

  Future<PaginationEntity<WardrobeOutfitEntity>> getProfileOutfits({int? occasionId}) async {
    Map<String, dynamic> queryParams = {};
    // if (userId != null) {
    //   queryParams['id'] = userId;
    // }
    if (occasionId != null && occasionId > 0) {
      queryParams['where[occasion][id]'] = occasionId;
    }
    final result = await _wardrobeApiClient.getProfileOutfits(queryParams: queryParams);
    return PaginationEntity.fromJson(result.body!.data, (json) => WardrobeOutfitEntity.fromJson(json as Map<String, dynamic>));
  }

  Future<WardrobeOutfitEntity> getProfileOutfit(int outfitId) async {
    final result = await _wardrobeApiClient.getProfileOutfit(outfitId);
    return WardrobeOutfitEntity.fromJson(result.body!.data);
  }

  Future<WardrobeOutfitEntity> addOutfitToProfile(WardrobeNewOutfitDto outfit) async {
    final result = await _wardrobeApiClient.addProfileOutfit(outfit.toJson(), tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual));
    if (result.body == null) throw result.error ?? Exception('Server error');
    return WardrobeOutfitEntity.fromJson(result.body!.data);
  }

  Future<WardrobeOutfitEntity> updateProfileOutfit(int outfitId, WardrobeNewOutfitDto outfit) async {
    final result = await _wardrobeApiClient.updateProfileOutfit(outfitId, outfit.toJson(), tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual));
    if (result.body == null) throw result.error ?? Exception('Server error');
    return WardrobeOutfitEntity.fromJson(result.body!.data);
  }

  Future<WardrobeOutfitDraftEntity> generateProfileOutfitFromAllWardrobe(int occasionId, String photoUrl) async {
    final result =
        await _wardrobeApiClient.generateProfileOutfitFromAllItems(occasionId, photoUrl, tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual));
    if (result.body == null) {
      final exception = CustomHttpException(result.error ?? 'Server error');
      PremiumAccessService.handleIfNeeded(exception);
      throw exception;
    }
    final outfit = WardrobeOutfitDraftEntity(
      occasionId: occasionId,
      image: result.body!.data['outfitUrl'],
      items: (result.body!.data['items'] as List<dynamic>).map((item) => item['id'] as int).toList(),
    );
    return outfit;
  }

  Future<WardrobeOutfitDraftEntity> generateProfileOutfitFromSelectedItems(int occasionId, List<int> itemIds, String photoUrl) async {
    final result = await _wardrobeApiClient.generateProfileOutfitFromSelectedItems(
      occasionId,
      itemIds.join(','),
      photoUrl,
      tag: ApiClientTagEntity(errorHandling: ApiClientErrorHandling.manual),
    );
    if (result.body == null) {
      final exception = CustomHttpException(result.error ?? 'Server error');
      PremiumAccessService.handleIfNeeded(exception);
      throw exception;
    }
    final outfit = WardrobeOutfitDraftEntity(
      occasionId: occasionId,
      image: result.body!.data['outfitUrl'],
      items: (result.body!.data['items'] as List<dynamic>).map((item) => item['id'] as int).toList(),
    );
    return outfit;
  }

  Future<void> removeProfileOutfit(int id) async {
    await _wardrobeApiClient.deleteProfileOutfit(id);
  }
}
