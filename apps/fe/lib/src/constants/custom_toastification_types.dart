import 'package:flutter/material.dart';
import 'package:toastification/toastification.dart';
import 'package:trendo/src/themes/color_variables.dart';

final class CustomToastificationType {
  CustomToastificationType._();

  static const ToastificationType wardrobeAnalyzing = ToastificationType.custom('analyzing', AppColors.blue, Icons.cloud_upload_rounded);
}