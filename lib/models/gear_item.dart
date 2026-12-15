class GearItem {
  final int? id;
  final String name;
  final String category;
  final int price;
  final String description;
  final String? imagePath;

  const GearItem({
    this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    this.imagePath,
  });

  GearItem copyWith({
    int? id,
    String? name,
    String? category,
    int? price,
    String? description,
    String? imagePath,
  }) {
    return GearItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      description: description ?? this.description,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'description': description,
      'image_path': imagePath,
    };
  }

  factory GearItem.fromMap(Map<String, dynamic> map) {
    return GearItem(
      id: map['id'] as int?,
      name: (map['name'] as String?) ?? '',
      category: (map['category'] as String?) ?? 'Kamera',
      price: (map['price'] as int?) ?? 0,
      description: (map['description'] as String?) ?? '',
      imagePath: map['image_path'] as String?,
    );
  }
}