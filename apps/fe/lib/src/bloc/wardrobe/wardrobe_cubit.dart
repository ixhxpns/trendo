import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_state.dart';
import 'package:trendo/src/constants/form_keys.dart';
import 'package:trendo/src/domain/models/dtos/wardrobe_new_item_dto.dart';
import 'package:trendo/src/domain/models/dtos/wardrobe_new_outfit_dto.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_occasion_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_outfit_draft_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_outfit_entity.dart';
import 'package:trendo/src/domain/repositories/wardrobe_repository.dart';
import 'package:trendo/src/domain/services/logger_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/domain/interfaces/reset_state_interface.dart';

final class WardrobeCubit extends Cubit<WardrobeState> implements ResetStateInterface {
  WardrobeCubit({
    required WardrobeRepository wardrobeRepository,
  })  : _wardrobeRepository = wardrobeRepository,
        super(const WardrobeState());

  final LoggerService _logger = LoggerService(name: 'Wardrobe Cubit');
  final WardrobeRepository _wardrobeRepository;

  @override
  void resetState({bool clearStorage = true}) {
    if (clearStorage) {
      _wardrobeRepository.clearWardrobeStorage();
    }
    emit(const WardrobeState());
  }

  Future<void> getProfileItemCategories() async {
    try {
      final categories = await _wardrobeRepository.getProfileItemCategories();
      emit(state.copyWith(profileItemCategories: categories));
    } catch (error) {
      _logger.logError(method: 'getProfileItemCategories', message: error.toString());
    }
  }

  Future<void> getDefaultItemCategories() async {
    try {
      final categories = await _wardrobeRepository.getAllItemBaseCategories();
      emit(state.copyWith(allItemCategories: categories));
    } catch (error) {
      _logger.logError(method: 'getDefaultItemCategories', message: error.toString());
    }
  }

  Future<void> getAllItemSubcategories() async {
    try {
      final subcategories = await _wardrobeRepository.getAllItemSubcategories();
      emit(state.copyWith(allSubcategories: subcategories));
    } catch (error) {
      _logger.logError(method: 'getAllItemSubcategories', message: error.toString());
    }
  }

  Future<void> getProfileItems({int? filterId}) async {
    final int id = filterId ?? state.profileItemsFilterId;
    try {
      final items = await _wardrobeRepository.getProfileItems(categoryId: id);
      emit(state.copyWith(profileItems: items, profileItemsFilterId: id, maxProfileItems: items.maxAvailableItems));
    } catch (error) {
      _logger.logError(method: 'getProfileItems', message: error.toString());
      emit(state.copyWith(profileItemsFilterId: id));
    }
  }

  Future<void> getTemporaryProfileItems({int? filterId}) async {
    try {
      final items = await _wardrobeRepository.getProfileItems(categoryId: filterId);
      emit(state.copyWith(temporaryProfileItems: () => items));
    } catch (error) {
      _logger.logError(method: 'getTemporaryProfileItems', message: error.toString());
    }
  }

  Future<void> getDefaultItems({int? filterId}) async {
    try {
      final items = await _wardrobeRepository.getBasicItems(categoryId: filterId);
      emit(state.copyWith(defaultItems: items));
    } catch (error) {
      _logger.logError(method: 'getDefaultItems', message: error.toString());
    }
  }

  Future<void> getAllOccasions() async {
    try {
      final occasions = await _wardrobeRepository.getAllOccasions();
      emit(state.copyWith(allOccasions: occasions));
    } catch (error) {
      _logger.logError(method: 'getAllOccasions', message: error.toString());
    }
  }

  Future<void> getProfileOccasions() async {
    try {
      final occasions = await _wardrobeRepository.getProfileOccasions();
      emit(state.copyWith(profileOccasions: occasions));
    } catch (error) {
      _logger.logError(method: 'getProfileOccasions', message: error.toString());
    }
  }

  Future<void> getOutfits({int? filterId}) async {
    final int id = filterId ?? state.profileOutfitsFilterId;
    try {
      final outfits = await _wardrobeRepository.getProfileOutfits(occasionId: id);
      emit(state.copyWith(profileOutfits: outfits, profileOutfitsFilterId: id));
    } catch (error) {
      _logger.logError(method: 'getOutfits', message: error.toString());
      emit(state.copyWith(profileOutfitsFilterId: id));
    }
  }

