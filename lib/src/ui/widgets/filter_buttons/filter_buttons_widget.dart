import 'package:flutter/material.dart';
import 'package:trendo/src/domain/models/entities/filter_button_entity.dart';
import 'package:trendo/src/helpers/extensions/custom_text_theme_extension.dart';
import 'package:trendo/src/themes/icon_theme.dart';
import 'package:trendo/src/themes/layout_padding.dart';

final class FilterButtonsWidget extends StatefulWidget {
  const FilterButtonsWidget({
    super.key,
    required this.buttonList,
    required this.onSelected,
  });

  final List<FilterButtonEntity> buttonList;
  final void Function(int selectedFilterId) onSelected;

  @override
  State<FilterButtonsWidget> createState() => _FilterButtonsWidgetState();
}

class _FilterButtonsWidgetState extends State<FilterButtonsWidget> {
  int _selectedButtonIndex = 0;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: CustomLayoutPadding.defaultScreenPadding.left),
      child: Row(
          spacing: 4,
          children: widget.buttonList
              .asMap()
              .entries
              .map((button) => ChoiceChip(
                    label: Text(button.value.label),
                    selected: _selectedButtonIndex == button.key,
                    onSelected: (selected) {
                      setState(() {
                        _selectedButtonIndex = button.key;
                        widget.onSelected(button.value.id);
                      });
                    },
                    labelStyle: Theme.of(context).extension<CustomTextThemeExtension>()?.chipLabelTextStyle.copyWith(
                        color: _selectedButtonIndex == button.key
                            ? Theme.of(context).extension<IconColorsThemeExtension>()?.dark2500LightWhite
                            : Theme.of(context).extension<IconColorsThemeExtension>()?.darkBlue300LightSilver),
                    visualDensity: const VisualDensity(vertical: -4),
                  ))
              .toList()),
    );
  }
}
