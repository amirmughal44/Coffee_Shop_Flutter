import '../models/coffee_product.dart';

class MockDataService {
  // Mock Categories
  static final List<Map<String, dynamic>> mockCategories = [
    {
      'id': 'cat1',
      'name': 'Espresso',
      'image_url': 'https://images.unsplash.com/photo-1510591509098-f4fdc6d0ff04?w=400',
      'order_index': 1,
    },
    {
      'id': 'cat2',
      'name': 'Latte',
      'image_url': 'https://images.unsplash.com/photo-1561882468-9110e03e0f78?w=400',
      'order_index': 2,
    },
    {
      'id': 'cat3',
      'name': 'Cold Coffee',
      'image_url': 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=400',
      'order_index': 3,
    },
    {
      'id': 'cat4',
      'name': 'Cappuccino',
      'image_url': 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=400',
      'order_index': 4,
    },
  ];

  // Mock Products
  static final List<Map<String, dynamic>> mockProducts = [
    // Espresso
    {
      'id': 'prod1',
      'name': 'Classic Espresso',
      'description': 'Rich and bold espresso shot',
      'price': 3.50,
      'image_url': 'https://images.unsplash.com/photo-1510591509098-f4fdc6d0ff04?w=400&h=400&fit=crop',
      'category_id': 'cat1',
      'rating': 4.5,
      'is_trending': true,
      'is_popular': true,
      'is_active': true,
    },
    {
      'id': 'prod2',
      'name': 'Double Espresso',
      'description': 'Extra strong double shot',
      'price': 4.50,
      'image_url': 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=400&h=400&fit=crop',
      'category_id': 'cat1',
      'rating': 4.7,
      'is_trending': true,
      'is_popular': false,
      'is_active': true,
    },
    {
      'id': 'prod3',
      'name': 'Espresso Macchiato',
      'description': 'Espresso with a touch of milk',
      'price': 4.00,
      'image_url': 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400&h=400&fit=crop',
      'category_id': 'cat1',
      'rating': 4.3,
      'is_trending': false,
      'is_popular': true,
      'is_active': true,
    },
    
    // Latte
    {
      'id': 'prod4',
      'name': 'Vanilla Latte',
      'description': 'Smooth latte with vanilla syrup',
      'price': 5.00,
      'image_url': 'https://images.unsplash.com/photo-1561882468-9110e03e0f78?w=400&h=400&fit=crop',
      'category_id': 'cat2',
      'rating': 4.8,
      'is_trending': true,
      'is_popular': true,
      'is_active': true,
    },
    {
      'id': 'prod5',
      'name': 'Caramel Latte',
      'description': 'Sweet caramel flavored latte',
      'price': 5.50,
      'image_url': 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=400&h=400&fit=crop',
      'category_id': 'cat2',
      'rating': 4.6,
      'is_trending': true,
      'is_popular': false,
      'is_active': true,
    },
    {
      'id': 'prod6',
      'name': 'Hazelnut Latte',
      'description': 'Nutty and creamy latte',
      'price': 5.25,
      'image_url': 'https://images.unsplash.com/photo-1511920170033-f8396924c348?w=400&h=400&fit=crop',
      'category_id': 'cat2',
      'rating': 4.4,
      'is_trending': false,
      'is_popular': true,
      'is_active': true,
    },
    
    // Cold Coffee
    {
      'id': 'prod7',
      'name': 'Iced Americano',
      'description': 'Refreshing cold espresso',
      'price': 4.00,
      'image_url': 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=400&h=400&fit=crop',
      'category_id': 'cat3',
      'rating': 4.5,
      'is_trending': true,
      'is_popular': true,
      'is_active': true,
    },
    {
      'id': 'prod8',
      'name': 'Cold Brew',
      'description': 'Smooth cold brewed coffee',
      'price': 4.50,
      'image_url': 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?w=400&h=400&fit=crop',
      'category_id': 'cat3',
      'rating': 4.7,
      'is_trending': true,
      'is_popular': false,
      'is_active': true,
    },
    {
      'id': 'prod9',
      'name': 'Iced Latte',
      'description': 'Creamy iced coffee',
      'price': 5.00,
      'image_url': 'https://images.unsplash.com/photo-1517487881594-2787fef5ebf7?w=400&h=400&fit=crop',
      'category_id': 'cat3',
      'rating': 4.6,
      'is_trending': false,
      'is_popular': true,
      'is_active': true,
    },
    
    // Cappuccino
    {
      'id': 'prod10',
      'name': 'Classic Cappuccino',
      'description': 'Perfect foam and espresso balance',
      'price': 4.50,
      'image_url': 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?w=400&h=400&fit=crop',
      'category_id': 'cat4',
      'rating': 4.8,
      'is_trending': true,
      'is_popular': true,
      'is_active': true,
    },
    {
      'id': 'prod11',
      'name': 'Mocha Cappuccino',
      'description': 'Chocolate infused cappuccino',
      'price': 5.00,
      'image_url': 'https://images.unsplash.com/photo-1511920170033-f8396924c348?w=400&h=400&fit=crop',
      'category_id': 'cat4',
      'rating': 4.7,
      'is_trending': false,
      'is_popular': true,
      'is_active': true,
    },
    {
      'id': 'prod12',
      'name': 'Cinnamon Cappuccino',
      'description': 'Spiced cappuccino delight',
      'price': 4.75,
      'image_url': 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?w=400&h=400&fit=crop',
      'category_id': 'cat4',
      'rating': 4.5,
      'is_trending': false,
      'is_popular': false,
      'is_active': true,
    },
  ];

