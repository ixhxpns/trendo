import 'package:equatable/equatable.dart';
import 'package:trendo/src/domain/models/dtos/inspiration_dto.dart';
import 'package:trendo/src/domain/models/entities/outfit_check_entity.dart';
import 'package:trendo/src/enums/general_status_enum.dart';

class InspirationState extends Equatable {
  const InspirationState({
    this.inspirationItems,
    this.gettingImagesStatus = GeneralStatus.initial,
    this.gettingSavedImagesStatus = GeneralStatus.initial,
    this.savingImageStatus = GeneralStatus.initial,
    this.deletingImageStatus = GeneralStatus.initial,
    this.additionalLoadStatus = GeneralStatus.initial,
    this.outfitAiCheckStatus = GeneralStatus.initial,
    this.outfitAiCheck,
    this.savedInspirations = const [],
    this.currentInspiration,
  });

  final GeneralStatus gettingImagesStatus;
  final GeneralStatus gettingSavedImagesStatus;
  final GeneralStatus savingImageStatus;
  final GeneralStatus deletingImageStatus;
  final GeneralStatus additionalLoadStatus;
  final List<InspirationDto>? inspirationItems;
  final List<InspirationDto> savedInspirations;
  final InspirationDto? currentInspiration;
  final GeneralStatus outfitAiCheckStatus;
  final OutfitAiCheckEntity? outfitAiCheck;

  InspirationState copyWith({
    GeneralStatus? gettingImagesStatus,
    GeneralStatus? savingImageStatus,
    GeneralStatus? deletingImageStatus,
    List<InspirationDto>? inspirationItems,
    List<InspirationDto>? savedInspirations,
    GeneralStatus? gettingSavedImagesStatus,
    InspirationDto? currentInspiration,
    bool? showSavedInspirationTab,
    GeneralStatus? additionalLoadStatus,
    GeneralStatus? outfitAiCheckStatus,
    OutfitAiCheckEntity? outfitAiCheck,
  }) {
    return InspirationState(
      inspirationItems: inspirationItems ?? this.inspirationItems,
      gettingImagesStatus: gettingImagesStatus ?? this.gettingImagesStatus,
      savingImageStatus: savingImageStatus ?? this.savingImageStatus,
      deletingImageStatus: deletingImageStatus ?? this.deletingImageStatus,
      savedInspirations: savedInspirations ?? this.savedInspirations,
      gettingSavedImagesStatus: gettingSavedImagesStatus ?? this.gettingSavedImagesStatus,
      currentInspiration: currentInspiration ?? this.currentInspiration,
      additionalLoadStatus: additionalLoadStatus ?? this.additionalLoadStatus,
      outfitAiCheckStatus: outfitAiCheckStatus ?? this.outfitAiCheckStatus,
      outfitAiCheck: outfitAiCheck ?? this.outfitAiCheck,
    );
  }

  @override
  List<Object?> get props => [
        gettingImagesStatus,
        gettingSavedImagesStatus,
        savingImageStatus,
        deletingImageStatus,
        inspirationItems,
        savedInspirations,
        currentInspiration,
        additionalLoadStatus,
        outfitAiCheckStatus,
        outfitAiCheck,
      ];
}
