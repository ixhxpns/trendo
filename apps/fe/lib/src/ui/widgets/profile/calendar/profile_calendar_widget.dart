import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/constants/general_constants.dart';
import 'package:trendo/src/domain/models/entities/calendar_outfit_entity.dart';
import 'package:trendo/src/domain/models/entities/profile_entity.dart';
import 'package:trendo/src/domain/models/entities/weather_forecast_entity.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/gender_mixin.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';

final class ProfileCalendarWidget extends StatefulWidget {
  const ProfileCalendarWidget({
    super.key,
    required this.weatherForecast,
    required this.calendarOutfits,
    required this.profile,
  });

  final List<WeatherForecastEntity?> weatherForecast;
  final List<CalendarOutfitEntity?> calendarOutfits;
  final ProfileEntity profile;

  @override
  State<ProfileCalendarWidget> createState() => _ProfileCalendarWidgetState();
}

final class _ProfileCalendarWidgetState extends State<ProfileCalendarWidget> with AutomaticKeepAliveClientMixin {
  int selectedDayIndex = 0;
  final PageController _pageController = PageController();
  late List<DateTime> weekDays;

  @override
  void initState() {
    super.initState();
    _initWeekDays();
  }

  void _initWeekDays() {
    DateTime now = DateTime.now();
    DateTime startOfWeek = DateTime.now();
    weekDays = List.generate(
      7,
      (index) => startOfWeek.add(Duration(days: index)),
    );
    selectedDayIndex = now.difference(startOfWeek).inDays;
  }