  void selectItem({required int id, required bool isProfile}) {
    final selectedItems = isProfile ? [...state.selectedProfileItems] : [...state.selectedDefaultItems];
    if (selectedItems.contains(id)) {
      selectedItems.remove(id);
    } else {
      selectedItems.add(id);
    }
    final newState = isProfile ? state.copyWith(selectedProfileItems: selectedItems) : state.copyWith(selectedDefaultItems: selectedItems);
    emit(newState);
  }

  void selectOccasion(int id) {
    WardrobeOccasionEntity selectedOccasion;
    try {
      selectedOccasion = state.allOccasions.firstWhere((occasion) => occasion.id == id);
    } catch (error) {
      _logger.logError(method: 'selectOccasion', message: error.toString());
      selectedOccasion = state.allOccasions.first;
    }
    emit(state.copyWith(selectedOutfitOccasion: () => selectedOccasion));
  }

  Future<void> getNewProfileItemPhoto({required bool fromCamera}) async {
    try {
      final newItem = await _wardrobeRepository.selectNewProfileItem(
        fromCamera,
        onUploading: () => emit(
          state.copyWith(
            uploadingNewItemFileStatus: GeneralStatus.loading,
            addingDefaultItemsToProfileStatus: GeneralStatus.initial,
          ),
        ),
      );
      emit(state.copyWith(
        newProfileItemDraft: () => newItem,
        uploadingNewItemFileStatus: newItem != null ? GeneralStatus.success : GeneralStatus.initial,
      ));
    } catch (error) {
      _logger.logError(method: 'getNewProfileItemPhoto', message: error.toString());
      emit(state.copyWith(uploadingNewItemFileStatus: GeneralStatus.error));
    }
  }

