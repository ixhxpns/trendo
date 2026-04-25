class WardrobeNewItemDto {
  final String name;
  final List<int> colorIds;
  final String pattern;
  final String? brand;
  final String image;
  final String description;
  final int? subcategoryId;

  WardrobeNewItemDto({
    required this.name,
    required this.colorIds,
    required this.pattern,
    this.brand,
    required this.image,
    required this.description,
    required this.subcategoryId,
  });

  factory WardrobeNewItemDto.fromJson(Map<String, dynamic> json) {
    return WardrobeNewItemDto(
      name: json['name'] as String,
      colorIds: (json['color'] as List<dynamic>).map((item) => item['id'] as int).toList(),
      pattern: json['pattern'] as String,
      brand: json['brand'] as String?,
      image: json['url'] as String,
      description: json['description'] as String,
      subcategoryId: json['subcategory']?['id'],
    );
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['description'] = description;
    data['colorIds'] = colorIds;
    data['pattern'] = pattern;
    data['image'] = image;
    data['subcategoryId'] = subcategoryId;
    return data;
  }
}
