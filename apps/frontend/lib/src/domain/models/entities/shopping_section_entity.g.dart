// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_section_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShoppingSectionEntity _$ShoppingSectionEntityFromJson(
  Map<String, dynamic> json,
) => ShoppingSectionEntity(
  title: json['title'] as String,
  subtitle: json['subtitle'] as String?,
  products: (json['products'] as List<dynamic>?)
      ?.map((e) => ShoppingProductEntity.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ShoppingSectionEntityToJson(
  ShoppingSectionEntity instance,
) => <String, dynamic>{
  'title': instance.title,
  'subtitle': instance.subtitle,
  'products': instance.products,
};
