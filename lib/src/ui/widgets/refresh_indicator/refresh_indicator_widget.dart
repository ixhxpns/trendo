import 'package:flutter/material.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class CustomRefreshIndicatorWidget extends StatelessWidget {
  const CustomRefreshIndicatorWidget({super.key, required this.onRefresh, required this.child});

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      displacement: 50,
      edgeOffset: 12,
      color: AppColors.white,
      backgroundColor: AppColors.blue,
      child: child,
    );
  }
}
