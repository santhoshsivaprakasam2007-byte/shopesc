// MODEL: describes what a product looks like
class ProductModel {
  final int? id;
  final String name;
  final double price;
  final String description;
  final String imagePath; // path of image saved on the phone

  ProductModel({
    this.id,
    required this.name,
    required this.price,
    required this.description,
    required this.imagePath,
  });

  // Object -> Map (to save in SQLite)
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'price': price,
    'description': description,
    'imagePath': imagePath,
  };

  // Map -> Object (to read from SQLite)
  factory ProductModel.fromMap(Map<String, dynamic> m) => ProductModel(
    id: m['id'] as int?,
    name: m['name'] as String,
    price: (m['price'] as num).toDouble(),
    description: m['description'] as String,
    imagePath: m['imagePath'] as String,
  );
}
