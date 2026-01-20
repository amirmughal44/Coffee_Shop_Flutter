import 'dart:async';
import '../models/coffee_product.dart';

class MockDataService {
  // Mock coffee products for testing
  static List<CoffeeProduct> getMockCoffees() {
    // Asset images available: gambar_2.jpeg, gambar_3.jpeg, gambar_31.png, gambar_32.png, 
    // gambar_33.png, gambar_34.jpeg, gambar_35.jpeg, foto_restu_1.jpeg, image1.png
    return [
      CoffeeProduct(
        id: '1',
        name: 'Americano',
        description: 'Rich espresso with hot water',
        price: 3.8,
        imageUrl: 'assets/images/gambar_2.jpeg',
        coffeeType: 'Americano',
        milkType: 'Oat Milk',
        rating: 4.3,
        isTrending: true,
        isPopular: true,
      ),
      CoffeeProduct(
        id: '2',
        name: 'Cappuccino',
        description: 'Espresso with steamed milk foam',
        price: 4.2,
        imageUrl: 'assets/images/gambar_3.jpeg',
        coffeeType: 'Cappuccino',
        milkType: 'Almond Milk',
        rating: 4.5,
        isTrending: true,
        isPopular: true,
      ),
      CoffeeProduct(
        id: '3',
        name: 'Latte',
        description: 'Smooth espresso with steamed milk',
        price: 4.5,
        imageUrl: 'assets/images/gambar_34.jpeg',
        coffeeType: 'Latte',
        milkType: 'Soy Milk',
        rating: 4.7,
        isTrending: true,
        isPopular: true,
      ),
      CoffeeProduct(
        id: '4',
        name: 'Espresso',
        description: 'Strong & Bold',
        price: 2.5,
        imageUrl: 'assets/images/gambar_35.jpeg',
        coffeeType: 'Espresso',
        milkType: null,
        rating: 4.2,
        isTrending: false,
        isPopular: true,
      ),
      CoffeeProduct(
        id: '5',
        name: 'Mocha',
        description: 'Chocolate espresso delight',
        price: 5.0,
        imageUrl: 'assets/images/gambar_31.png',
        coffeeType: 'Mocha',
        milkType: 'Whole Milk',
        rating: 4.6,
        isTrending: true,
        isPopular: false,
      ),
      CoffeeProduct(
        id: '6',
        name: 'Macchiato',
        description: 'Espresso with a dash of milk',
        price: 4.0,
        imageUrl: 'assets/images/gambar_32.png',
        coffeeType: 'Macchiato',
        milkType: 'Oat Milk',
        rating: 4.4,
        isTrending: false,
        isPopular: true,
      ),
    ];
  }

  // Get coffees by category
  static List<CoffeeProduct> getCoffeesByCategory(String category) {
    final allCoffees = getMockCoffees();
    
    // Generate 9 products per category
    List<CoffeeProduct> categoryCoffees = [];
    
    switch (category.toLowerCase()) {
      case 'espresso':
        categoryCoffees = _generateCategoryProducts('Espresso', [
          'Classic Espresso', 'Double Espresso', 'Ristretto', 'Lungo',
          'Espresso Con Panna', 'Cortado', 'Doppio', 'Espresso Macchiato', 'Caffe Americano'
        ]);
        break;
      case 'latte':
        categoryCoffees = _generateCategoryProducts('Latte', [
          'Classic Latte', 'Vanilla Latte', 'Caramel Latte', 'Hazelnut Latte',
          'Coconut Latte', 'Almond Latte', 'Oat Milk Latte', 'Soy Latte', 'Iced Latte'
        ]);
        break;
      case 'cold coffee':
        categoryCoffees = _generateCategoryProducts('Cold Coffee', [
          'Iced Americano', 'Cold Brew', 'Iced Cappuccino', 'Frappuccino',
          'Iced Mocha', 'Nitro Cold Brew', 'Iced Latte', 'Affogato', 'Coffee Smoothie'
        ]);
        break;
      case 'special blends':
        categoryCoffees = _generateCategoryProducts('Special Blends', [
          'House Blend', 'Dark Roast', 'Light Roast', 'Decaf Blend',
          'Organic Blend', 'Ethiopian Blend', 'Colombian Blend', 'Brazilian Blend', 'Premium Blend'
        ]);
        break;
      default:
        categoryCoffees = allCoffees;
    }
    
    return categoryCoffees;
  }

  static List<CoffeeProduct> _generateCategoryProducts(String category, List<String> names) {
    final basePrice = 3.5;
    final baseRating = 4.2;
    
    return List.generate(9, (index) {
      return CoffeeProduct(
        id: '${category}_$index',
        name: names[index],
        description: 'Premium ${category} Coffee',
        price: basePrice + (index * 0.3),
        imageUrl: '',
        coffeeType: category,
        milkType: index % 3 == 0 ? 'Oat Milk' : (index % 3 == 1 ? 'Almond Milk' : 'Whole Milk'),
        rating: baseRating + (index % 5) * 0.1,
        isTrending: index < 3,
        isPopular: index % 2 == 0,
      );
    });
  }

  // Get all trending coffees stream (mock)
  static Stream<List<CoffeeProduct>> getTrendingCoffees() {
    return Stream.value(getMockCoffees().where((c) => c.isTrending).toList());
  }

  // Get all coffees with filters (mock)
  static Stream<List<CoffeeProduct>> getCoffees({
    String? coffeeType,
    String? milkType,
    bool? isTrending,
    bool? isPopular,
    double? maxPrice,
  }) {
    List<CoffeeProduct> coffees = getMockCoffees();

    if (coffeeType != null && coffeeType.isNotEmpty) {
      coffees = coffees.where((c) => c.coffeeType == coffeeType).toList();
    }

    if (milkType != null && milkType.isNotEmpty) {
      coffees = coffees.where((c) => c.milkType == milkType).toList();
    }

    if (isTrending != null) {
      coffees = coffees.where((c) => c.isTrending == isTrending).toList();
    }

    if (isPopular != null) {
      coffees = coffees.where((c) => c.isPopular == isPopular).toList();
    }

    if (maxPrice != null) {
      coffees = coffees.where((c) => c.price <= maxPrice).toList();
    }

    return Stream.value(coffees);
  }

  // Search coffees (mock)
  static Stream<List<CoffeeProduct>> searchCoffees(String searchQuery) {
    if (searchQuery.isEmpty) {
      return getCoffees();
    }

    final query = searchQuery.toLowerCase();
    final results = getMockCoffees()
        .where((c) =>
            c.name.toLowerCase().contains(query) ||
            c.description.toLowerCase().contains(query))
        .toList();

    return Stream.value(results);
  }
}
