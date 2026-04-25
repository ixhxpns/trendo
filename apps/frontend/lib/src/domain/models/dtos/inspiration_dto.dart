class InspirationDto {
  int? id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String image;

  InspirationDto({
    required this.id,
    this.createdAt,
    this.updatedAt,
    required this.image,
  });

  factory InspirationDto.fromJson(Map<String, dynamic> json) {
    return InspirationDto(
      id: int.tryParse('${json['id']}'),
      createdAt: DateTime.tryParse('${json['createdAt']}'),
      updatedAt: DateTime.tryParse('${json['updatedAt']}'),
      image: '${json['image'] ?? ''}',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt?.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
      'image': image,
    };
  }
}
