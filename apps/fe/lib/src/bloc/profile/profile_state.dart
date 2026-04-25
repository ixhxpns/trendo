import 'package:equatable/equatable.dart';
import 'package:trendo/src/domain/models/dtos/calendar_outfit_dto.dart';
import 'package:trendo/src/domain/models/entities/calendar_outfit_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_statistics_entity.dart';
import 'package:trendo/src/domain/models/entities/weather_entity.dart';
import 'package:trendo/src/enums/general_status_enum.dart';

class ProfileState extends Equatable {
  const ProfileState({
    this.myProfile,
    this.children = const [],
    this.currentProfile,
    this.weather,
    this.calendarOutfits,
    this.calendarOutfitDto,
    this.statistics,
    this.gettingMyProfileStatus = GeneralStatus.initial,
    this.gettingCurrentProfileStatus = GeneralStatus.initial,
    this.updatingProfileStatus = GeneralStatus.initial,
    this.deletingProfileStatus = GeneralStatus.initial,
    this.savingCalendarOutfitStatus = GeneralStatus.initial,
    this.deletingCalendarOutfitStatus = GeneralStatus.initial,
    this.creatingChildProfileStatus = GeneralStatus.initial,
    this.updatingChildProfileStatus = GeneralStatus.initial,
    this.switchingCurrentProfileStatus = GeneralStatus.initial,
  });

  final ProfileEntity? myProfile; // main (parent) profile
  final List<ProfileEntity> children;
  final ProfileEntity? currentProfile; // parent or child profile
  final WeatherEntity? weather;
  final List<CalendarOutfitEntity>? calendarOutfits;
  final CalendarOutfitDto? calendarOutfitDto;
  final ProfileStatisticsEntity? statistics;
  final GeneralStatus gettingMyProfileStatus;
  final GeneralStatus gettingCurrentProfileStatus;
  final GeneralStatus updatingProfileStatus;
  final GeneralStatus deletingProfileStatus;
  final GeneralStatus savingCalendarOutfitStatus;
  final GeneralStatus deletingCalendarOutfitStatus;
  final GeneralStatus creatingChildProfileStatus;
  final GeneralStatus updatingChildProfileStatus;
  final GeneralStatus switchingCurrentProfileStatus;

  ProfileState copyWith({
    ProfileEntity? myProfile,
    ProfileEntity? currentProfile,
    List<ProfileEntity>? children,
    WeatherEntity? weather,
    List<CalendarOutfitEntity>? calendarOutfits,
    CalendarOutfitDto? Function()? calendarOutfitDto,
    ProfileStatisticsEntity? statistics,
    GeneralStatus? gettingMyProfileStatus,
    GeneralStatus? gettingCurrentProfileStatus,
    GeneralStatus? updatingProfileStatus,
    GeneralStatus? deletingProfileStatus,
    GeneralStatus? savingCalendarOutfitStatus,
    GeneralStatus? deletingCalendarOutfitStatus,
    GeneralStatus? creatingChildProfileStatus,
    GeneralStatus? updatingChildProfileStatus,
    GeneralStatus? switchingCurrentProfileStatus,
  }) {
    return ProfileState(
      myProfile: myProfile ?? this.myProfile,
      currentProfile: currentProfile ?? this.currentProfile,
      children: children ?? this.children,
      weather: weather ?? this.weather,
      calendarOutfits: calendarOutfits ?? this.calendarOutfits,
      calendarOutfitDto: calendarOutfitDto != null ? calendarOutfitDto() : this.calendarOutfitDto,
      statistics: statistics ?? this.statistics,
      gettingMyProfileStatus: gettingMyProfileStatus ?? this.gettingMyProfileStatus,
      gettingCurrentProfileStatus: gettingCurrentProfileStatus ?? this.gettingCurrentProfileStatus,
      updatingProfileStatus: updatingProfileStatus ?? this.updatingProfileStatus,
      deletingProfileStatus: deletingProfileStatus ?? this.deletingProfileStatus,
      savingCalendarOutfitStatus: savingCalendarOutfitStatus ?? this.savingCalendarOutfitStatus,
      deletingCalendarOutfitStatus: deletingCalendarOutfitStatus ?? this.deletingCalendarOutfitStatus,
      creatingChildProfileStatus: creatingChildProfileStatus ?? this.creatingChildProfileStatus,
      updatingChildProfileStatus: updatingChildProfileStatus ?? this.updatingChildProfileStatus,
      switchingCurrentProfileStatus: switchingCurrentProfileStatus ?? this.switchingCurrentProfileStatus,
    );
  }

  @override
  List<Object?> get props => [
        myProfile,
        currentProfile,
        children,
        weather,
        calendarOutfits,
        calendarOutfitDto,
        statistics,
        gettingMyProfileStatus,
        gettingCurrentProfileStatus,
        updatingProfileStatus,
        deletingProfileStatus,
        savingCalendarOutfitStatus,
        deletingCalendarOutfitStatus,
        creatingChildProfileStatus,
        updatingChildProfileStatus,
        switchingCurrentProfileStatus,
      ];
}
