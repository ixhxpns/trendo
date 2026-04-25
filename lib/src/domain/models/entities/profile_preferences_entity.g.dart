// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'profile_preferences_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProfilePreferencesEntity _$ProfilePreferencesEntityFromJson(
  Map<String, dynamic> json,
) => ProfilePreferencesEntity(
  name: json['name'] as String,
  id: (json['id'] as num?)?.toInt(),
  description: json['description'] as String?,
  image: json['imageUrl'] as String?,
  color: _$JsonConverterFromJson<String, Color>(
    json['hex'],
    const StringToColorConverter().fromJson,
  ),
  category: json['category'] == null
      ? null
      : ProfilePreferencesEntity.fromJson(
          json['category'] as Map<String, dynamic>,
        ),
);

Map<String, dynamic> _$ProfilePreferencesEntityToJson(
  ProfilePreferencesEntity instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'description': instance.description,
  'imageUrl': instance.image,
  'hex': _$JsonConverterToJson<String, Color>(
    instance.color,
    const StringToColorConverter().toJson,
  ),
  'category': instance.category,
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

Json? _$JsonConverterToJson<Json, Value>(
  Value? value,
  Json? Function(Value value) toJson,
) => value == null ? null : toJson(value);
