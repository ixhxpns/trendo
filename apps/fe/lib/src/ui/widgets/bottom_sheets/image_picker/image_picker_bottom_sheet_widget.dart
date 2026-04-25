import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/button_wrapper/bottom_sheet_button_wrapper_widget.dart';

final class ImagePickerBottomSheetWidget extends StatelessWidget {
  const ImagePickerBottomSheetWidget({
    super.key,
    this.title,
    this.description,
    required this.onTakePhoto,
    required this.onPickFromGallery,
  });

  final String? title;
  final String? description;
  final VoidCallback onTakePhoto;
  final VoidCallback onPickFromGallery;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null)
          Padding(
            padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
            child: Text(title!, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
          ),
        if (description != null)
          Padding(
            padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(top: 8),
            child: Text(description!, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetDescriptionStyle),
          ),
        BottomSheetButtonWrapperWidget(
          child: FilledButton.icon(
            icon: SvgPicture.asset(
              AppIcons.camera,
              colorFilter: const ColorFilter.mode(AppColors.white, BlendMode.srcIn),
            ),
            label: Text(context.l10n.takePhoto),
            onPressed: () {
              onTakePhoto();
              context.pop();
            },
          ),
        ),
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(top: 4, bottom: 12),
          child: OutlinedButton.icon(
            icon: Builder(
              builder: (context) {
                final iconColor = Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightNull;
                final ColorFilter? filter = iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null;
                return SvgPicture.asset(
                  AppIcons.image,
                  colorFilter: filter,
                );
              },
            ),
            label: Text(context.l10n.uploadFromGallery),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onPressed: () {
              onPickFromGallery();
              context.pop();
            },
          ),
        ),
      ],
    );
  }
}
