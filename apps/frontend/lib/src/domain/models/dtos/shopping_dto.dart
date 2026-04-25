import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/enums/country_enum.dart';
import 'package:trendo/src/enums/gender_enum.dart';
import 'package:trendo/src/localizations/app_localisation_singleton.dart';

part 'shopping_dto.g.dart';

@JsonSerializable()
class ShoppingDto {
  final String category;
  final String subcategory;
  final Gender gender;
  final ShoppingCountry country;
  final String color;
  final String brand;
  final int limit;
  final bool discount;

  ShoppingDto({
    required String category,
    required this.gender,
    this.subcategory = '',
    this.country = ShoppingCountry.germany,
    this.color = '',
    this.brand = '',
    this.limit = 6,
    bool discount = false,
  })  : category = category == 'Discount & Deals' ? 'Hat' : category,
        discount = discount || category == 'Discount & Deals';

  ShoppingDto copyWith({
    String? category,
    String? subcategory,
    Gender? gender,
    ShoppingCountry? country,
    String? color,
    String? brand,
    int? limit,
    bool? discount,
  }) {
    return ShoppingDto(
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      gender: gender ?? this.gender,
      country: country ?? this.country,
      color: color ?? this.color,
      brand: brand ?? this.brand,
      limit: limit ?? this.limit,
      discount: discount ?? this.discount,
    );
  }

  Map<String, dynamic> queryMap({isSubcategory = false}) {
    final String category = isSubcategory && subcategory.isNotEmpty ? subcategory : this.category;
    final String gender = this.gender.value == Gender.other.value ? '' : this.gender.label.toLowerCase();
    final String brand = this.brand == AppLocalisationSingleton.l10n!.otherBrands ? '' : this.brand;
    return {
      'search': '$category $gender $color $brand ${discount ? 'discount' : ''}'.trim(),
      'country': country.code,
      'limit': limit,
    };
  }

  factory ShoppingDto.fromJson(Map<String, dynamic> json) => _$ShoppingDtoFromJson(json);

  Map<String, dynamic> toJson() => _$ShoppingDtoToJson(this);
}
