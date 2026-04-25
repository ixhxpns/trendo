import 'package:flutter/material.dart';
import 'package:trendo/src/enums/profile_preferences_screen_enum.dart';

class ProfilePreferencesStepEntity {
  final Widget Function(String?) widget;
  final ProfilePreferencesScreen widgetName;

  ProfilePreferencesStepEntity({required this.widget, required this.widgetName});
}
