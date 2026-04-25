import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/profile/profile_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_state.dart';
import 'package:trendo/src/constants/custom_toastification_types.dart';
import 'package:trendo/src/domain/models/entities/filter_button_entity.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_action_enum.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/helpers/mixins/gender_mixin.dart';
import 'package:trendo/src/helpers/mixins/image_mixin.dart';
import 'package:trendo/src/helpers/mixins/wardrobe_mixin.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/button_wrapper/bottom_sheet_button_wrapper_widget.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';
import 'package:trendo/src/ui/widgets/wardrobe/outfit_creation/wardrobe_outfit_creation_widget.dart';

final class WardrobeOutfitDetailsScreen extends StatefulWidget {
  const WardrobeOutfitDetailsScreen({super.key, int? date}) : _date = date;

  final int? _date;

  @override
  State<WardrobeOutfitDetailsScreen> createState() => _WardrobeOutfitDetailsScreenState();
}

final class _WardrobeOutfitDetailsScreenState extends State<WardrobeOutfitDetailsScreen> with GenderMixin, WardrobeMixin, ImageMixin {
  bool _isLoading(WardrobeState state) {
    return state.loadingOutfitStatus == GeneralStatus.loading || state.savingOutfitStatus == GeneralStatus.loading || state.deletingOutfitStatus == GeneralStatus.loading;
  }

  void _reloadOutfits(BuildContext context) {
    context.read<WardrobeCubit>().getProfileOccasions();
    context.read<WardrobeCubit>().getOutfits();
  }

  void _addNewOutfitToCalendar(BuildContext context, int outfitId, int occasionId) {
    context.read<ProfileCubit>().setCalendarOutfitDto(date: widget._date, outfitId: outfitId, occasionId: occasionId);
    context.read<ProfileCubit>().addOutfitToCalendar();
  }

