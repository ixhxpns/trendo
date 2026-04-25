import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/helpers/converters/string_to_color_converter.dart';

part 'profile_preferences_entity.g.dart';

@JsonSerializable()
class ProfilePreferencesEntity {
  final int? id;
  final String name;
  final String? description;
  @JsonKey(name: 'imageUrl')
  final String? image;
  @JsonKey(name: 'hex')
  @StringToColorConverter()
  final Color? color;
  final ProfilePreferencesEntity? category;

  ProfilePreferencesEntity({
    required this.name,
    this.id,
    this.description,
    this.image,
    this.color,
    this.category
  });

  factory ProfilePreferencesEntity.fromJson(Map<String, dynamic> json) => _$ProfilePreferencesEntityFromJson(json);

  Map<String, dynamic> toJson() => _$ProfilePreferencesEntityToJson(this);
}
