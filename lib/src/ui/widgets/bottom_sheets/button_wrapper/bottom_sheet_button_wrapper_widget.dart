import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/layout_padding.dart';

final class BottomSheetButtonWrapperWidget extends StatelessWidget {
  const BottomSheetButtonWrapperWidget({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: DecoratedBox(
        decoration: Theme.of(context).brightness == Brightness.light
            ? BoxDecoration(border: Border(top: BorderSide(color: AppColors.whiteSmoke)))
            : BoxDecoration(color: AppColors.dark2500),
        child: Padding(
          padding: CustomLayoutPadding.defaultBottomSheetChildPadding.copyWith(top: 12, bottom: 12),
          child: child,
        ),
      ),
    );
  }
}
