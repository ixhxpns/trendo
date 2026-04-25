import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class ProgressLoaderWidget extends StatelessWidget {
  const ProgressLoaderWidget({super.key, this.isButtonLoader = false});

  final bool isButtonLoader;

  @override
  Widget build(BuildContext context) {
    return isButtonLoader
        ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2))
        : const Center(child: SizedBox(width: 50, height: 50, child: CircularProgressIndicator(color: AppColors.silver)));
  }
}
