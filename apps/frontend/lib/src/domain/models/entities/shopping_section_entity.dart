import 'package:json_annotation/json_annotation.dart';
import 'package:trendo/src/domain/models/entities/shopping_product_entity.dart';

part 'shopping_section_entity.g.dart';

@JsonSerializable()
class ShoppingSectionEntity {
  final String title;
  final String? subtitle;
  final List<ShoppingProductEntity>? products;

  const ShoppingSectionEntity({
    required this.title,
    this.subtitle,
    this.products,
  });

  ShoppingSectionEntity copyWith({
    String? title,
    String? subtitle,
    List<ShoppingProductEntity>? products,
  }) {
    return ShoppingSectionEntity(
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      products: products ?? this.products,
    );
  }

  factory ShoppingSectionEntity.fromJson(Map<String, dynamic> json) => _$ShoppingSectionEntityFromJson(json);
  Map<String, dynamic> toJson() => _$ShoppingSectionEntityToJson(this);
}
