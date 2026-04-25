import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_cubit.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_state.dart';
import 'package:trendo/src/domain/services/overlay_service.dart';
import 'package:trendo/src/enums/general_status_enum.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';

final class SaveOutfitCheckBottomSheet extends StatelessWidget {
  const SaveOutfitCheckBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AiStylistCubit, AiStylistState>(
      listenWhen: (previous, current) => previous.savingOutfitAiCheckStatus != current.savingOutfitAiCheckStatus,
      listener: (context, state) {
        if (state.savingOutfitAiCheckStatus == GeneralStatus.success) {
          context.pop();
          context.goNamed(AppRouterLinks.aiStylist.name);
        } else if (state.savingOutfitAiCheckStatus == GeneralStatus.error) {
          OverlayService.showToastNotification(message: context.l10n.somethingWentWrong, type: ToastificationType.error);
        }
      },
      child: BlocSelector<AiStylistCubit, AiStylistState, bool>(
        selector: (state) => state.savingOutfitAiCheckStatus == GeneralStatus.loading,
        builder: (context, isLoading) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
              child: Text(context.l10n.saveThisOutfitCheck, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
            ),
            Padding(
              padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
              child: Text(context.l10n.ifYouSaveGetBackLater, style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription),
            ),
            Padding(
              padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(top: 16, bottom: 8),
              child: OutlinedButton.icon(
                icon: SvgPicture.asset(
                  AppIcons.checkmark,
                  colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
                ),
                style: OutlinedButton.styleFrom(backgroundColor: AppColors.green),
                label: Text(
                  context.l10n.yes,
                  style: TextStyle(color: AppColors.white),
                ),
                onPressed: isLoading ? null : () => context.read<AiStylistCubit>().saveOutfitCheck(),
              ),
            ),
            Padding(
              padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(top: 8, bottom: 12),
              child: OutlinedButton.icon(
                icon: Builder(
                  builder: (context) {
                    final iconColor = Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNull;
                    final ColorFilter? filter = iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null;
                    return SvgPicture.asset(
                      AppIcons.cross,
                      colorFilter: filter,
                    );
                  },
                ),
                label: Text(context.l10n.noThanks),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onPressed: isLoading ? null : () => context.pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
