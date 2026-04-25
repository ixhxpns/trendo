import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/domain/models/dtos/calendar_outfit_dto.dart';
import 'package:trendo/src/domain/models/dtos/update_child_profile_dto.dart';
import 'package:trendo/src/domain/models/dtos/new_password_dto.dart';
import 'package:trendo/src/domain/models/dtos/profile_update_dto.dart';
import 'package:trendo/src/domain/models/exceptions/custom_http_exception.dart';
import 'package:trendo/src/domain/repositories/profile_repository.dart';
import 'package:trendo/src/domain/services/logger_service.dart';
import 'package:trendo/src/enums/data_source_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/domain/interfaces/reset_state_interface.dart';

final class ProfileCubit extends Cubit<ProfileState> implements ResetStateInterface {
  ProfileCubit({required ProfileRepository profileRepository})
      : _profileRepository = profileRepository,
        super(const ProfileState());

  final ProfileRepository _profileRepository;
  final LoggerService _logger = LoggerService(name: 'Profile Cubit');

  @override
  void resetState({bool clearStorage = true}) {
    if (clearStorage) {
      _profileRepository.clearProfileStorage();
    }
    emit(const ProfileState());
  }

  Future<void> getCurrentProfile({DataSource getFrom = DataSource.server, bool getParentAlso = false}) async {
    try {
      emit(state.copyWith(gettingCurrentProfileStatus: GeneralStatus.loading));
      final profile = await _profileRepository.getProfile(getFrom);
      if (profile.isChild) {
        emit(state.copyWith(currentProfile: profile, gettingCurrentProfileStatus: GeneralStatus.success));
        if (getParentAlso) {
          await getMyProfile();
        }
      } else {
        emit(state.copyWith(currentProfile: profile, myProfile: profile, gettingCurrentProfileStatus: GeneralStatus.success));
      }
    } catch (error) {
      _logger.logError(method: 'getCurrentProfile', message: error.toString());
      emit(state.copyWith(gettingCurrentProfileStatus: GeneralStatus.error));
    }
  }

