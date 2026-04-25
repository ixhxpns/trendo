// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shopping_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ShoppingDto _$ShoppingDtoFromJson(Map<String, dynamic> json) => ShoppingDto(
  category: json['category'] as String,
  gender: $enumDecode(_$GenderEnumMap, json['gender']),
  subcategory: json['subcategory'] as String? ?? '',
  country:
      $enumDecodeNullable(_$ShoppingCountryEnumMap, json['country']) ??
      ShoppingCountry.germany,
  color: json['color'] as String? ?? '',
  brand: json['brand'] as String? ?? '',
  limit: (json['limit'] as num?)?.toInt() ?? 6,
  discount: json['discount'] as bool? ?? false,
);

Map<String, dynamic> _$ShoppingDtoToJson(ShoppingDto instance) =>
    <String, dynamic>{
      'category': instance.category,
      'subcategory': instance.subcategory,
      'gender': _$GenderEnumMap[instance.gender]!,
      'country': _$ShoppingCountryEnumMap[instance.country]!,
      'color': instance.color,
      'brand': instance.brand,
      'limit': instance.limit,
      'discount': instance.discount,
    };

const _$GenderEnumMap = {
  Gender.male: 'male',
  Gender.female: 'female',
  Gender.other: 'other',
};

const _$ShoppingCountryEnumMap = {
  ShoppingCountry.belgium: 'belgium',
  ShoppingCountry.denmark: 'denmark',
  ShoppingCountry.france: 'france',
  ShoppingCountry.germany: 'germany',
  ShoppingCountry.ireland: 'ireland',
  ShoppingCountry.italy: 'italy',
  ShoppingCountry.netherlands: 'netherlands',
  ShoppingCountry.poland: 'poland',
  ShoppingCountry.portugal: 'portugal',
  ShoppingCountry.spain: 'spain',
  ShoppingCountry.sweden: 'sweden',
  ShoppingCountry.unitedKingdom: 'unitedKingdom',
};
