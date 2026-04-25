import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/inspiration/inspiration_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/profile/profile_state.dart';
import 'package:trendo/src/domain/models/entities/profile_entity.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/image_picker/image_picker_bottom_sheet_widget.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/profile/show_avatar_bottom_sheet.dart';
import 'package:trendo/src/ui/widgets/profile/calendar/profile_calendar_widget.dart';
import 'package:trendo/src/ui/widgets/profile/insights/profile_insights_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';

final class ProfileOverviewScreen extends StatelessWidget {
  const ProfileOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<ProfileCubit>().initProfileOverviewScreenState();
    return BlocListener<ProfileCubit, ProfileState>(
      listenWhen: (previous, current) =>
          previous.savingCalendarOutfitStatus != current.savingCalendarOutfitStatus || previous.deletingCalendarOutfitStatus != current.deletingCalendarOutfitStatus,
      listener: (context, state) {
        if (state.deletingCalendarOutfitStatus == GeneralStatus.success) {
          OverlayService.showToastNotification(message: context.l10n.yourOutfitDeletedFromCalendar, type: ToastificationType.success);
        } else if (state.savingCalendarOutfitStatus == GeneralStatus.success) {
          context.read<ProfileCubit>().getCalendarOutfits();
          final date = DateTime.fromMillisecondsSinceEpoch(state.calendarOutfitDto!.wearAt!);
          OverlayService.showToastNotification(
            message: '${context.l10n.youAddedNewOutfitFor} ${DateFormat('MMM d').format(date)}',
            type: ToastificationType.success,
          );
          context.read<ProfileCubit>().setCalendarOutfitDto(clear: true);
        }
      },
      child: DefaultTabController(
        length: 2,
        initialIndex: 0,
        child: Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  color: Theme.of(context).brightness == Brightness.light ? null : AppColors.dark2400,
                  padding: CustomLayoutPadding.defaultScreenLargePadding,
                  child: BlocBuilder<ProfileCubit, ProfileState>(
                    buildWhen: (previous, current) =>
                        previous.currentProfile != current.currentProfile ||
                        previous.weather != current.weather ||
                        previous.updatingProfileStatus != current.updatingProfileStatus,
                    builder: (context, state) {
                      if (state.currentProfile != null) {
                        final ProfileEntity profile = state.currentProfile!;
                        final iconColor = Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNull;
                        final ColorFilter? iconFilter = iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null;
                        return Row(
                          spacing: 16,
                          children: [
                            SizedBox(
                              width: 80,
                              height: 80,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  GestureDetector(
                                    child: CircleAvatar(
                                      backgroundColor: AppColors.malibu,
                                      backgroundImage: profile.avatar != null ? NetworkImage(profile.avatar!) : null,
                                      child: profile.avatar == null ? SvgPicture.asset(AppIcons.avatar) : null,
                                    ),
                                    onTap: () {
                                      if (profile.avatar != null) {
                                        OverlayService.showBottomSheet(context: context, children: [
                                          ShowAvatarBottomSheet(
                                            imageUrl: profile.avatar!,
                                          ),
                                        ]);
                                      } else {
                                        OverlayService.showBottomSheet(context: context, children: [
                                          ImagePickerBottomSheetWidget(
                                            title: context.l10n.changeAvatar,
                                            onTakePhoto: () => context.read<ProfileCubit>().setNewProfileImage(fromCamera: true),
                                            onPickFromGallery: () => context.read<ProfileCubit>().setNewProfileImage(fromCamera: false),
                                          )
                                        ]);
                                      }
                                    },
                                  ),
                                  Positioned(
                                    width: 24,
                                    height: 24,
                                    right: 0,
                                    bottom: 0,
                                    child: profile.subscription != null || profile.isChild
                                        ? GestureDetector(
                                            onTap: () => OverlayService.showBottomSheet(context: context, children: [_AccountListBottomSheetWidget()]),
                                            child: DecoratedBox(
                                              decoration: const BoxDecoration(
                                                color: AppColors.jet,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Padding(
                                                padding: const EdgeInsets.all(2),
                                                child: SvgPicture.asset(AppIcons.swap),
                                              ),
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  profile.isChild
                                      ? Text(context.l10n.childsAccount, style: Theme.of(context).extension<CustomTextThemeExtension>()?.subtitle)
                                      : const SizedBox(),
                                  Text(
                                    profile.firstName,
                                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointTitle,
                                  ),
                                  const SizedBox(height: 9),
                                  state.weather != null
                                      ? Row(
                                          spacing: 2,
                                          children: [
                                            SvgPicture.asset(
                                              AppIcons.mapPin,
                                              colorFilter: iconFilter,
                                            ),
                                            Text(
                                              state.weather!.city,
                                              style: Theme.of(context).extension<CustomTextThemeExtension>()?.insightsSubHeader,
                                            )
                                          ],
                                        )
                                      : const SizedBox(),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => context.pushNamed(AppRouterLinks.settings.name),
                              icon: SvgPicture.asset(
                                AppIcons.gear,
                                width: 24,
                                height: 24,
                                colorFilter: iconFilter,
                              ),
                            )
                          ],
                        );
                      }
                      return const SizedBox(height: 80);
                    },
                  ),
                ),
                ColoredBox(
                  color: Theme.of(context).brightness == Brightness.light ? AppColors.white : AppColors.dark2400,
                  child: TabBar(
                    padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultScreenLargePadding.left),
                    tabs: [
                      Tab(child: Text(context.l10n.calendar)),
                      Tab(child: Text(context.l10n.insights)),
                    ],
                  ),
                ),
                Expanded(
                  child: ColoredBox(
                    color: Theme.of(context).brightness == Brightness.light ? AppColors.seaSalt : AppColors.dark2500,
                    child: TabBarView(
                      children: [
                        BlocBuilder<ProfileCubit, ProfileState>(
                          buildWhen: (previous, current) =>
                              previous.currentProfile != current.currentProfile ||
                              previous.weather != current.weather ||
                              previous.calendarOutfits != current.calendarOutfits,
                          builder: (context, state) => state.calendarOutfits == null
                              ? const ProgressLoaderWidget()
                              : ProfileCalendarWidget(
                                  weatherForecast: state.weather?.forecast ?? [],
                                  calendarOutfits: state.calendarOutfits!,
                                  profile: state.currentProfile!,
                                ),
                        ),
                        BlocBuilder<ProfileCubit, ProfileState>(
                          buildWhen: (previous, current) => previous.statistics != current.statistics || previous.currentProfile != current.currentProfile,
                          builder: (context, state) => state.statistics == null
                              ? const ProgressLoaderWidget()
                              : ProfileInsightsWidget(
                                  statistics: state.statistics!,
                                  profile: state.currentProfile!,
                                  onRefresh: context.read<ProfileCubit>().getAllStatistics,
                                  exploreCombinationFn: (colors) {
                                    if (colors.mostWornColor != null || colors.favouriteColorRecently != null) {
                                      String colorsQuery = colors.mostWornColor!.colorName;
                                      if (colors.mostWornColor!.colorName != colors.favouriteColorRecently!.colorName) {
                                        colorsQuery += ' and ${colors.favouriteColorRecently!.colorName} outfits';
                                      } else {
                                        colorsQuery += ' outfits';
                                      }
                                      context.read<InspirationCubit>().searchInspirationImages(colorsQuery);
                                    }
                                    context.goNamed(AppRouterLinks.inspiration.name);
                                  },
                                ),
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

final class _AccountListBottomSheetWidget extends StatelessWidget {
  const _AccountListBottomSheetWidget();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileCubit, ProfileState>(
      buildWhen: (previous, current) =>
          previous.myProfile != current.myProfile || previous.currentProfile != current.currentProfile || previous.children != current.children,
      builder: (context, state) => Flexible(
        child: ListView(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(bottom: 24),
          children: [
            Text(context.l10n.changeAccount, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
            const SizedBox(height: 24),
            _AccountContainerWidget(isCurrentAccount: state.currentProfile!.id == state.myProfile!.id, profile: state.myProfile),
            const SizedBox(height: 16),
            ...state.children.map(
              (child) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _AccountContainerWidget(isCurrentAccount: child.id == state.currentProfile!.id, profile: child),
              ),
            ),
            state.children.length < 2 ? _AccountContainerWidget.empty() : const SizedBox(),
          ],
        ),
      ),
    );
  }
}

final class _AccountContainerWidget extends StatelessWidget {
  const _AccountContainerWidget({
    required this.profile,
    required this.isCurrentAccount,
  }) : isEmpty = false;

  const _AccountContainerWidget.empty()
      : profile = null,
        isCurrentAccount = false,
        isEmpty = true;

  final ProfileEntity? profile;
  final bool isCurrentAccount;
  final bool isEmpty;

  Widget _getButton(BuildContext context) {
    final ButtonStyle filledButtonStyle = FilledButton.styleFrom(
      minimumSize: const Size(double.infinity, 36),
      textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
    if (isEmpty) {
      return FilledButton(
        onPressed: () {
          context.pop();
          context.pushNamed(AppRouterLinks.profileCreateChild.name);
        },
        style: filledButtonStyle,
        child: Text(context.l10n.setThisAccount),
      );
    } else {
      return isCurrentAccount
          ? OutlinedButton.icon(
              onPressed: () {},
              icon: SvgPicture.asset(
                AppIcons.checkmark,
                colorFilter: const ColorFilter.mode(AppColors.night, BlendMode.srcIn),
                height: 14,
              ),
              label: Text(context.l10n.currentAccount),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 36),
                textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.night),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            )
          : BlocSelector<ProfileCubit, ProfileState, bool>(
              selector: (state) => state.switchingCurrentProfileStatus == GeneralStatus.loading,
              builder: (context, isLoading) => FilledButton(
                onPressed: isLoading
                    ? null
                    : () {
                        final childId = profile!.isChild ? profile!.id : null;
                        context.goNamed(AppRouterLinks.switchAnotherProfile.name, queryParameters: {'childId': childId.toString()});
                      },
                style: filledButtonStyle,
                child: isLoading ? const ProgressLoaderWidget(isButtonLoader: true) : Text(context.l10n.setThisAccount),
              ),
            );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(width: 1, color: AppColors.flashWhite),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        spacing: 16,
        children: [
          SizedBox(
            width: 80,
            height: 80,
            child: isEmpty
                ? CircleAvatar(backgroundColor: AppColors.pastelBlue, child: const Icon(Icons.add, size: 32))
                : CircleAvatar(
                    backgroundColor: AppColors.malibu,
                    backgroundImage: profile!.avatar != null ? NetworkImage(profile!.avatar!) : null,
                    child: profile!.avatar == null
                        ? profile!.isChild
                            ? null
                            : SvgPicture.asset(AppIcons.avatar)
                        : null,
                  ),
          ),
          Flexible(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEmpty || profile!.isChild ? context.l10n.childsAccount : context.l10n.yourAccount,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.labelSubtitle,
                ),
                Text(
                  isEmpty ? context.l10n.notSet : profile!.firstName,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.subscriptionPointTitle,
                ),
                _getButton(context),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
