import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';

class SettingsDivider extends StatelessWidget {
  const SettingsDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, thickness: 1, color: Theme.of(context).brightness == Brightness.light ? AppColors.flashWhite : AppColors.dark2400);
  }
}
