class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.images,
  });

  final int id;
  final String title;
  final double price;
  final String description;
  final List<String> images;

  factory Product.fromJson(Map<String, dynamic> json) {
    final parsedImages =
        (json['images'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((url) => url.isNotEmpty)
            .toList() ??
        <String>[];

    return Product(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title: (json['title'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
      description: (json['description'] ?? '').toString(),
      images: parsedImages,
    );
  }
}
