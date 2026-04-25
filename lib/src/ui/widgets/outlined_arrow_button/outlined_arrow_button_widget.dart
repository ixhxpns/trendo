import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';
import 'package:trendo/src/themes/icon_theme.dart';

class OutlinedArrowButtonWidget extends StatelessWidget {
  const OutlinedArrowButtonWidget({
    super.key,
    required this.icon,
    required this.text,
    required this.onTap,
  });

  final Widget icon;
  final String text;
  final void Function() onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: Theme.of(context).brightness == Brightness.light ? const BorderSide(color: AppColors.flashWhite, width: 1, style: BorderStyle.solid) : null,
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                icon,
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    text,
                    style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? AppColors.night : AppColors.lightBlue, fontSize: 16, fontWeight: FontWeight.w400),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
           Icon(Icons.arrow_forward_ios_outlined, color: Theme.of(context).extension<IconColorsThemeExtension>()?.darkBlueLightOnyx),
        ],
      ),
    );
  }
}