  Future<void> addDefaultItemsToProfile() async {
    try {
      emit(state.copyWith(addingDefaultItemsToProfileStatus: GeneralStatus.loading, uploadingNewItemFileStatus: GeneralStatus.initial));
      await _wardrobeRepository.addDefaultItemsToProfile(state.selectedDefaultItems);
      emit(state.copyWith(addingDefaultItemsToProfileStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'addDefaultItemsToProfile', message: error.toString());
      emit(state.copyWith(addingDefaultItemsToProfileStatus: GeneralStatus.error));
    }
  }

  Future<void> saveNewProfileItem(GlobalKey<FormBuilderState> form) async {
    try {
      if (form.currentState!.saveAndValidate()) {
        emit(state.copyWith(savingNewProfileItemStatus: GeneralStatus.loading));
        final itemDto = _getNewProfileItemDto(form.currentState!.value);
        final newItem = await _wardrobeRepository.saveNewProfileItem(itemDto);
        emit(state.copyWith(
          savingNewProfileItemStatus: GeneralStatus.success,
          profileItemDetails: () => newItem,
          newProfileItemDraft: () => null,
        ));
      }
    } catch (error) {
      _logger.logError(method: 'saveNewProfileItem', message: error.toString());
      emit(state.copyWith(savingNewProfileItemStatus: GeneralStatus.error));
    }
  }

  Future<void> updateProfileItem(GlobalKey<FormBuilderState> form, int itemId) async {
    try {
      if (form.currentState!.saveAndValidate()) {
        emit(state.copyWith(updatingProfileItemStatus: GeneralStatus.loading));
        final itemDto = _getNewProfileItemDto(form.currentState!.value);
        final updatedItem = await _wardrobeRepository.updateProfileItem(itemId, itemDto);
        emit(state.copyWith(
          updatingProfileItemStatus: GeneralStatus.success,
          profileItemDetails: () => updatedItem,
          newProfileItemDraft: () => null,
        ));
      }
    } catch (error) {
      _logger.logError(method: 'updateProfileItem', message: error.toString());
      emit(state.copyWith(updatingProfileItemStatus: GeneralStatus.error));
    }
  }

  WardrobeNewItemDto _getNewProfileItemDto(Map<String, dynamic> formValues) {
    return WardrobeNewItemDto(
      name: formValues[WardrobeNewItemFormKeys.name],
      description: state.newProfileItemDraft!.description,
      colorIds: formValues[WardrobeNewItemFormKeys.colors],
      pattern: formValues[WardrobeNewItemFormKeys.pattern],
      image: state.newProfileItemDraft!.image,
      subcategoryId: formValues[WardrobeNewItemFormKeys.subcategoryId],
    );
  }

  Future<void> getProfileItemDetails(int itemId) async {
    try {
      emit(state.copyWith(
        loadingProfileItemStatus: GeneralStatus.loading,
        deletingProfileItemStatus: GeneralStatus.initial,
        profileItemDetails: () => null,
      ));
      final itemDetails = await _wardrobeRepository.getWardrobeItemDetails(itemId);
      emit(state.copyWith(profileItemDetails: () => itemDetails, loadingProfileItemStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'getProfileItemDetails', message: error.toString());
      emit(state.copyWith(loadingProfileItemStatus: GeneralStatus.error));
    }
  }

  Future<void> deleteProfileItem() async {
    try {
      emit(state.copyWith(deletingProfileItemStatus: GeneralStatus.loading, loadingProfileItemStatus: GeneralStatus.initial));
      await _wardrobeRepository.removeProfileItem(state.profileItemDetails!.id);
      emit(state.copyWith(deletingProfileItemStatus: GeneralStatus.success, profileItemDetails: () => null));
    } catch (error) {
      _logger.logError(method: 'deleteProfileItem', message: error.toString());
      emit(state.copyWith(deletingProfileItemStatus: GeneralStatus.error));
    }
  }

  Future<void> saveNewOutfit() async {
    try {
      if (state.selectedOutfitDraft != null) {
        emit(state.copyWith(savingOutfitStatus: GeneralStatus.loading));
        final outfitDto = WardrobeNewOutfitDto(
          name: 'outfit-${state.selectedOutfitDraft?.occasionId ?? ''}-${state.selectedOutfitDraft!.items.join('')}',
          itemIds: state.selectedOutfitDraft!.items,
          occasionId: state.selectedOutfitDraft!.occasionId,
          image: state.selectedOutfitDraft!.image,
        );
        final WardrobeOutfitEntity newOutfit;
        if (state.selectedOutfitDraft!.outfitId != null) {
          newOutfit = await _wardrobeRepository.updateProfileOutfit(state.selectedOutfitDraft!.outfitId!, outfitDto);
        } else {
          newOutfit = await _wardrobeRepository.addOutfitToProfile(outfitDto);
        }
        emit(state.copyWith(
          savingOutfitStatus: GeneralStatus.success,
          selectedOutfitDraft: () => WardrobeOutfitDraftEntity(
            outfitId: newOutfit.id,
            occasionId: newOutfit.occasion!.id,
            image: newOutfit.image,
            items: const [],
          ),
        ));
      }
    } catch (error) {
      _logger.logError(method: 'saveNewOutfit', message: error.toString());
      emit(state.copyWith(savingOutfitStatus: GeneralStatus.error));
    }
  }

  Future<void> generateOutfitFromSelectedItems(String fullHeightPhoto) async {
    try {
      emit(state.copyWith(loadingOutfitStatus: GeneralStatus.loading));
      final newDraft = await _wardrobeRepository.generateProfileOutfitFromSelectedItems(state.selectedOutfitOccasion!.id, state.selectedProfileItems, fullHeightPhoto);
      newDraft.outfitId = state.selectedOutfitDraft?.outfitId;
      emit(state.copyWith(loadingOutfitStatus: GeneralStatus.success, selectedOutfitDraft: () => newDraft));
    } catch (error) {
      _logger.logError(method: 'generateOutfitFromSelectedItems', message: error.toString());
      emit(state.copyWith(loadingOutfitStatus: GeneralStatus.error));
    }
  }

  Future<void> generateOutfitFromWholeWardrobe(String fullHeightPhoto) async {
    try {
      emit(state.copyWith(loadingOutfitStatus: GeneralStatus.loading));
      final newDraft = await _wardrobeRepository.generateProfileOutfitFromAllWardrobe(state.selectedOutfitOccasion!.id, fullHeightPhoto);
      newDraft.outfitId = state.selectedOutfitDraft?.outfitId;
      emit(state.copyWith(loadingOutfitStatus: GeneralStatus.success, selectedOutfitDraft: () => newDraft));
    } catch (error) {
      _logger.logError(method: 'generateOutfitFromWholeWardrobe', message: error.toString());
      emit(state.copyWith(loadingOutfitStatus: GeneralStatus.error));
    }
  }

  Future<void> deleteOutfit() async {
    try {
      emit(state.copyWith(deletingOutfitStatus: GeneralStatus.loading));
      await _wardrobeRepository.removeProfileOutfit(state.selectedOutfitDraft!.outfitId!);
      emit(state.copyWith(deletingOutfitStatus: GeneralStatus.success, selectedOutfitDraft: () => null));
    } catch (error) {
      _logger.logError(method: 'deleteOutfit', message: error.toString());
      emit(state.copyWith(deletingOutfitStatus: GeneralStatus.error));
    }
  }

  // Init screen states

  void initWardrobeOverviewScreenState() {
    getProfileItemCategories();
    getProfileItems();
    getProfileOccasions();
    getOutfits();
    getAllOccasions();
  }

  void initNewItemScreenState() {
    emit(state.copyWith(
      newProfileItemDraft: () => null,
      uploadingNewItemFileStatus: GeneralStatus.initial,
      addingDefaultItemsToProfileStatus: GeneralStatus.initial,
      selectedDefaultItems: [],
    ));
    getDefaultItems();
    if (state.allItemCategories.isEmpty) {
      getDefaultItemCategories();
    }
  }

  void initNewItemFormScreenState(int? itemId) {
    emit(state.copyWith(
      savingNewProfileItemStatus: GeneralStatus.initial,
      updatingProfileItemStatus: GeneralStatus.initial,
    ));
    if (itemId != null) {
      final itemDetails = state.profileItemDetails;
      if (itemDetails != null) {
        final itemDto = WardrobeNewItemDto(
          name: itemDetails.name,
          colorIds: itemDetails.colors?.map((color) => color.id!).toList() ?? [],
          pattern: itemDetails.pattern,
          image: itemDetails.image,
          description: itemDetails.description ?? '',
          subcategoryId: itemDetails.subcategory?.id,
        );
        emit(state.copyWith(newProfileItemDraft: () => itemDto));
      }
    }
    if (state.allSubcategories.isEmpty) {
      getAllItemSubcategories();
    }
  }

  Future<void> initNewOutfitScreenState({int? selectedItemId}) async {
    if (state.allOccasions.isEmpty) {
      await getAllOccasions();
    }
    emit(state.copyWith(
      selectedOutfitOccasion: () => state.allOccasions.first,
      selectedProfileItems: selectedItemId != null ? [selectedItemId] : [],
      selectedOutfitDraft: () => null,
    ));
    getTemporaryProfileItems();
  }

  void initOutfitDetailsScreenState(WardrobeOutfitDraftEntity outfitDraft, String fullHeightPhoto) {
    emit(state.copyWith(
      selectedOutfitDraft: () => outfitDraft,
      selectedProfileItems: outfitDraft.items,
      selectedOutfitOccasion: () => state.allOccasions.firstWhere((occasion) => occasion.id == outfitDraft.occasionId, orElse: () => state.allOccasions.first),
    ));
    if (state.temporaryProfileItems == null) {
      getTemporaryProfileItems();
    }
    if (outfitDraft.image == null) {
      if (outfitDraft.items.isEmpty) {
        generateOutfitFromWholeWardrobe(fullHeightPhoto);
      } else {
        generateOutfitFromSelectedItems(fullHeightPhoto);
      }
    }
  }

  void initProfileOutfitScreenState() {
    if (state.allOccasions.isEmpty) {
      getAllOccasions();
    }
    if (state.profileOccasions.isEmpty) {
      getProfileOccasions();
    }
    getOutfits();
  }

  void initProfileStatisticDetailsScreenState() {
    getProfileItemCategories();
    getTemporaryProfileItems();
  }
}
