

class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final String thumbnail;
  final double price;
  final double? discountPercentage;
  final double rating;
  final String brand;

  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.thumbnail,
    required this.price,
    this.discountPercentage,
    required this.rating,
    required this.brand,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      thumbnail: json['thumbnail'],
      price: json['price'].toDouble(),
      discountPercentage: json['discountPercentage']?.toDouble(),
      rating: json['rating'].toDouble(),
      brand: json['brand'] ?? '',
    );
  }

  double get originalPrice => discountPercentage != null 
      ? price / (1 - discountPercentage! / 100) 
      : price;
}
