class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.priceXof,
    required this.images,
    required this.isWinning,
  });

  final String id;
  final String name;
  final String description;
  final int priceXof;
  final List<String> images;
  final bool isWinning;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        id: json['id'] as String,
        name: json['name'] as String,
        description: (json['description'] as String?) ?? '',
        priceXof: (json['price'] as num).toInt(),
        images: (json['images'] as List<dynamic>? ?? const []).cast<String>(),
        isWinning: json['winning_product'] as bool? ?? false,
      );
}
