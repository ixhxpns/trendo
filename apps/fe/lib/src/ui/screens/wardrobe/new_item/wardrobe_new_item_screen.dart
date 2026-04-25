import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_state.dart';
import 'package:trendo/src/constants/custom_toastification_types.dart';
import 'package:trendo/src/domain/models/entities/filter_button_entity.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/themes/text_theme.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/wardrobe/items/wardrobe_items_widget.dart';

final class WardrobeNewItemScreen extends StatelessWidget {
  const WardrobeNewItemScreen({super.key});

  @override
  Widget build(BuildContext context) {
    context.read<WardrobeCubit>().initNewItemScreenState();
    return BlocListener<WardrobeCubit, WardrobeState>(
      listenWhen: (previous, current) =>
          previous.uploadingNewItemFileStatus != current.uploadingNewItemFileStatus ||
          previous.addingDefaultItemsToProfileStatus != current.addingDefaultItemsToProfileStatus,
      listener: (context, state) {
        if (state.uploadingNewItemFileStatus == GeneralStatus.error || state.addingDefaultItemsToProfileStatus == GeneralStatus.error) {
          OverlayService.dismissToastNotifications();
          OverlayService.showToastNotification(
            message: context.l10n.weCouldntCompleteThat,
            title: context.l10n.somethingWentWrong,
            type: ToastificationType.error,
          );
        } else if (state.uploadingNewItemFileStatus == GeneralStatus.success) {
          OverlayService.dismissToastNotifications();
          context.pushNamed(AppRouterLinks.wardrobeItemForm.name);
        } else if (state.uploadingNewItemFileStatus == GeneralStatus.loading) {
          OverlayService.showToastNotification(
            message: context.l10n.pleaseDontCloseWhileLoading,
            title: context.l10n.analyzing,
            type: CustomToastificationType.wardrobeAnalyzing,
            showProgressBar: true,
          );
        } else if (state.addingDefaultItemsToProfileStatus == GeneralStatus.success) {
          OverlayService.dismissToastNotifications();
          OverlayService.showToastNotification(
            message: context.l10n.theyInYourWardrobeNow,
            title: context.l10n.youAddedNewItems(state.selectedDefaultItems.length),
            type: ToastificationType.success,
          );
          context.read<WardrobeCubit>().getProfileItemCategories();
          context.read<WardrobeCubit>().getProfileItems();
          context.pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(context.l10n.newItem),
        ),
        body: Column(
          children: [
            Padding(
              padding: CustomLayoutPadding.defaultScreenPadding,
              child: BlocBuilder<WardrobeCubit, WardrobeState>(
                buildWhen: (previous, current) =>
                    previous.uploadingNewItemFileStatus != current.uploadingNewItemFileStatus ||
                    previous.addingDefaultItemsToProfileStatus != current.addingDefaultItemsToProfileStatus,
                builder: (context, state) {
                  final bool isDisabledButton =
                      state.uploadingNewItemFileStatus == GeneralStatus.loading || state.addingDefaultItemsToProfileStatus == GeneralStatus.loading;
                  final iconColor = Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNight;
                  final ColorFilter? iconFilter = iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null;
                  return Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: isDisabledButton ? null : () => context.read<WardrobeCubit>().getNewProfileItemPhoto(fromCamera: false),
                          style: FilledButton.styleFrom(
                            backgroundColor: Theme.of(context).brightness == Brightness.light ? AppColors.flashWhite : AppColors.darkBlue400,
                          ),
                          icon: SvgPicture.asset(AppIcons.image, colorFilter: iconFilter),
                          label: Text(
                            context.l10n.gallery,
                            style: CustomTextTheme.defaultButtonTextStyle.copyWith(color: iconColor),
                          ),
                        ),
                      ),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: isDisabledButton ? null : () => context.read<WardrobeCubit>().getNewProfileItemPhoto(fromCamera: true),
                          style: FilledButton.styleFrom(
                            backgroundColor: Theme.of(context).brightness == Brightness.light ? AppColors.flashWhite : AppColors.darkBlue400,
                          ),
                          icon: SvgPicture.asset(AppIcons.camera, colorFilter: iconFilter),
                          label: Text(
                            context.l10n.photo,
                            style: CustomTextTheme.defaultButtonTextStyle.copyWith(color: iconColor),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            Text(
              context.l10n.orChooseFromBasics,
              style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoDescription,
            ),
            Expanded(
              child: BlocBuilder<WardrobeCubit, WardrobeState>(
                buildWhen: (previous, current) =>
                    previous.defaultItems != current.defaultItems ||
                    previous.selectedDefaultItems != current.selectedDefaultItems ||
                    previous.allItemCategories != current.allItemCategories,
                builder: (context, state) {
                  if (state.allItemCategories.isNotEmpty && state.defaultItems != null) {
                    final filterButtons = state.allItemCategories.map((category) => FilterButtonEntity(id: category.id, label: category.name)).toList();
                    filterButtons.insert(0, FilterButtonEntity(id: 0, label: context.l10n.allItems));
                    return WardrobeItemsWidget(
                      categoryFilterButtons: filterButtons,
                      items: state.defaultItems!.items,
                      showItemCheckbox: true,
                      selectedItems: state.selectedDefaultItems,
                      onFilterItems: (id) => context.read<WardrobeCubit>().getDefaultItems(filterId: id),
                      onSelectItem: (id) {
                        final state = context.read<WardrobeCubit>().state;
                        if (state.uploadingNewItemFileStatus != GeneralStatus.loading && state.addingDefaultItemsToProfileStatus != GeneralStatus.loading) {
                          context.read<WardrobeCubit>().selectItem(id: id, isProfile: false);
                        }
                      },
                    );
                  }
                  return const ProgressLoaderWidget();
                },
              ),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: BlocBuilder<WardrobeCubit, WardrobeState>(
              buildWhen: (previous, current) => previous != current,
              builder: (context, state) {
                final bool isDisabledButton = state.selectedDefaultItems.isEmpty ||
                    state.uploadingNewItemFileStatus == GeneralStatus.loading ||
                    state.addingDefaultItemsToProfileStatus == GeneralStatus.loading;
                return FilledButton(
                  onPressed: isDisabledButton ? null : context.read<WardrobeCubit>().addDefaultItemsToProfile,
                  child: Text(state.selectedDefaultItems.isEmpty ? context.l10n.chooseItemsToContinue : context.l10n.addNewItems(state.selectedDefaultItems.length)),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
