import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';

class AppLinearProgressIndicator extends StatelessWidget {
  const AppLinearProgressIndicator({super.key});

  @override
  Widget build(BuildContext context) {
    return const LinearProgressIndicator(
      color: AppColors.blue,
      backgroundColor: AppColors.flashWhite,
    );
  }
}
