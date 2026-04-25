import 'package:flutter/material.dart';
import 'package:trendo/src/domain/models/entities/outfit_check_entity.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/helpers/extensions/localization_extension.dart';
import 'package:trendo/src/ui/widgets/ai_stylist/outfit_check/ai_stylist_outfit_check_feedback_section_widget.dart';

final class AiStylistOutfitCheckFeedbackWidget extends StatelessWidget {
  const AiStylistOutfitCheckFeedbackWidget({super.key, required this.outfitCheck});

  final OutfitAiCheckEntity outfitCheck;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          context.l10n.overallFeedback,
          style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistFeedbackSectionTitle,
        ),
        const SizedBox(height: 12),
        Text(
          outfitCheck.overallFeedback ?? '',
          style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistInfoDescription,
        ),
        const SizedBox(height: 32),
        AiStylistOutfitCheckFeedbackSectionWidget(
          title: context.l10n.styleAestheticAnalysis,
          details: outfitCheck.styleAesthetic,
          detailsIcons: outfitCheck.styleAestheticIcons,
          initialExpanded: true,
        ),
        const SizedBox(height: 32),
        AiStylistOutfitCheckFeedbackSectionWidget(
          title: context.l10n.colorPatternInsights,
          details: outfitCheck.colorPattern,
          detailsIcons: outfitCheck.colorPatternIcons,
        ),
        const SizedBox(height: 32),
        AiStylistOutfitCheckFeedbackSectionWidget(
          title: context.l10n.fitProportionFeedback,
          details: outfitCheck.fitProportion,
          detailsIcons: outfitCheck.fitProportionIcons,
        ),
        const SizedBox(height: 32),
        AiStylistOutfitCheckFeedbackSectionWidget(
          title: context.l10n.weatherOccasionSuitability,
          details: outfitCheck.weatherOccasion,
          detailsIcons: outfitCheck.weatherOccasionIcons,
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}
