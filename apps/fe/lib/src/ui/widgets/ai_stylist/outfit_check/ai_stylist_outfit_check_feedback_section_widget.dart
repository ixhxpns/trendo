import 'package:flutter/material.dart';
import 'package:trendo/src/domain/models/entities/outfit_check_entity.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/ui/widgets/ai_stylist/outfit_check/ai_stylist_outfit_check_feedback_section_card_widget.dart';

final class AiStylistOutfitCheckFeedbackSectionWidget extends StatefulWidget {
  const AiStylistOutfitCheckFeedbackSectionWidget({
    super.key,
    required this.title,
    this.details = const [],
    this.detailsIcons = const [],
    this.initialExpanded = false,
  });

  final String title;
  final List<OutfitAiCheckDetailEntity> details;
  final List<String> detailsIcons;
  final bool initialExpanded;

  @override
  State<AiStylistOutfitCheckFeedbackSectionWidget> createState() => _AiStylistOutfitCheckFeedbackSectionWidgetState();
}

final class _AiStylistOutfitCheckFeedbackSectionWidgetState extends State<AiStylistOutfitCheckFeedbackSectionWidget> with TickerProviderStateMixin {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initialExpanded;
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        InkWell(
          onTap: _toggleExpanded,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            spacing: 4,
            children: [
              Flexible(
                child: Text(
                  widget.title,
                  style: Theme.of(context).extension<CustomTextThemeExtension>()?.aiStylistFeedbackSectionTitle,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              AnimatedRotation(
                turns: _isExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(Icons.keyboard_arrow_down, size: 32, color: Theme.of(context).brightness == Brightness.light ? AppColors.night : AppColors.white),
              )
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: _isExpanded
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: List<AiStylistOutfitCheckFeedbackSectionCardWidget>.generate(
                    widget.details.length,
                    (index) => AiStylistOutfitCheckFeedbackSectionCardWidget(
                      title: widget.details[index].metric,
                      svgIcon: widget.detailsIcons[index < widget.detailsIcons.length ? index : 0],
                      description: widget.details[index].description,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
