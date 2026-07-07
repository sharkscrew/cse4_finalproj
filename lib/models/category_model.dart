class CategoryModel {
  final int id;
  final String name;
  final String? description;

  const CategoryModel({
    required this.id,
    required this.name,
    this.description,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
    );
  }
}

class CategoryStockModel {
  final int id;
  final String name;
  final int quantity;
  final int itemCount;

  const CategoryStockModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.itemCount,
  });

  factory CategoryStockModel.fromJson(Map<String, dynamic> json) {
    return CategoryStockModel(
      id: json['id'] as int,
      name: json['name'] as String,
      quantity: json['quantity'] as int? ?? 0,
      itemCount: json['itemCount'] as int? ?? 0,
    );
  }
}
