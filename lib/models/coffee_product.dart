class CoffeeProduct {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String coffeeType;
  final String? milkType;
  final double rating;
  final bool isTrending;
  final bool isPopular;

  CoffeeProduct({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.coffeeType,
    this.milkType,
    this.rating = 0.0,
    this.isTrending = false,
    this.isPopular = false,
  });

  factory CoffeeProduct.fromFirestore(Map<String, dynamic> data, String id) {
    return CoffeeProduct(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      imageUrl: data['imageUrl'] ?? '',
      coffeeType: data['coffeeType'] ?? '',
      milkType: data['milkType'],
      rating: (data['rating'] ?? 0.0).toDouble(),
      isTrending: data['isTrending'] ?? false,
      isPopular: data['isPopular'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'coffeeType': coffeeType,
      'milkType': milkType,
      'rating': rating,
      'isTrending': isTrending,
      'isPopular': isPopular,
    };
  }

  // Supabase methods
  factory CoffeeProduct.fromSupabase(Map<String, dynamic> data) {
    return CoffeeProduct(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      imageUrl: data['image_url'] ?? data['imageUrl'] ?? '',
      coffeeType: data['category'] ?? data['coffeeType'] ?? '',
      milkType: data['milk_type'] ?? data['milkType'],
      rating: (data['rating'] ?? 0.0).toDouble(),
      isTrending: data['is_trending'] ?? data['isTrending'] ?? false,
      isPopular: data['is_popular'] ?? data['isPopular'] ?? false,
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'image_url': imageUrl,
      'category': coffeeType,
      'milk_type': milkType,
      'rating': rating,
      'is_trending': isTrending,
      'is_popular': isPopular,
    };
  }
}