  void _showOutfitActionProgress(BuildContext context, String title, String message) {
    OverlayService.showToastNotification(
      title: title,
      message: message,
      type: CustomToastificationType.wardrobeAnalyzing,
      showProgressBar: true,
    );
  }

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 500)).then((_) {
      if (!mounted) {
        return;
      }
      if (context.read<WardrobeCubit>().state.loadingOutfitStatus == GeneralStatus.loading) {
        _showOutfitActionProgress(context, context.l10n.generatingOutfit, context.l10n.aiIsDoingItsMagic);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<WardrobeCubit, WardrobeState>(
          listenWhen: (previous, current) => previous.loadingOutfitStatus != current.loadingOutfitStatus,
          listener: (context, state) {
            OverlayService.dismissToastNotifications();
            if (state.loadingOutfitStatus == GeneralStatus.loading) {
              _showOutfitActionProgress(context, context.l10n.generatingOutfit, context.l10n.aiIsDoingItsMagic);
            } else if (state.loadingOutfitStatus == GeneralStatus.error) {
              OverlayService.showToastNotification(
                title: context.l10n.somethingWentWrong,
                message: context.l10n.weCouldntCompleteThat,
                type: ToastificationType.error,
              );
            }
          },
        ),
        BlocListener<WardrobeCubit, WardrobeState>(
          listenWhen: (previous, current) => previous.savingOutfitStatus != current.savingOutfitStatus,
          listener: (context, state) {
            OverlayService.dismissToastNotifications();
            if (state.savingOutfitStatus == GeneralStatus.loading) {
              _showOutfitActionProgress(context, context.l10n.savingOutfit, context.l10n.pleaseWait);
            } else if (state.savingOutfitStatus == GeneralStatus.error) {
              OverlayService.showToastNotification(
                title: context.l10n.somethingWentWrong,
                message: context.l10n.weCouldntCompleteThat,
                type: ToastificationType.error,
              );
            } else if (state.savingOutfitStatus == GeneralStatus.success) {
              OverlayService.showToastNotification(
                title: context.l10n.youAddedNewOutfit,
                message: context.l10n.itsInYourWardrobeNow,
                type: ToastificationType.success,
              );
              _reloadOutfits(context);
              if (widget._date != null) {
                _addNewOutfitToCalendar(context, state.selectedOutfitDraft!.outfitId!, state.selectedOutfitDraft!.occasionId);
              }
              context.pop();
            }
          },
        ),
        BlocListener<WardrobeCubit, WardrobeState>(
          listenWhen: (previous, current) => previous.deletingOutfitStatus != current.deletingOutfitStatus,
          listener: (context, state) {
            OverlayService.dismissToastNotifications();
            if (state.deletingOutfitStatus == GeneralStatus.loading) {
              _showOutfitActionProgress(context, context.l10n.deletingOutfit, context.l10n.pleaseWait);
            } else if (state.deletingOutfitStatus == GeneralStatus.error) {
              OverlayService.showToastNotification(
                title: context.l10n.somethingWentWrong,
                message: context.l10n.weCouldntCompleteThat,
                type: ToastificationType.error,
              );
            }
            if (state.deletingOutfitStatus == GeneralStatus.success) {
              _reloadOutfits(context);
              context.pop();
            }
          },
        ),
      ],
      child: BlocBuilder<WardrobeCubit, WardrobeState>(builder: (context, state) {
        final bool isButtonDisabled = _isLoading(state);
        final gender = context.read<ProfileCubit>().state.currentProfile!.gender;
        Widget outfitWidget = const ProgressLoaderWidget();
        if (state.loadingOutfitStatus != GeneralStatus.loading && state.selectedOutfitDraft != null) {
          final outfit = state.selectedOutfitDraft!;
          outfitWidget = Image(
            image: getImageProvider(outfit.image, placeholder: AssetImage(getMannikinByGender(gender))),
            fit: BoxFit.scaleDown,
          );
        }
        return PopScope(
          canPop: !isButtonDisabled,
          child: Scaffold(
            appBar: AppBar(
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: SizedBox(
                    width: 54,
                    height: 24,
                    child: FilledButton(
                      onPressed: isButtonDisabled || state.loadingOutfitStatus == GeneralStatus.error ? null : () => context.read<WardrobeCubit>().saveNewOutfit(),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        textStyle: Theme.of(context).extension<CustomTextThemeExtension>()?.defaultButtonTextStyle.copyWith(fontSize: 12),
                      ),
                      child: Text(context.l10n.save),
                    ),
                  ),
                ),
              ],
            ),
            body: Padding(
              padding: CustomLayoutPadding.defaultScreenPadding.copyWith(bottom: 12),
              child: Column(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onLongPress: isButtonDisabled
                          ? null
                          : () async {
                              if (state.selectedOutfitDraft!.outfitId != null) {
                                OverlayService.showBottomSheet<GeneralAction>(context: context, children: [_OutfitActionsBottomSheetWidget()]);
                              }
                            },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(child: outfitWidget),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SafeArea(
                    top: false,
                    child: Row(
                      spacing: 8,
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: isButtonDisabled ? null : () => OverlayService.showBottomSheet<bool>(context: context, children: [_OutfitEditBottomSheetWidget()]),
                            style: FilledButton.styleFrom(
                              backgroundColor: Theme.of(context).brightness == Brightness.light ? AppColors.whiteSmoke : AppColors.darkBlue400,
                              foregroundColor: Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNight,
                              iconColor: Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNight,
                            ),
                            icon: Builder(
                              builder: (context) {
                                final iconColor = Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNull;
                                final ColorFilter? filter = iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null;
                                return SvgPicture.asset(
                                  AppIcons.pencil,
                                  colorFilter: filter,
                                );
                              },
                            ),
                            label: Text(context.l10n.editItems),
                          ),
                        ),
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: isButtonDisabled
                                ? null
                                : () => checkProfileFullHeightPhoto(context, (photo) async {
                                      if (state.selectedProfileItems.isEmpty) {
                                        context.read<WardrobeCubit>().generateOutfitFromWholeWardrobe(photo);
                                      } else {
                                        context.read<WardrobeCubit>().generateOutfitFromSelectedItems(photo);
                                      }
                                    }),
                            style: FilledButton.styleFrom(
                              backgroundColor: Theme.of(context).brightness == Brightness.light ? AppColors.whiteSmoke : AppColors.darkBlue400,
                              foregroundColor: Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNight,
                              iconColor: Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNight,
                            ),
                            icon: Builder(
                              builder: (context) {
                                final iconColor = Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNull;
                                final ColorFilter? filter = iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null;
                                return SvgPicture.asset(
                                  AppIcons.shuffle,
                                  colorFilter: filter,
                                );
                              },
                            ),
                            label: Text(context.l10n.mix),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }
}

final class _OutfitEditBottomSheetWidget extends StatelessWidget with WardrobeMixin {
  const _OutfitEditBottomSheetWidget();

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
            child: Text(context.l10n.editItems, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
          ),
          Expanded(
            child: BlocBuilder<WardrobeCubit, WardrobeState>(
              buildWhen: (previous, current) => previous != current,
              builder: (context, state) {
                final filterButtons = state.profileItemCategories.map((category) => FilterButtonEntity(id: category.id, label: category.name)).toList();
                filterButtons.insert(0, FilterButtonEntity(id: 0, label: context.l10n.allItems));
                return WardrobeOutfitCreationWidget(
                  selectedOccasion: state.selectedOutfitOccasion,
                  selectedItems: state.selectedProfileItems,
                  categoryFilterButtons: filterButtons,
                  items: state.temporaryProfileItems!.items,
                  occasions: state.allOccasions,
                  onItemsFilter: (filterId) => context.read<WardrobeCubit>().getTemporaryProfileItems(filterId: filterId),
                  onItemSelect: (id) => context.read<WardrobeCubit>().selectItem(id: id, isProfile: true),
                  onOccasionSelect: (occasionId) => context.read<WardrobeCubit>().selectOccasion(occasionId),
                );
              },
            ),
          ),
          BottomSheetButtonWrapperWidget(
            child: BlocSelector<WardrobeCubit, WardrobeState, bool>(
              selector: (state) => state.selectedProfileItems.isEmpty,
              builder: (context, disabled) => FilledButton(
                onPressed: disabled
                    ? null
                    : () => checkProfileFullHeightPhoto(context, (photo) async {
                          context.read<WardrobeCubit>().generateOutfitFromSelectedItems(photo);
                          context.pop();
                        }),
                child: Text(context.l10n.set),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

final class _OutfitActionsBottomSheetWidget extends StatelessWidget {
  const _OutfitActionsBottomSheetWidget();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(bottom: 16),
          child: Text(context.l10n.actions, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
        ),
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
          child: FilledButton(
            onPressed: () {
              context.read<WardrobeCubit>().deleteOutfit();
              context.pop();
            },
            style: FilledButton.styleFrom(backgroundColor: AppColors.red, foregroundColor: AppColors.white),
            child: Row(
              spacing: 8,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(AppIcons.trash, colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn)),
                Text(context.l10n.deleteThisOutfit),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
