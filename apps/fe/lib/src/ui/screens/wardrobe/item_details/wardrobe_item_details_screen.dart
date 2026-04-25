import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_cubit.dart';
import 'package:trendo/src/bloc/wardrobe/wardrobe_state.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/progress_loader/progress_loader_widget.dart';

final class WardrobeItemDetailsScreen extends StatelessWidget {
  const WardrobeItemDetailsScreen({super.key, required this.itemId});

  final int itemId;

  @override
  Widget build(BuildContext context) {
    context.read<WardrobeCubit>().getProfileItemDetails(itemId);
    return BlocConsumer<WardrobeCubit, WardrobeState>(
      listenWhen: (previous, current) =>
          previous.loadingProfileItemStatus != current.loadingProfileItemStatus || previous.deletingProfileItemStatus != current.deletingProfileItemStatus,
      listener: (context, state) {
        if (state.loadingProfileItemStatus == GeneralStatus.error || state.deletingProfileItemStatus == GeneralStatus.success) {
          if (state.deletingProfileItemStatus == GeneralStatus.success) {
            context.read<WardrobeCubit>().getProfileItemCategories();
            context.read<WardrobeCubit>().getProfileItems();
          }
          if (context.canPop()) {
            context.pop();
          } else {
            context.goNamed(AppRouterLinks.wardrobe.name);
          }
        }
      },
      builder: (context, state) {
        final bool isLoading = state.loadingProfileItemStatus == GeneralStatus.loading || state.deletingProfileItemStatus == GeneralStatus.loading;
        return Scaffold(
          appBar: AppBar(
            title: Text(state.profileItemDetails?.name ?? ''),
          ),
          backgroundColor: Theme.of(context).brightness == Brightness.light ? AppColors.seaSalt : AppColors.dark2500,
          body: SingleChildScrollView(
            child: Padding(
              padding: CustomLayoutPadding.defaultScreenPadding.copyWith(top: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AspectRatio(
                    aspectRatio: 1,
                    child: Container(
                      width: double.infinity,
                      constraints: const BoxConstraints(maxWidth: 400),
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), color: AppColors.flashWhite),
                      clipBehavior: Clip.hardEdge,
                      child: state.profileItemDetails?.image != null ? Image.network(state.profileItemDetails!.image, fit: BoxFit.cover) : const ProgressLoaderWidget(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed:
                        isLoading ? null : () => context.pushReplacementNamed(AppRouterLinks.wardrobeNewOutfit.name, queryParameters: {'itemId': itemId.toString()}),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        SvgPicture.asset(AppIcons.sparkleFilled),
                        Text(context.l10n.tryNewCombinations),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: isLoading ? null : () => context.pushNamed(AppRouterLinks.wardrobeItemForm.name, queryParameters: {'itemId': itemId.toString()}),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        SvgPicture.asset(
                          AppIcons.pencil,
                          colorFilter: ColorFilter.mode(Theme.of(context).brightness == Brightness.light ? AppColors.night : AppColors.white, BlendMode.srcIn),
                        ),
                        Text(context.l10n.editItem),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: isLoading
                        ? null
                        : () => OverlayService.showAlertDialog(
                              context: context,
                              title: '${context.l10n.deleteThisItem}?',
                              okButtonText: context.l10n.delete,
                            ).then((delete) {
                              if (delete == true && context.mounted) {
                                context.read<WardrobeCubit>().deleteProfileItem();
                              }
                            }),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        SvgPicture.asset(AppIcons.trash),
                        Text(
                          context.l10n.deleteThisItem,
                          style: Theme.of(context).extension<CustomTextThemeExtension>()?.defaultButtonTextStyle.copyWith(color: AppColors.red),
                        ),
                      ],
                    ),
                  ),
                  // const SizedBox(height: 24),
                  // Text(
                  //   context.l10n.outfitsWithThisItem,
                  //   style: TextStyle(
                  //     fontSize: 20,
                  //     fontWeight: FontWeight.w600,
                  //     color: AppColors.night,
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