  Future<void> getMyProfile([DataSource getFrom = DataSource.server]) async {
    try {
      emit(state.copyWith(gettingMyProfileStatus: GeneralStatus.loading));
      final profile = await _profileRepository.getMe(getFrom);
      emit(state.copyWith(myProfile: profile, gettingMyProfileStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'getMyProfile', message: error.toString());
      emit(state.copyWith(gettingMyProfileStatus: GeneralStatus.error));
    }
  }

  Future<void> updateProfile(ProfileUpdateDto profileDto) async {
    try {
      emit(state.copyWith(updatingProfileStatus: GeneralStatus.loading));
      final profile = await _profileRepository.updateProfile(profileDto);
      if (profile.isChild) {
        final children = await _profileRepository.getChildren(DataSource.storage);
        emit(state.copyWith(currentProfile: profile, children: children, updatingProfileStatus: GeneralStatus.success));
      } else {
        emit(state.copyWith(currentProfile: profile, myProfile: profile, updatingProfileStatus: GeneralStatus.success));
      }
    } catch (error) {
      _logger.logError(method: 'updateProfile', message: error.toString());
      emit(state.copyWith(updatingProfileStatus: GeneralStatus.error));
    }
  }

  Future<void> deleteProfile() async {
    try {
      emit(state.copyWith(deletingProfileStatus: GeneralStatus.loading));
      await _profileRepository.deleteProfile();
      emit(state.copyWith(deletingProfileStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'deleteProfile', message: error.toString());
      emit(state.copyWith(deletingProfileStatus: GeneralStatus.error));
    }
  }

  Future<void> changePassword(NewPasswordDto passwordDto) async {
    try {
      emit(state.copyWith(updatingProfileStatus: GeneralStatus.loading));
      await _profileRepository.changePassword(passwordDto);
      emit(state.copyWith(updatingProfileStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'changePassword', message: error.toString());
      emit(state.copyWith(updatingProfileStatus: GeneralStatus.error));
    }
  }

  Future<void> getWeather({int? fromDate, int? toDate}) async {
    try {
      final DateTime today = DateTime.now();
      fromDate ??= today.millisecondsSinceEpoch;
      toDate ??= today.add(const Duration(days: 6)).millisecondsSinceEpoch;
      final weatherForecast = await _profileRepository.getWeatherForecast(from: fromDate, to: toDate);
      emit(state.copyWith(weather: weatherForecast));
    } catch (error) {
      _logger.logError(method: 'getWeather', message: error.toString());
    }
  }

  Future<void> getCalendarOutfits() async {
    try {
      final calendarOutfits = await _profileRepository.getCalendarOutfits(DateTime.now().millisecondsSinceEpoch);
      emit(state.copyWith(calendarOutfits: calendarOutfits));
    } catch (error) {
      _logger.logError(method: 'getCalendarOutfits', message: error.toString());
    }
  }

  void setCalendarOutfitDto({int? outfitId, int? occasionId, int? date, bool init = false, bool clear = false}) {
    if (clear) {
      emit(state.copyWith(calendarOutfitDto: () => null, savingCalendarOutfitStatus: GeneralStatus.initial, deletingCalendarOutfitStatus: GeneralStatus.initial));
      return;
    }
    final calendarOutfitDto = init || state.calendarOutfitDto == null
        ? CalendarOutfitDto(
            outfitId: outfitId,
            occasionId: occasionId,
            wearAt: date,
          )
        : state.calendarOutfitDto!.copyWith(
            outfitId: outfitId,
            occasionId: occasionId,
            wearAt: date,
          );
    emit(state.copyWith(calendarOutfitDto: () => calendarOutfitDto));
  }

  Future<void> addOutfitToCalendar() async {
    try {
      emit(state.copyWith(savingCalendarOutfitStatus: GeneralStatus.loading));
      await _profileRepository.addOutfitToCalendar(state.calendarOutfitDto!);
      emit(state.copyWith(savingCalendarOutfitStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'addOutfitToCalendar', message: error.toString());
      emit(state.copyWith(savingCalendarOutfitStatus: GeneralStatus.error));
    }
  }

  Future<void> deleteOutfitFromCalendar(int outfitId) async {
    if (state.deletingCalendarOutfitStatus == GeneralStatus.loading) return;
    try {
      emit(state.copyWith(deletingCalendarOutfitStatus: GeneralStatus.loading));
      await _profileRepository.deleteOutfitFromCalendar(outfitId);
      final outfits = state.calendarOutfits!.where((outfit) => outfit.id != outfitId).toList();
      emit(state.copyWith(deletingCalendarOutfitStatus: GeneralStatus.success, calendarOutfits: outfits));
    } catch (error) {
      _logger.logError(method: 'deleteOutfitFromCalendar', message: error.toString());
      emit(state.copyWith(deletingCalendarOutfitStatus: GeneralStatus.error));
    }
  }

  Future<void> getAllStatistics() async {
    try {
      final statistics = await _profileRepository.getAllStatistics();
      emit(state.copyWith(statistics: statistics));
    } catch (error) {
      _logger.logError(method: 'getAllStatistics', message: error.toString());
    }
  }

  Future<void> getChildren() async {
    try {
      final children = await _profileRepository.getChildren();
      emit(state.copyWith(children: children));
    } catch (error) {
      _logger.logError(method: 'getChildren', message: error.toString());
    }
  }

  Future<void> createChild(UpdateChildProfileDto body) async {
    try {
      emit(state.copyWith(creatingChildProfileStatus: GeneralStatus.loading));
      final childId = await _profileRepository.createChild(body);
      await _profileRepository.signInAsChild(childId);
      emit(state.copyWith(creatingChildProfileStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'createChild', message: error.toString());
      if (error is CustomHttpException && error.details == HttpStatus.forbidden.toString()) {
        emit(state.copyWith(creatingChildProfileStatus: GeneralStatus.forbidden));
      } else {
        emit(state.copyWith(creatingChildProfileStatus: GeneralStatus.error));
      }
    }
  }

  Future<void> updateChild(int childId, UpdateChildProfileDto childDto) async {
    try {
      emit(state.copyWith(updatingChildProfileStatus: GeneralStatus.loading));
      final profile = await _profileRepository.updateChild(childId, childDto);
      emit(state.copyWith(myProfile: profile, updatingChildProfileStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'updateChild', message: error.toString());
      emit(state.copyWith(updatingChildProfileStatus: GeneralStatus.error));
    }
  }

  Future<void> setChildAsCurrentProfile(int childId) async {
    try {
      emit(state.copyWith(switchingCurrentProfileStatus: GeneralStatus.loading));
      await Future.delayed(const Duration(seconds: 1));
      await _profileRepository.signInAsChild(childId);
      emit(state.copyWith(switchingCurrentProfileStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'setChildAsCurrentProfile', message: error.toString());
      emit(state.copyWith(switchingCurrentProfileStatus: GeneralStatus.error));
    }
  }

  Future<void> setParentAsCurrentProfile() async {
    try {
      emit(state.copyWith(switchingCurrentProfileStatus: GeneralStatus.loading));
      await Future.delayed(const Duration(seconds: 1));
      await _profileRepository.removeSelectedChild();
      emit(state.copyWith(switchingCurrentProfileStatus: GeneralStatus.success));
    } catch (error) {
      _logger.logError(method: 'setParentAsCurrentProfile', message: error.toString());
      emit(state.copyWith(switchingCurrentProfileStatus: GeneralStatus.error));
    }
  }

  Future<void> setNewProfileImage({required bool fromCamera}) async {
    final imagePath = await _profileRepository.selectProfileImage(fromCamera);
    if (imagePath != null) {
      updateProfile(ProfileUpdateDto(profileImage: imagePath));
    }
  }

  Future<void> setNewProfileFullHeightImage({required bool fromCamera}) async {
    final imagePath = await _profileRepository.selectProfileImage(fromCamera);
    if (imagePath != null) {
     await updateProfile(ProfileUpdateDto(fullHeightPhoto: imagePath));
    }
  }

  // Init screen states

  Future<void> initProfileOverviewScreenState() async {
    await getCurrentProfile(getParentAlso: true);
    getCalendarOutfits();
    getWeather();
    getAllStatistics();
    if (state.myProfile != null && state.myProfile!.subscription != null) {
      getChildren();
    }
  }

  void initProfileOutfitScreenState() {
    emit(state.copyWith(
      savingCalendarOutfitStatus: GeneralStatus.initial,
      deletingCalendarOutfitStatus: GeneralStatus.initial,
    ));
  }
}