  // Mock Orders
  static final List<Map<String, dynamic>> mockOrders = [
    {
      'id': 'order1',
      'user_id': 'user1',
      'total_amount': 15.50,
      'delivery_type': 'takeaway',
      'payment_method': 'Cash',
      'status': 'pending',
      'created_at': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
      'order_items': [
        {
          'product_name': 'Vanilla Latte',
          'quantity': 2,
          'price': 5.00,
        },
        {
          'product_name': 'Classic Espresso',
          'quantity': 1,
          'price': 3.50,
        },
      ],
    },
    {
      'id': 'order2',
      'user_id': 'user2',
      'total_amount': 9.00,
      'delivery_type': 'delivery',
      'payment_method': 'Card',
      'status': 'completed',
      'created_at': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
      'order_items': [
        {
          'product_name': 'Cold Brew',
          'quantity': 2,
          'price': 4.50,
        },
      ],
    },
    {
      'id': 'order3',
      'user_id': 'user1',
      'total_amount': 10.00,
      'delivery_type': 'takeaway',
      'payment_method': 'Cash',
      'status': 'completed',
      'created_at': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
      'order_items': [
        {
          'product_name': 'Caramel Latte',
          'quantity': 2,
          'price': 5.00,
        },
      ],
    },
  ];

  // Get all products
  static Future<List<Map<String, dynamic>>> getAllProducts() async {
    await Future.delayed(const Duration(milliseconds: 500)); // Simulate network delay
    return List.from(mockProducts);
  }

  // Get products by category
  static Future<List<Map<String, dynamic>>> getProductsByCategory(String categoryId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return mockProducts.where((p) => p['category_id'] == categoryId).toList();
  }

