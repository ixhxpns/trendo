import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/profile_preferences_entity.dart';

part 'profile_preferences_brand_category_entity.g.dart';

@JsonSerializable()
class BrandCategoryProfilePreferencesEntity {
  final String name;
  final List<ProfilePreferencesEntity> brands;

  const BrandCategoryProfilePreferencesEntity({
    required this.name,
    required this.brands,
  });

  factory BrandCategoryProfilePreferencesEntity.fromJson(Map<String, dynamic> json) => _$BrandCategoryProfilePreferencesEntityFromJson(json);
  Map<String, dynamic> toJson() => _$BrandCategoryProfilePreferencesEntityToJson(this);
}