  void _selectDay(int index) {
    setState(() {
      selectedDayIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  void _onPageChanged(int index) {
    setState(() {
      selectedDayIndex = index;
    });
  }

  void _openNewOutfitBottomSheet(DateTime day) {
    OverlayService.showBottomSheet(context: context, children: [_AddOutfitBottomSheetWidget(date: day)]);
  }

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final WeatherForecastEntity? weather = widget.weatherForecast.isNotEmpty ? widget.weatherForecast[selectedDayIndex] : null;
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.only(left: CustomLayoutPadding.defaultScreenPadding.left, top: 16, right: CustomLayoutPadding.defaultScreenPadding.left, bottom: 12),
          child: weather != null
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Text(
                            DateFormat('EEE, MMM d').format(weather.date),
                            style: Theme.of(context).extension<CustomTextThemeExtension>()?.dateStyle.copyWith(color: AppColors.gray),
                          ),
                          Row(
                            spacing: 4,
                            children: [
                              // SvgPicture.asset(AppIcons.sun),
                              Image.network(weather.icon, width: 30, height: 30, fit: BoxFit.cover),
                              Text(
                                '${weather.minTemperature} / ${weather.maxTemperature} °C',
                                style: Theme.of(context).extension<CustomTextThemeExtension>()?.label,
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                    // It doesn't needed for now. We maybe remove it later
                    // ConstrainedBox(
                    //   constraints: BoxConstraints(maxWidth: 100, maxHeight: 30),
                    //   child: FilledButton(
                    //     onPressed: () {},
                    //     style: FilledButton.styleFrom(
                    //       backgroundColor: AppColors.white,
                    //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    //       visualDensity: const VisualDensity(vertical: -4, horizontal: -4),
                    //       padding: EdgeInsets.zero,
                    //     ),
                    //     child: Text(
                    //       context.l10n.seeAllDates,
                    //       style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.onyx),
                    //     ),
                    //   ),
                    // ),
                  ],
                )
              : const SizedBox(),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 4, right: 20, left: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final isSelected = index == selectedDayIndex;
              final day = weekDays[index];
              return GestureDetector(
                onTap: () => _selectDay(index),
                child: Column(
                  children: [
                    Text(
                      DateFormat.E('en_US').format(day),
                      style: Theme.of(context).extension<CustomTextThemeExtension>()?.dateStyle,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isSelected ? Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightJet : Colors.transparent,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        day.day.toString(),
                        style: TextStyle(
                          color: isSelected ? Theme.of(context).extension<IconColorsThemeExtension>()?.darkJetLightWhite : Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightJet,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            itemCount: 7,
            itemBuilder: (context, index) {
              final day = weekDays[index];
              List<CalendarOutfitEntity?> outfits;
              outfits = widget.calendarOutfits
                  .where(
                    (outfit) => DateFormat(GeneralConstants.defaultDateFormat).format(outfit!.wearAt) == DateFormat(GeneralConstants.defaultDateFormat).format(day),
                  )
                  .toList();
              final List<Widget> outfitWidgets = [];
              if (outfits.isNotEmpty) {
                for (var outfit in outfits) {
                  outfitWidgets.add(_ProfileOutfitCalendarCardWidget(profile: widget.profile, day: day, outfit: outfit));
                }
              } else {
                outfitWidgets.add(_ProfileOutfitCalendarCardWidget.addButton(profile: widget.profile, day: day, onTap: () => _openNewOutfitBottomSheet(day)));
              }
              return ListView(
                children: [
                  ...outfitWidgets,
                  const SizedBox(height: 16),
                  outfits.isNotEmpty
                      ? Padding(
                          padding: EdgeInsets.only(
                            left: CustomLayoutPadding.defaultScreenLargePadding.left,
                            right: CustomLayoutPadding.defaultScreenLargePadding.right,
                            bottom: 10,
                          ),
                          child: OutlinedButton.icon(
                            onPressed: () => _openNewOutfitBottomSheet(day),
                            icon: const Icon(Icons.add),
                            label: Text(context.l10n.addAnotherOutfitForToday),
                          ),
                        )
                      : const SizedBox(),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}

final class _ProfileOutfitCalendarCardWidget extends StatelessWidget with GenderMixin {
  const _ProfileOutfitCalendarCardWidget({
    required this.profile,
    required this.day,
    required this.outfit,
  })  : _isAddCard = false,
        onTap = null;

  const _ProfileOutfitCalendarCardWidget.addButton({
    required this.profile,
    required this.day,
    required this.onTap,
  })  : _isAddCard = true,
        outfit = null;

  final ProfileEntity profile;
  final DateTime day;
  final bool _isAddCard;
  final void Function()? onTap;
  final CalendarOutfitEntity? outfit;

  @override
  Widget build(BuildContext context) {
    final Widget addOutfitContainer = GestureDetector(
      onTap: onTap,
      child: DottedBorder(
        dashPattern: [9, 4],
        strokeWidth: 1,
        color: Theme.of(context).extension<IconColorsThemeExtension>()!.darkWhiteLightNight!,
        borderType: BorderType.RRect,
        borderPadding: const EdgeInsets.all(2),
        radius: const Radius.circular(8),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: [
              Icon(
                Icons.add,
                color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNight,
              ),
              SizedBox(
                width: 100,
                child: Text(
                  '${context.l10n.planOutfitFor} this day',
                  style: TextStyle(color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNight, fontSize: 14, fontWeight: FontWeight.w600),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(left: 24, top: 12, right: 24),
      child: AspectRatio(
        aspectRatio: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400, maxHeight: 400),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light ? AppColors.white : AppColors.dark2500,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(style: BorderStyle.solid, color: Theme.of(context).brightness == Brightness.light ? AppColors.flashWhite : AppColors.dark2300, width: 1),
            ),
            padding: const EdgeInsets.all(16),
            alignment: Alignment.center,
            child: _isAddCard
                ? addOutfitContainer
                : Container(
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      color: Theme.of(context).brightness == Brightness.light ? AppColors.flashWhite : AppColors.dark2300,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        spacing: 10,
                        children: [
                          Expanded(
                            child: Container(
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                color: Theme.of(context).extension<IconColorsThemeExtension>()?.dark2500LightWhite,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: Image(
                                      image: outfit == null ? AssetImage(getMannikinByGender(profile.gender)) : NetworkImage(outfit!.outfit.image!),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                color: Theme.of(context).extension<IconColorsThemeExtension>()?.dark2500LightWhite,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: EdgeInsets.all(12),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    spacing: 2,
                                    children: [
                                      Chip(
                                        backgroundColor: Theme.of(context).brightness == Brightness.light ? AppColors.jet : AppColors.darkBlue400,
                                        label: Text('${context.l10n.occasion}:'),
                                        labelStyle: const TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.w500),
                                        labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                                        visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                                        padding: EdgeInsets.zero,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      ),
                                      Text(
                                        '${outfit!.occasion.name} (${outfit!.occasion.description})',
                                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkLight500LightJet),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    spacing: 2,
                                    children: [
                                      Chip(
                                        backgroundColor: Theme.of(context).brightness == Brightness.light ? AppColors.jet : AppColors.darkBlue400,
                                        label: Text('${context.l10n.wears}:'),
                                        labelStyle: const TextStyle(color: AppColors.white, fontSize: 12, fontWeight: FontWeight.w500),
                                        labelPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                                        visualDensity: const VisualDensity(horizontal: -4, vertical: -4),
                                        padding: EdgeInsets.zero,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                      ),
                                      RichText(
                                        text: TextSpan(
                                          text: '${context.l10n.youWoreThisLook} ',
                                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkLight500LightJet),
                                          children: [
                                            TextSpan(
                                                text: context.l10n.certainTimes(outfit!.outfit.numberOfWears),
                                                style: TextStyle(fontWeight: FontWeight.w600, color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkLight500LightJet)),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    spacing: 8,
                                    children: [
                                      Expanded(
                                        child: IconButton(
                                          onPressed: () {},
                                          icon: SvgPicture.asset(
                                            AppIcons.sparkle,
                                            width: 20,
                                            height: 20,
                                          ),
                                          style: IconButton.styleFrom(
                                            backgroundColor: AppColors.blue,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            padding: EdgeInsets.zero,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: IconButton(
                                          onPressed: () => context.read<ProfileCubit>().deleteOutfitFromCalendar(outfit!.id),
                                          icon: SvgPicture.asset(
                                            AppIcons.trash,
                                            colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
                                            width: 20,
                                            height: 20,
                                          ),
                                          style: IconButton.styleFrom(
                                            backgroundColor: AppColors.red,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                            padding: EdgeInsets.zero,
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

final class _AddOutfitBottomSheetWidget extends StatelessWidget {
  const _AddOutfitBottomSheetWidget({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(bottom: 16),
          child: Text('${context.l10n.planOutfitFor} ${DateFormat('MMM d').format(date)}', style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
        ),
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
          child: FilledButton.icon(
            onPressed: () {
              // context.read<ProfileCubit>().setCalendarOutfitDto(init: true, date: date);
              context.pop();
              context.pushNamed(AppRouterLinks.wardrobeNewOutfit.name, queryParameters: {'date': date.millisecondsSinceEpoch.toString()});
            },
            icon: const Icon(Icons.add, color: AppColors.white),
            label: Text(context.l10n.newOutfit),
          ),
        ),
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(top: 12, bottom: 24),
          child: FilledButton.icon(
            onPressed: () {
              context.read<ProfileCubit>().setCalendarOutfitDto(init: true, date: date.millisecondsSinceEpoch);
              context.pop();
              context.pushNamed(AppRouterLinks.profileOutfits.name);
            },
            icon: SvgPicture.asset(
              AppIcons.tabWardrobeSelected,
              colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
              width: 20,
              height: 20,
            ),
            label: Text(context.l10n.chooseOneOfYours),
          ),
        ),
      ],
    );
  }
}