  // Get all categories
  static Future<List<Map<String, dynamic>>> getAllCategories() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.from(mockCategories);
  }

  // Get all orders
  static Future<List<Map<String, dynamic>>> getAllOrders() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List.from(mockOrders);
  }

  // Add order
  static Future<void> addOrder(Map<String, dynamic> order) async {
    await Future.delayed(const Duration(milliseconds: 300));
    mockOrders.add(order);
  }

  // Add product
  static Future<Map<String, dynamic>> addProduct(Map<String, dynamic> product) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newProduct = {
      ...product,
      'id': 'prod${mockProducts.length + 1}',
      'created_at': DateTime.now().toIso8601String(),
    };
    mockProducts.add(newProduct);
    return newProduct;
  }

  // Update product
  static Future<void> updateProduct(String id, Map<String, dynamic> updates) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = mockProducts.indexWhere((p) => p['id'] == id);
    if (index != -1) {
      mockProducts[index] = {...mockProducts[index], ...updates};
    }
  }

  // Delete product
  static Future<void> deleteProduct(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    mockProducts.removeWhere((p) => p['id'] == id);
  }

  // Add category
  static Future<Map<String, dynamic>> addCategory(Map<String, dynamic> category) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final newCategory = {
      ...category,
      'id': 'cat${mockCategories.length + 1}',
      'created_at': DateTime.now().toIso8601String(),
    };
    mockCategories.add(newCategory);
    return newCategory;
  }

  // Update category
  static Future<void> updateCategory(String id, Map<String, dynamic> updates) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = mockCategories.indexWhere((c) => c['id'] == id);
    if (index != -1) {
      mockCategories[index] = {...mockCategories[index], ...updates};
    }
  }

  // Delete category
  static Future<void> deleteCategory(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    mockCategories.removeWhere((c) => c['id'] == id);
  }

  // Update order status
  static Future<void> updateOrderStatus(String orderId, String status) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = mockOrders.indexWhere((o) => o['id'] == orderId);
    if (index != -1) {
      mockOrders[index]['status'] = status;
    }
  }

  // Get sales stats
  static Future<Map<String, dynamic>> getSalesStats() async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    double totalRevenue = 0;
    int pendingOrders = 0;
    int completedOrders = 0;
    
    for (var order in mockOrders) {
      totalRevenue += (order['total_amount'] as num).toDouble();
      if (order['status'] == 'pending') pendingOrders++;
      if (order['status'] == 'completed') completedOrders++;
    }
    
    return {
      'totalRevenue': totalRevenue,
      'totalOrders': mockOrders.length,
      'pendingOrders': pendingOrders,
      'completedOrders': completedOrders,
    };
  }

  // Get product stats
  static Future<Map<String, dynamic>> getProductStats() async {
    await Future.delayed(const Duration(milliseconds: 300));
    
    int activeProducts = mockProducts.where((p) => p['is_active'] == true).length;
    int trendingProducts = mockProducts.where((p) => p['is_trending'] == true).length;
    
    return {
      'totalProducts': mockProducts.length,
      'activeProducts': activeProducts,
      'trendingProducts': trendingProducts,
    };
  }

  // Convert to CoffeeProduct models
  static List<CoffeeProduct> getProductsAsCoffeeProducts() {
    return mockProducts.map((p) => CoffeeProduct(
      id: p['id'],
      name: p['name'],
      description: p['description'],
      price: (p['price'] as num).toDouble(),
      imageUrl: p['image_url'],
      coffeeType: p['name'],
      rating: (p['rating'] as num?)?.toDouble() ?? 0.0,
      isTrending: p['is_trending'] ?? false,
      isPopular: p['is_popular'] ?? false,
    )).toList();
  }

  // Get products by category as CoffeeProduct models
  static List<CoffeeProduct> getProductsByCategoryAsCoffeeProducts(String categoryName) {
    final category = mockCategories.firstWhere(
      (c) => c['name'] == categoryName,
      orElse: () => {'id': ''},
    );
    
    if (category['id'] == '') return [];
    
    return mockProducts
        .where((p) => p['category_id'] == category['id'])
        .map((p) => CoffeeProduct(
          id: p['id'],
          name: p['name'],
          description: p['description'],
          price: (p['price'] as num).toDouble(),
          imageUrl: p['image_url'],
          coffeeType: p['name'],
          rating: (p['rating'] as num?)?.toDouble() ?? 0.0,
          isTrending: p['is_trending'] ?? false,
          isPopular: p['is_popular'] ?? false,
        ))
        .toList();
  }
}
