import 'package:equatable/equatable.dart';
import 'package:trendo/src/domain/models/dtos/wardrobe_new_item_dto.dart';
import 'package:trendo/src/domain/models/entities/pagination_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_base_category_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_item_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_occasion_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_outfit_draft_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_outfit_entity.dart';
import 'package:trendo/src/domain/models/entities/wardrobe_subcategory_entity.dart';
import 'package:trendo/src/enums/general_status_enum.dart';

class WardrobeState extends Equatable {
  const WardrobeState({
    // Items
    this.allItemCategories = const [],
    this.profileItemCategories = const [],
    this.allSubcategories = const [],
    this.defaultItems,
    this.profileItems,
    this.maxProfileItems = 50,
    this.temporaryProfileItems,
    this.profileItemsFilterId = 0,
    this.selectedProfileItems = const [],
    this.selectedDefaultItems = const [],
    this.newProfileItemDraft,
    this.profileItemDetails,
    // Outfits
    this.allOccasions = const [],
    this.profileOccasions = const [],
    this.profileOutfits,
    this.profileOutfitsFilterId = 0,
    this.selectedOutfitOccasion,
    this.selectedOutfitDraft,
    // Statuses
    this.uploadingNewItemFileStatus = GeneralStatus.initial,
    this.addingDefaultItemsToProfileStatus = GeneralStatus.initial,
    this.savingNewProfileItemStatus = GeneralStatus.initial,
    this.updatingProfileItemStatus = GeneralStatus.initial,
    this.deletingProfileItemStatus = GeneralStatus.initial,
    this.loadingProfileItemStatus = GeneralStatus.initial,
    this.loadingOutfitStatus = GeneralStatus.initial,
    this.savingOutfitStatus = GeneralStatus.initial,
    this.deletingOutfitStatus = GeneralStatus.initial,
  });

  // Item
  final List<WardrobeBaseCategoryEntity> allItemCategories;
  final List<WardrobeBaseCategoryEntity> profileItemCategories;
  final List<WardrobeSubcategoryEntity> allSubcategories;
  final PaginationEntity<WardrobeItemEntity>? defaultItems;
  final PaginationEntity<WardrobeItemEntity>? profileItems;
  final int maxProfileItems;
  final PaginationEntity<WardrobeItemEntity>? temporaryProfileItems;
  final int profileItemsFilterId;
  final List<int> selectedProfileItems;
  final List<int> selectedDefaultItems;
  final WardrobeNewItemDto? newProfileItemDraft;
  final WardrobeItemEntity? profileItemDetails;

  // Outfit
  final List<WardrobeOccasionEntity> allOccasions;
  final List<WardrobeOccasionEntity> profileOccasions;
  final PaginationEntity<WardrobeOutfitEntity>? profileOutfits;
  final int profileOutfitsFilterId;
  final WardrobeOccasionEntity? selectedOutfitOccasion;
  final WardrobeOutfitDraftEntity? selectedOutfitDraft;

  // Statuses
  final GeneralStatus uploadingNewItemFileStatus;
  final GeneralStatus addingDefaultItemsToProfileStatus;
  final GeneralStatus savingNewProfileItemStatus;
  final GeneralStatus updatingProfileItemStatus;
  final GeneralStatus deletingProfileItemStatus;
  final GeneralStatus loadingProfileItemStatus;
  final GeneralStatus loadingOutfitStatus;
  final GeneralStatus savingOutfitStatus;
  final GeneralStatus deletingOutfitStatus;

