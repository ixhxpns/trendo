// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_product_entity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShoppingProductEntity _$ShoppingProductEntityFromJson(
  Map<String, dynamic> json,
) => ShoppingProductEntity(
  id: (json['id'] as num?)?.toInt(),
  title: json['title'] as String?,
  photo: json['photo'] as String?,
  brand: json['brand'] as String?,
  link: json['link'] as String?,
  price: json['price'] as String?,
  oldPrice: json['oldPrice'] as String?,
  isFavourite: json['isFavourite'] as bool? ?? false,
);

Map<String, dynamic> _$ShoppingProductEntityToJson(
  ShoppingProductEntity instance,
) => <String, dynamic>{
  'id': ?instance.id,
  'title': ?instance.title,
  'photo': ?instance.photo,
  'brand': ?instance.brand,
  'link': ?instance.link,
  'price': ?instance.price,
  'oldPrice': ?instance.oldPrice,
  'isFavourite': instance.isFavourite,
};
