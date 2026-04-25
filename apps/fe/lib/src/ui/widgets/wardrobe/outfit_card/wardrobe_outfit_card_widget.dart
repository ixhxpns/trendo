import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/icon_theme.dart';

final class WardrobeOutfitCardWidget extends StatelessWidget {
  const WardrobeOutfitCardWidget({
    super.key,
    required this.child,
  })  : cardId = null,
        isSelected = null,
        onSelect = null,
        _showRadio = false,
        _onlyBorder = false;

  const WardrobeOutfitCardWidget.onlyBorder({
    super.key,
    required this.child,
  })  : cardId = null,
        isSelected = null,
        onSelect = null,
        _showRadio = false,
        _onlyBorder = true;

  const WardrobeOutfitCardWidget.withCheckbox({
    super.key,
    required this.child,
    required this.cardId,
    required this.isSelected,
    required this.onSelect,
  })  : _showRadio = true,
        _onlyBorder = false;

  final Widget child;
  final int? cardId;
  final bool? isSelected;
  final void Function(int selectedId)? onSelect;
  final bool _showRadio;
  final bool _onlyBorder;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        _onlyBorder
            ? DottedBorder(
                dashPattern: [9, 4],
                strokeWidth: 1,
                color:Theme.of(context).extension<IconColorsThemeExtension>()!.darkWhiteLightGrey!,
                borderType: BorderType.RRect,
                borderPadding: EdgeInsets.all(2),
                radius: Radius.circular(12),
                child: _CardBody(onlyBorder: _onlyBorder, child: child),
              )
            : _CardBody(onlyBorder: _onlyBorder, child: child),
        _showRadio
            ? Positioned(
                top: 0,
                right: 0,
                child: Radio(
                  value: cardId,
                  groupValue: isSelected! ? cardId : null,
                  onChanged: (value) {
                    if (value != null) {
                      onSelect!(value);
                    }
                  },
                  visualDensity: const VisualDensity(horizontal: -3, vertical: -3),
                ),
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}

final class _CardBody extends StatelessWidget {
  const _CardBody({
    required bool onlyBorder,
    required this.child,
  }) : _onlyBorder = onlyBorder;

  final bool _onlyBorder;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _onlyBorder ? Colors.transparent : AppColors.flashWhite,
        borderRadius: BorderRadius.circular(12),
      ),
      constraints: const BoxConstraints(minHeight: 200, minWidth: 100, maxHeight: 250, maxWidth: 150),
      clipBehavior: Clip.hardEdge,
      child: child,
    );
  }
}
