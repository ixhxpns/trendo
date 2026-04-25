import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';
import 'package:trendo/src/ui/widgets/bottom_sheets/button_wrapper/bottom_sheet_button_wrapper_widget.dart';

final class InfoOutfitCheckBottomSheet extends StatefulWidget {
  const InfoOutfitCheckBottomSheet({
    super.key,
  });

  @override
  State<InfoOutfitCheckBottomSheet> createState() => InfoOutfitCheckBottomSheetState();
}

final class InfoOutfitCheckBottomSheetState extends State<InfoOutfitCheckBottomSheet> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding,
          child: Text(context.l10n.howOutfitCheckWorks, style: Theme.of(context).extension<CustomTextThemeExtension>()?.bottomSheetTitleStyle),
        ),
        _InfoContent(
          number: '1',
          title: context.l10n.snapOrUploadPhoto,
          description: context.l10n.captureYourOutfitOrUploadImage,
        ),
        _InfoContent(
          number: '2',
          title: context.l10n.aIScansYourLook,
          description: context.l10n.ourFashionAIAnalyzes,
        ),
        _InfoContent(
          number: '3',
          title: context.l10n.instantInsights,
          description: context.l10n.getFeedbackOutfitBalance,
        ),
        _InfoContent(
          number: '4',
          title: context.l10n.smartSuggestions,
          description: context.l10n.aIRecommendsImprovements,
        ),
        _InfoContent(
          number: '5',
          title: context.l10n.weatherOccasionCheck,
          description: context.l10n.seeIfOutfitMatchesWeather,
        ),
        BottomSheetButtonWrapperWidget(
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            onPressed: () => context.pop(),
            child: Text(context.l10n.okayThanks),
          ),
        ),
      ],
    );
  }
}

class _InfoContent extends StatelessWidget {
  final String number;
  final String title;
  final String description;

  const _InfoContent({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 16, left: 16, right: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 20,
            width: 20,
            decoration: BoxDecoration(color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkBlueLightJet, borderRadius: BorderRadius.circular(1)),
            child: Text(
              number,
              style: Theme.of(context)
                  .extension<CustomTextThemeExtension>()
                  ?.aiStylistInfoDescription
                  .copyWith(color: Theme.of(context).brightness == Brightness.light ? AppColors.white : AppColors.black, height: 1.2),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(
            width: 16,
          ),
          Expanded(
            child: Text.rich(
              softWrap: true,
              TextSpan(
                children: <TextSpan>[
                  TextSpan(
                    text: title,
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoHeader,
                  ),
                  TextSpan(
                    text: description,
                    style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoDescription,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
