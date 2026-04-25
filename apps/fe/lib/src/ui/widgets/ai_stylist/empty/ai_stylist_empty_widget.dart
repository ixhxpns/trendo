import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';

final class AiStylistEmptyWidget extends StatelessWidget {
  const AiStylistEmptyWidget({super.key, required this.onCallImageBottomSheet});

  final void Function() onCallImageBottomSheet;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Spacer(),
            _IconsRow(),
            _EmptyContentWidget(),
            FilledButton(
              onPressed: onCallImageBottomSheet,
              child: Text(context.l10n.tryOutfitCheck),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}

final class _IconsRow extends StatelessWidget {
  const _IconsRow();

  @override
  Widget build(BuildContext context) {
    final iconColor = Theme.of(context).extension<IconColorsThemeExtension>()?.darkBlueLightNull;
    final ColorFilter? filter = iconColor != null ? ColorFilter.mode(iconColor, BlendMode.srcIn) : null;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(AppIcons.aiTShirt, colorFilter: filter),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SvgPicture.asset(AppIcons.arrowLeftRight, colorFilter: filter),
        ),
        SvgPicture.asset(AppIcons.aiShirt, colorFilter: filter),
      ],
    );
  }
}

final class _EmptyContentWidget extends StatelessWidget {
  const _EmptyContentWidget();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          Text(
            context.l10n.haveDoubtsAboutYourOutfit,
            style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistHeader,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            context.l10n.showYourOutfit,
            style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistDescription,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
