class Product {
  final String id, name, image, category, description;
  final double price, rating;
  final int sold;

  Product({
    required this.id, required this.name, required this.price,
    required this.image, required this.category, required this.description,
    required this.rating, required this.sold,
  });

 factory Product.fromJson(Map<String, dynamic> json) {
  return Product(
    id: json['_id'] as String? ?? '',
    name: json['name'] as String? ?? '',
    price: (json['price'] ?? 0).toDouble(),
  
    description: json['description'] as String? ?? 'No description available.', 
    image: json['image'] as String? ?? json['imageUrl'] as String? ?? '',
    category: json['category'] as String? ?? '',
    rating: (json['rating'] ?? 4.5).toDouble(),
    sold: json['sold'] as int? ?? 0,
  );
}
}