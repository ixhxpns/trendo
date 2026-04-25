import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_state.dart';
import 'package:trendo/src/domain/interfaces/reset_state_interface.dart';
import 'package:trendo/src/domain/models/dtos/ai_stylist_dto.dart';
import 'package:trendo/src/domain/models/entities/outfit_check_entity.dart';
import 'package:trendo/src/domain/repositories/ai_stylist_repository.dart';
import 'package:trendo/src/domain/services/logger_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';

final class AiStylistCubit extends Cubit<AiStylistState> implements ResetStateInterface {
  AiStylistCubit({
    required AiStylistRepository aiStylistRepository,
  })  : _aiStylistRepository = aiStylistRepository,
        super(const AiStylistState());

  final AiStylistRepository _aiStylistRepository;
  final LoggerService _loggerService = LoggerService(name: 'Ai Stylist Cubit');

  @override
  void resetState({bool clearStorage = true}) {
    emit(const AiStylistState());
  }

  Future<void> getNewImage({required bool fromCamera}) async {
    try {
      emit(state.copyWith(preparingOutfitAiCheckDtoStatus: GeneralStatus.loading));
      final newImage = await _aiStylistRepository.selectImage(fromCamera);
      final dto = state.outfitAiCheckDto != null ? state.outfitAiCheckDto!.copyWith(image: newImage) : AiStylistDto(image: newImage);
      emit(state.copyWith(
        outfitAiCheckDto: () => dto,
        preparingOutfitAiCheckDtoStatus: newImage != null ? GeneralStatus.success : GeneralStatus.initial,
      ));
    } catch (error) {
      _loggerService.logError(method: 'getNewImage', message: error.toString());
      emit(state.copyWith(preparingOutfitAiCheckDtoStatus: GeneralStatus.error));
    }
  }

  Future<void> getAiStylistCheck() async {
    try {
      emit(state.copyWith(gettingOutfitAiCheckStatus: GeneralStatus.loading));
      final dto = state.outfitAiCheckDto;
      if (dto == null || dto.image == null || dto.occasionId == null) {
        emit(state.copyWith(gettingOutfitAiCheckStatus: GeneralStatus.error));
        return;
      }
      final newCheck = await _aiStylistRepository.getAiStylistCheck(dto);
      emit(state.copyWith(
        outfitAiCheck: () => newCheck,
        gettingOutfitAiCheckStatus: newCheck != null ? GeneralStatus.success : GeneralStatus.error,
        outfitAiCheckDto: () => null,
      ));
    } catch (error) {
      _loggerService.logError(method: 'getAiStylistCheck', message: error.toString());
      emit(state.copyWith(gettingOutfitAiCheckStatus: GeneralStatus.error));
    }
  }

  Future<void> saveOutfitCheck() async {
    try {
      emit(state.copyWith(savingOutfitAiCheckStatus: GeneralStatus.loading));
      final saved = await _aiStylistRepository.saveOutfitCheck(state.outfitAiCheck!);
      if (saved != null) {
        emit(state.copyWith(
          savingOutfitAiCheckStatus: GeneralStatus.success,
          allOutfitAiChecks: [...state.allOutfitAiChecks..add(saved)],
        ));
      } else {
        emit(state.copyWith(savingOutfitAiCheckStatus: GeneralStatus.error));
      }
    } catch (error) {
      _loggerService.logError(method: 'saveOutfitCheck', message: error.toString());
      emit(state.copyWith(savingOutfitAiCheckStatus: GeneralStatus.error));
    }
  }

  Future<void> deleteOutfitCheck() async {
    try {
      emit(state.copyWith(deletingOutfitAiCheckStatus: GeneralStatus.loading));
      emit(state.copyWith(
        deletingOutfitAiCheckStatus: GeneralStatus.success,
        allOutfitAiChecks: [...state.allOutfitAiChecks..remove(state.outfitAiCheck)],
      ));
      await _aiStylistRepository.deleteOutfitCheck(state.outfitAiCheck!.id!);
    } catch (error) {
      _loggerService.logError(method: 'deleteOutfitCheck', message: error.toString());
      emit(state.copyWith(deletingOutfitAiCheckStatus: GeneralStatus.error));
    }
  }

  Future<void> getAllOutfitChecks() async {
    try {
      final list = await _aiStylistRepository.getAllOutfitChecks();
      emit(state.copyWith(
        allOutfitAiChecks: list,
        gettingAllOutfitChecksStatus: list != null ? GeneralStatus.success : GeneralStatus.initial,
      ));
    } catch (error) {
      _loggerService.logError(method: 'getAllOutfitChecks', message: error.toString());
      emit(state.copyWith(gettingAllOutfitChecksStatus: GeneralStatus.error));
    }
  }

  AiStylistDto? get outfitAiCheckDto => state.outfitAiCheckDto;
  set outfitAiCheckDto(AiStylistDto? dto) => emit(state.copyWith(outfitAiCheckDto: () => dto));

  OutfitAiCheckEntity? get outfitAiCheck => state.outfitAiCheck;
  set outfitAiCheck(OutfitAiCheckEntity? outfitCheck) => emit(state.copyWith(outfitAiCheck: () => outfitCheck));

  Future<void> getNonAuthAiStylistCheck() async {
    emit(state.copyWith(gettingOutfitAiCheckStatus: GeneralStatus.loading));
    try {
      final dto = state.outfitAiCheckDto;
      if (dto == null || dto.image == null || dto.occasionId == null) {
        emit(state.copyWith(gettingOutfitAiCheckStatus: GeneralStatus.error));
        return;
      }
      final newCheck = await _aiStylistRepository.getNonAuthAiStylistCheck(dto);
      emit(state.copyWith(
        outfitAiCheck: () => newCheck,
        gettingOutfitAiCheckStatus: newCheck != null ? GeneralStatus.success : GeneralStatus.error,
        outfitAiCheckDto: () => null,
      ));
    } catch (error) {
      _loggerService.logError(method: 'getNonAuthAiStylistCheck', message: error.toString());
      emit(state.copyWith(gettingOutfitAiCheckStatus: GeneralStatus.error));
    }
  }

  Future<void> loadSavedOutfitChecks() async {
    emit(state.copyWith(gettingOutfitAiCheckStatus: GeneralStatus.loading));
    try {
      final savedCheck = await _aiStylistRepository.getSavedOutfitChecks();
      emit(state.copyWith(
        allOutfitAiChecks: savedCheck != null ? [savedCheck] : [],
        gettingAllOutfitChecksStatus: GeneralStatus.success,
      ));
    } catch (error) {
      _loggerService.logError(method: 'loadSavedOutfitChecks', message: error.toString());
      emit(state.copyWith(gettingOutfitAiCheckStatus: GeneralStatus.error));
    }
  }
}
