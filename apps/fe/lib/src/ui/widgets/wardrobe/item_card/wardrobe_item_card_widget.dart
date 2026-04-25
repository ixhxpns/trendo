import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:trendo/src/resources/resources.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class WardrobeItemCardWidget extends StatelessWidget {
  const WardrobeItemCardWidget({
    super.key,
    required this.child,
  })  : cardId = null,
        isSelected = null,
        onSelect = null,
        _showCheckbox = false,
        _onlyBorder = false;

  const WardrobeItemCardWidget.onlyBorder({
    super.key,
    required this.child,
  })  : cardId = null,
        isSelected = null,
        onSelect = null,
        _showCheckbox = false,
        _onlyBorder = true;

  const WardrobeItemCardWidget.withCheckbox({
    super.key,
    required this.child,
    required this.cardId,
    required this.isSelected,
    required this.onSelect,
  })  : _showCheckbox = true,
        _onlyBorder = false;

  final Widget child;
  final int? cardId;
  final bool? isSelected;
  final void Function(int selectedId)? onSelect;
  final bool _showCheckbox;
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
                color: AppColors.gray,
                borderType: BorderType.RRect,
                borderPadding: EdgeInsets.all(2),
                radius: Radius.circular(12),
                child: _ItemCardBody(onlyBorder: _onlyBorder, child: child),
              )
            : _ItemCardBody(onlyBorder: _onlyBorder, child: child),
        _showCheckbox
            ? Positioned(
                top: 0,
                right: 0,
                child: IconButton(
                  onPressed: () {
                    onSelect!(cardId!);
                  },
                  icon: SvgPicture.asset(
                    isSelected! ? AppIcons.checkmarkFilled : AppIcons.plusFilled,
                    width: 24,
                    height: 24,
                    colorFilter: isSelected! ? const ColorFilter.mode(AppColors.blue, BlendMode.srcIn) : null,
                  ),
                  padding: EdgeInsets.zero,
                  visualDensity: const VisualDensity(horizontal: -3, vertical: -3),
                ),
              )
            : const SizedBox.shrink(),
      ],
    );
  }
}

final class _ItemCardBody extends StatelessWidget {
  const _ItemCardBody({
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
      constraints: const BoxConstraints(minHeight: 100, minWidth: 100, maxHeight: 110, maxWidth: 110),
      clipBehavior: Clip.hardEdge,
      child: child,
    );
  }
}
