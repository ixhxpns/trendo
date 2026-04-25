import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

final class StringToColorConverter extends JsonConverter<Color, String> {
  const StringToColorConverter();
  
  String _intToHex(double value) {
    return (value * 255).toInt().toRadixString(16).padLeft(2, '0');
  }

  @override
  Color fromJson(String json) {
    final int colorNumber = int.tryParse(json.replaceAll('#', 'FF'), radix: 16) ?? 0xFFFFFFFF;
    return Color(colorNumber);
  }

  @override
  String toJson(Color object) {
    return '#${_intToHex(object.r)}${_intToHex(object.g)}${_intToHex(object.b)}';
  }
}