import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/bloc/ai_stylist/ai_stylist_cubit.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/button_wrapper/bottom_sheet_button_wrapper_widget.dart';

final class DeleteOutfitCheckBottomSheet extends StatelessWidget {
  const DeleteOutfitCheckBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
          child: Text(context.l10n.actions, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
        ),
        BottomSheetButtonWrapperWidget(
          child: OutlinedButton.icon(
            icon: SvgPicture.asset(
              AppIcons.trash,
              colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
            ),
            label: Text(
              context.l10n.deleteThisOutfitCheck,
              style: TextStyle(color: AppColors.white),
            ),
            style: OutlinedButton.styleFrom(backgroundColor: AppColors.red),
            onPressed: () {
              context.read<AiStylistCubit>().deleteOutfitCheck();
              context.pop();
              context.goNamed(AppRouterLinks.aiStylist.name);
            },
          ),
        ),
      ],
    );
  }
}