  WardrobeState copyWith({
    // Items
    List<WardrobeBaseCategoryEntity>? allItemCategories,
    List<WardrobeBaseCategoryEntity>? profileItemCategories,
    List<WardrobeSubcategoryEntity>? allSubcategories,
    PaginationEntity<WardrobeItemEntity>? defaultItems,
    PaginationEntity<WardrobeItemEntity>? profileItems,
    int? maxProfileItems,
    PaginationEntity<WardrobeItemEntity>? Function()? temporaryProfileItems,
    int? profileItemsFilterId,
    List<int>? selectedProfileItems,
    List<int>? selectedDefaultItems,
    WardrobeNewItemDto? Function()? newProfileItemDraft,
    WardrobeItemEntity? Function()? profileItemDetails,
    // Outfits
    List<WardrobeOccasionEntity>? allOccasions,
    List<WardrobeOccasionEntity>? profileOccasions,
    PaginationEntity<WardrobeOutfitEntity>? profileOutfits,
    int? profileOutfitsFilterId,
    List<int>? selectedProfileOutfits,
    WardrobeOccasionEntity? Function()? selectedOutfitOccasion,
    WardrobeOutfitDraftEntity? Function()? selectedOutfitDraft,
    // Statuses
    GeneralStatus? uploadingNewItemFileStatus,
    GeneralStatus? addingDefaultItemsToProfileStatus,
    GeneralStatus? savingNewProfileItemStatus,
    GeneralStatus? updatingProfileItemStatus,
    GeneralStatus? deletingProfileItemStatus,
    GeneralStatus? loadingProfileItemStatus,
    GeneralStatus? loadingOutfitStatus,
    GeneralStatus? savingOutfitStatus,
    GeneralStatus? deletingOutfitStatus,
  }) {
    return WardrobeState(
      // Items
      allItemCategories: allItemCategories ?? this.allItemCategories,
      profileItemCategories: profileItemCategories ?? this.profileItemCategories,
      allSubcategories: allSubcategories ?? this.allSubcategories,
      defaultItems: defaultItems ?? this.defaultItems,
      profileItems: profileItems ?? this.profileItems,
      maxProfileItems: maxProfileItems ?? this.maxProfileItems,
      temporaryProfileItems: temporaryProfileItems != null ? temporaryProfileItems() : this.temporaryProfileItems,
      profileItemsFilterId: profileItemsFilterId ?? this.profileItemsFilterId,
      selectedProfileItems: selectedProfileItems ?? this.selectedProfileItems,
      selectedDefaultItems: selectedDefaultItems ?? this.selectedDefaultItems,
      newProfileItemDraft: newProfileItemDraft != null ? newProfileItemDraft() : this.newProfileItemDraft,
      profileItemDetails: profileItemDetails != null ? profileItemDetails() : this.profileItemDetails,
      // Outfits
      allOccasions: allOccasions ?? this.allOccasions,
      profileOccasions: profileOccasions ?? this.profileOccasions,
      profileOutfits: profileOutfits ?? this.profileOutfits,
      profileOutfitsFilterId: profileOutfitsFilterId ?? this.profileOutfitsFilterId,
      selectedOutfitOccasion: selectedOutfitOccasion != null ? selectedOutfitOccasion() : this.selectedOutfitOccasion,
      selectedOutfitDraft: selectedOutfitDraft != null ? selectedOutfitDraft() : this.selectedOutfitDraft,
      // Statuses
      uploadingNewItemFileStatus: uploadingNewItemFileStatus ?? this.uploadingNewItemFileStatus,
      addingDefaultItemsToProfileStatus: addingDefaultItemsToProfileStatus ?? this.addingDefaultItemsToProfileStatus,
      savingNewProfileItemStatus: savingNewProfileItemStatus ?? this.savingNewProfileItemStatus,
      updatingProfileItemStatus: updatingProfileItemStatus ?? this.updatingProfileItemStatus,
      deletingProfileItemStatus: deletingProfileItemStatus ?? this.deletingProfileItemStatus,
      loadingProfileItemStatus: loadingProfileItemStatus ?? this.loadingProfileItemStatus,
      loadingOutfitStatus: loadingOutfitStatus ?? this.loadingOutfitStatus,
      savingOutfitStatus: savingOutfitStatus ?? this.savingOutfitStatus,
      deletingOutfitStatus: deletingOutfitStatus ?? this.deletingOutfitStatus,
    );
  }

  @override
  List<Object?> get props => [
        allItemCategories,
        profileItemCategories,
        allSubcategories,
        defaultItems,
        profileItems,
        maxProfileItems,
        temporaryProfileItems,
        profileItemsFilterId,
        selectedProfileItems,
        selectedDefaultItems,
        newProfileItemDraft,
        profileItemDetails,
        allOccasions,
        profileOccasions,
        profileOutfits,
        profileOutfitsFilterId,
        selectedOutfitOccasion,
        selectedOutfitDraft,
        uploadingNewItemFileStatus,
        addingDefaultItemsToProfileStatus,
        savingNewProfileItemStatus,
        updatingProfileItemStatus,
        deletingProfileItemStatus,
        loadingProfileItemStatus,
        loadingOutfitStatus,
        savingOutfitStatus,
        deletingOutfitStatus,
      ];
}
