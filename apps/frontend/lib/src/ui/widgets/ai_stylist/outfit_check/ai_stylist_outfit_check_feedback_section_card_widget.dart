import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class AiStylistOutfitCheckFeedbackSectionCardWidget extends StatelessWidget {
  const AiStylistOutfitCheckFeedbackSectionCardWidget({super.key, required this.title, required this.description, required this.svgIcon});

  final String title;
  final String description;
  final String svgIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).brightness == Brightness.light ? AppColors.seaSalt : AppColors.dark2400,
      ),
      child: Column(
        spacing: 16,
        children: [
          Row(
            spacing: 10,
            children: [
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.blue,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgPicture.asset(svgIcon),
              ),
              Flexible(child: Text(title, style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistFeedbackSectionTitle.copyWith(fontSize: 16))),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: Theme.of(context).brightness == Brightness.light ? AppColors.white : AppColors.dark2400,
            ),
            child: Text(description, style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoDescription),
          ),
        ],
      ),
    );
  }
}
