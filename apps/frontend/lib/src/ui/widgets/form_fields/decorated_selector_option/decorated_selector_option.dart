import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/icon_theme.dart';

final class DecoratedSelectorOption extends StatelessWidget {
  const DecoratedSelectorOption({
    super.key,
    required this.title,
    this.isSelected = false,
    this.description,
    this.icon,
    this.image,
    this.canChangeIconColor = true,
    this.color,
  });

  final String title;
  final bool isSelected;
  final String? description;
  final String? icon;
  final String? image;
  final Color? color;
  final bool canChangeIconColor;

  @override
  Widget build(BuildContext context) {
    Widget? thumbnail;
    if (icon != null && icon!.isNotEmpty) {
      thumbnail = SvgPicture(
        icon!.startsWith('http') ? SvgNetworkLoader(icon!) : SvgAssetLoader(icon!),
        colorFilter: canChangeIconColor ? ColorFilter.mode(isSelected ? AppColors.blue : Theme.of(context).extension<IconColorsThemeExtension>()!.darkWhiteLightJet!, BlendMode.srcIn) : null,
        errorBuilder: (context, error, stackTrace) => const ColoredBox(color: AppColors.flashWhite),
      );
    } else if (image != null && image!.isNotEmpty) {
      thumbnail = Image(
        image: image!.startsWith('http') ? NetworkImage(image!) : AssetImage(image!),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const ColoredBox(color: AppColors.flashWhite),
      );
    } else if (color != null) {
      thumbnail = DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(50), color: color!));
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isSelected ? Theme.of(context).extension<IconColorsThemeExtension>()?.dark2300LightPastel : Theme.of(context).extension<IconColorsThemeExtension>()?.dark2300LightSalt,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          spacing: thumbnail != null ? 12 : 0,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: thumbnail != null ? 24 : 0,
              width: thumbnail != null ? 24 : 0,
              child: thumbnail,
            ),
            Flexible(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: description != null ? 4 : 0,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isSelected ? AppColors.blue : Theme.of(context).extension<IconColorsThemeExtension>()?.darkWhiteLightJet,
                    ),
                  ),
                  description != null
                      ? Text(
                          description!,
                          softWrap: true,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: isSelected ? AppColors.lightBlue : Theme.of(context).extension<IconColorsThemeExtension>()?.darkBlueLightOnyx,
                          ),
                        )
                      : SizedBox(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
