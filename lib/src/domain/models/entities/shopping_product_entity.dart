import 'package:json_annotation/json_annotation.dart';

part 'shopping_product_entity.g.dart';

@JsonSerializable(includeIfNull: false)
class ShoppingProductEntity {
  final int? id;
  final String? title;
  final String? photo;
  final String? brand;
  final String? link;
  final String? price;
  final String? oldPrice;
  final bool isFavourite;

  const ShoppingProductEntity({
    this.id,
    this.title,
    this.photo,
    this.brand,
    this.link,
    this.price,
    this.oldPrice,
    this.isFavourite = false,
  });

  ShoppingProductEntity copyWith({
    int? id,
    String? title,
    String? photo,
    String? brand,
    String? link,
    String? price,
    String? oldPrice,
    bool? isFavourite,
  }) {
    return ShoppingProductEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      photo: photo ?? this.photo,
      brand: brand ?? this.brand,
      link: link ?? this.link,
      price: price ?? this.price,
      oldPrice: oldPrice ?? this.oldPrice,
      isFavourite: isFavourite ?? this.isFavourite,
    );
  }

  factory ShoppingProductEntity.fromJson(Map<String, dynamic> json) => _$ShoppingProductEntityFromJson(json);
  Map<String, dynamic> toJson() => _$ShoppingProductEntityToJson(this);
}
