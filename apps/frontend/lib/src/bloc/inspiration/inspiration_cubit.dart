import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_state.dart';
import 'package:trendo/src/domain/interfaces/reset_state_interface.dart';
import 'package:trendo/src/domain/models/dtos/inspiration_dto.dart';
import 'package:trendo/src/domain/repositories/inspiration_repository.dart';
import 'package:trendo/src/domain/services/logger_service.dart';
import 'package:trendo/src/enums/data_source_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';

final class InspirationCubit extends Cubit<InspirationState> implements ResetStateInterface {
  InspirationCubit({
    required InspirationRepository inspirationRepository,
  })  : _inspirationRepository = inspirationRepository,
        super(const InspirationState());

  final InspirationRepository _inspirationRepository;
  final LoggerService _loggerService = LoggerService(name: 'Inspiration Cubit');

  @override
  void resetState({bool clearStorage = true}) {
    if (clearStorage) {
      _inspirationRepository.clearInspirationStorage();
    }
    emit(const InspirationState());
  }

  Future<void> getInspirationImages([DataSource getFrom = DataSource.storage]) async {
    try {
      emit(state.copyWith(gettingImagesStatus: GeneralStatus.loading));
      final images = await _inspirationRepository.getInspirations(getFrom);
      emit(state.copyWith(inspirationItems: images, gettingImagesStatus: GeneralStatus.success));
    } catch (error) {
      _loggerService.logError(method: 'getInspirationImages', message: error.toString());
      emit(state.copyWith(gettingImagesStatus: GeneralStatus.error));
    }
  }

  Future<void> searchInspirationImages(String query) async {
    try {
      emit(state.copyWith(gettingImagesStatus: GeneralStatus.loading));
      final images = await _inspirationRepository.searchInspirations(query);
      emit(state.copyWith(inspirationItems: images, gettingImagesStatus: GeneralStatus.success));
    } catch (error) {
      _loggerService.logError(method: 'searchInspirationImages', message: error.toString());
      emit(state.copyWith(gettingImagesStatus: GeneralStatus.error));
    }
  }

  Future<void> getNextImages(String query) async {
    try {
      if (query.isEmpty && state.additionalLoadStatus != GeneralStatus.loading) {
        emit(state.copyWith(additionalLoadStatus: GeneralStatus.loading));
        final images = await _inspirationRepository.getInspirations(DataSource.server);
        images.removeWhere((e) => e.id != null);
        emit(
          state.copyWith(
            inspirationItems: [
              ...(state.inspirationItems ?? []),
              ...images,
            ],
            additionalLoadStatus: GeneralStatus.success,
          ),
        );
      }
    } catch (error) {
      _loggerService.logError(method: 'getNextImages', message: error.toString());
      emit(state.copyWith(additionalLoadStatus: GeneralStatus.error));
    }
  }

  Future<void> getSavedInspirations() async {
    try {
      emit(state.copyWith(gettingSavedImagesStatus: GeneralStatus.loading));
      final saved = await _inspirationRepository.getSavedInspirations();
      emit(state.copyWith(savedInspirations: saved, gettingSavedImagesStatus: GeneralStatus.success));
    } catch (error) {
      _loggerService.logError(method: 'getSavedInspirations', message: error.toString());
      emit(state.copyWith(gettingSavedImagesStatus: GeneralStatus.error));
    }
  }

  Future<void> saveInspiration(String image) async {
    try {
      if (state.inspirationItems != null) {
        emit(state.copyWith(savingImageStatus: GeneralStatus.loading));
        final inspirationItemsWithoutFavourite = state.inspirationItems!.where((e) => e.image != image).toList();
        emit(state.copyWith(inspirationItems: inspirationItemsWithoutFavourite));
        _inspirationRepository.setInspirationItemsToStorage(inspirationItemsWithoutFavourite);
        final saved = await _inspirationRepository.saveInspiration(image);
        final updatedSaved = List<InspirationDto>.from(state.savedInspirations)..add(saved);
        emit(
          state.copyWith(
            savedInspirations: updatedSaved,
            currentInspiration: InspirationDto(image: image, id: saved.id),
            savingImageStatus: GeneralStatus.success,
          ),
        );
      }
    } catch (error) {
      _loggerService.logError(method: 'saveInspiration', message: error.toString());
      emit(state.copyWith(savingImageStatus: GeneralStatus.error));
    }
  }

  Future<void> deleteInspiration(InspirationDto entity) async {
    if (entity.id != null) {
      try {
        emit(state.copyWith(deletingImageStatus: GeneralStatus.loading));
        await _inspirationRepository.deleteInspiration(entity.id!);
        final updatedSaved = List<InspirationDto>.from(state.savedInspirations)..removeWhere((e) => e.id == entity.id);
        final updatedItems = List<InspirationDto>.from(state.inspirationItems ?? []);
        emit(
          state.copyWith(
            savedInspirations: updatedSaved,
            inspirationItems: updatedItems,
            currentInspiration: InspirationDto(image: entity.image, id: null),
            deletingImageStatus: GeneralStatus.success,
          ),
        );
      } catch (error) {
        _loggerService.logError(method: 'deleteInspiration', message: error.toString());
        emit(state.copyWith(deletingImageStatus: GeneralStatus.error));
      }
    }
  }

  void setCurrentInspiration(InspirationDto entity) {
    emit(state.copyWith(
      showSavedInspirationTab: true,
      currentInspiration: entity,
    ));
  }

  Future<void> inspirationCheck() async {
    emit(state.copyWith(outfitAiCheckStatus: GeneralStatus.loading));
    try {
      final check = await _inspirationRepository.inspirationCheck(state.currentInspiration!.image);
      emit(state.copyWith(
        outfitAiCheck: check,
        outfitAiCheckStatus: check != null ? GeneralStatus.success : GeneralStatus.error,
      ));
    } catch (error) {
      _loggerService.logError(method: 'inspirationCheck', message: error.toString());
      emit(state.copyWith(outfitAiCheckStatus: GeneralStatus.error));
    }
  }
}
