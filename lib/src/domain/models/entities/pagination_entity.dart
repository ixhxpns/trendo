class PaginationEntity<T> {
  final List<T> items;
  final int totalItems;
  final int totalPages;
  final int currentPage;
  final int itemsPerPage;
  final int itemsCount;
  final int maxAvailableItems;

  PaginationEntity({
    required this.items,
    required this.totalItems,
    required this.totalPages,
    required this.currentPage,
    required this.itemsPerPage,
    required this.itemsCount,
    this.maxAvailableItems = 10,
  });

  factory PaginationEntity.fromJson(Map<String, dynamic> json, T Function(Object? json) fromJsonT) {
    final meta = json['meta'] as Map<String, dynamic>;
    final items = (json['items'] as List).map(fromJsonT).toList();
    return PaginationEntity(
      items: items,
      totalItems: meta['totalItems'] as int,
      totalPages: meta['totalPages'] as int,
      currentPage: meta['currentPage'] as int,
      itemsPerPage: meta['itemsPerPage'] as int,
      itemsCount: meta['itemCount'] as int,
      maxAvailableItems: meta['maxAvailableItems'] != null ? meta['maxAvailableItems'] as int : 10,
    );
  }

  Map<String, dynamic> toJson(Map<String, dynamic> Function(T value) toJsonT) {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['items'] = items.map(toJsonT).toList();
    data['totalItems'] = totalItems;
    data['totalPages'] = totalPages;
    data['currentPage'] = currentPage;
    data['itemsPerPage'] = itemsPerPage;
    data['itemCount'] = itemsCount;
    data['maxAvailableItems'] = maxAvailableItems;
    return data;
  }
}
