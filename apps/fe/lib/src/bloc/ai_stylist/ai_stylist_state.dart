import 'package:equatable/equatable.dart';
import 'package:trendo/src/domain/models/dtos/ai_stylist_dto.dart';
import 'package:trendo/src/domain/models/entities/outfit_check_entity.dart';
import 'package:trendo/src/enums/general_status_enum.dart';

class AiStylistState extends Equatable {
  const AiStylistState({
    this.gettingOutfitAiCheckStatus = GeneralStatus.initial,
    this.savingOutfitAiCheckStatus = GeneralStatus.initial,
    this.deletingOutfitAiCheckStatus = GeneralStatus.initial,
    this.gettingAllOutfitChecksStatus = GeneralStatus.initial,
    this.preparingOutfitAiCheckDtoStatus = GeneralStatus.initial,
    this.outfitAiCheckDto,
    this.outfitAiCheck,
    this.allOutfitAiChecks = const [],
  });

  final GeneralStatus gettingOutfitAiCheckStatus;
  final GeneralStatus savingOutfitAiCheckStatus;
  final GeneralStatus deletingOutfitAiCheckStatus;
  final GeneralStatus gettingAllOutfitChecksStatus;
  final GeneralStatus preparingOutfitAiCheckDtoStatus;
  final AiStylistDto? outfitAiCheckDto;
  final OutfitAiCheckEntity? outfitAiCheck;
  final List<OutfitAiCheckEntity> allOutfitAiChecks;

  AiStylistState copyWith({
    GeneralStatus? gettingOutfitAiCheckStatus,
    GeneralStatus? savingOutfitAiCheckStatus,
    GeneralStatus? deletingOutfitAiCheckStatus,
    GeneralStatus? gettingAllOutfitChecksStatus,
    GeneralStatus? preparingOutfitAiCheckDtoStatus,
    AiStylistDto? Function()? outfitAiCheckDto,
    OutfitAiCheckEntity? Function()? outfitAiCheck,
    List<OutfitAiCheckEntity>? allOutfitAiChecks,
  }) {
    return AiStylistState(
      outfitAiCheckDto: outfitAiCheckDto != null ? outfitAiCheckDto() : this.outfitAiCheckDto,
      outfitAiCheck: outfitAiCheck != null ? outfitAiCheck() : this.outfitAiCheck,
      allOutfitAiChecks: allOutfitAiChecks ?? this.allOutfitAiChecks,
      gettingOutfitAiCheckStatus: gettingOutfitAiCheckStatus ?? this.gettingOutfitAiCheckStatus,
      gettingAllOutfitChecksStatus: gettingAllOutfitChecksStatus ?? this.gettingAllOutfitChecksStatus,
      savingOutfitAiCheckStatus: savingOutfitAiCheckStatus ?? this.savingOutfitAiCheckStatus,
      deletingOutfitAiCheckStatus: deletingOutfitAiCheckStatus ?? this.deletingOutfitAiCheckStatus,
      preparingOutfitAiCheckDtoStatus: preparingOutfitAiCheckDtoStatus ?? this.preparingOutfitAiCheckDtoStatus,
    );
  }

  @override
  List<Object?> get props => [
        outfitAiCheckDto,
        outfitAiCheck,
        allOutfitAiChecks,
        gettingOutfitAiCheckStatus,
        gettingAllOutfitChecksStatus,
        savingOutfitAiCheckStatus,
        deletingOutfitAiCheckStatus,
        preparingOutfitAiCheckDtoStatus,
      ];
}
