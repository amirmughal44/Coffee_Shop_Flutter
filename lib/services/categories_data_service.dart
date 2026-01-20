import '../models/coffee_product.dart';

class CategoriesDataService {
  // Available images from assets folder - using coffee1 to coffee7 naming
  static final List<String> _assetImages = [
    'assets/images/coffee1.jpeg',
    'assets/images/coffee2.jpeg',
    'assets/images/coffee3.png',
    'assets/images/coffee4.png',
    'assets/images/coffee5.png',
    'assets/images/coffee6.jpeg',
    'assets/images/coffee7.jpeg',
  ];

  // Get image by cycling through available images - ensures proper distribution
  static String _getImage(int index) {
    // Use modulo to cycle through images, ensuring each product gets a unique image
    return _assetImages[index % _assetImages.length];
  }

  // Espresso Category - 30+ items
  static List<CoffeeProduct> getEspressoCoffees() {
    final List<Map<String, dynamic>> espressoData = [
      {'name': 'Classic Espresso', 'desc': 'Rich and bold', 'price': 3.5},
      {'name': 'Double Espresso', 'desc': 'Extra strong', 'price': 4.0},
      {'name': 'Espresso Macchiato', 'desc': 'With foam', 'price': 3.8},
      {'name': 'Espresso Con Panna', 'desc': 'With whipped cream', 'price': 4.2},
      {'name': 'Ristretto', 'desc': 'Short and intense', 'price': 3.6},
      {'name': 'Lungo', 'desc': 'Long espresso', 'price': 3.7},
      {'name': 'Caffè Corretto', 'desc': 'With grappa', 'price': 5.0},
      {'name': 'Espresso Romano', 'desc': 'With lemon', 'price': 3.9},
      {'name': 'Cubano', 'desc': 'Sweet espresso', 'price': 4.1},
      {'name': 'Doppio', 'desc': 'Double shot', 'price': 4.3},
      {'name': 'Espresso Freddo', 'desc': 'Iced espresso', 'price': 4.0},
      {'name': 'Caffè Shakerato', 'desc': 'Shaken espresso', 'price': 4.5},
      {'name': 'Espresso Tonic', 'desc': 'With tonic water', 'price': 4.8},
      {'name': 'Red Eye', 'desc': 'Espresso in coffee', 'price': 4.2},
      {'name': 'Black Eye', 'desc': 'Double espresso', 'price': 4.5},
      {'name': 'Dead Eye', 'desc': 'Triple espresso', 'price': 5.0},
      {'name': 'Espresso Martini', 'desc': 'Cocktail style', 'price': 6.5},
      {'name': 'Affogato', 'desc': 'Espresso over gelato', 'price': 5.5},
      {'name': 'Espresso Panna', 'desc': 'With cream', 'price': 4.3},
      {'name': 'Cortado', 'desc': 'Espresso with milk', 'price': 4.0},
      {'name': 'Piccolo Latte', 'desc': 'Small latte', 'price': 3.9},
      {'name': 'Espresso Bombón', 'desc': 'With condensed milk', 'price': 4.4},
      {'name': 'Caffè Medici', 'desc': 'With chocolate', 'price': 4.6},
      {'name': 'Espresso Romano', 'desc': 'With lemon twist', 'price': 3.8},
      {'name': 'Caffè Crema', 'desc': 'Creamy espresso', 'price': 4.1},
      {'name': 'Espresso Doppio', 'desc': 'Double strength', 'price': 4.2},
      {'name': 'Caffè Lungo', 'desc': 'Extended pull', 'price': 3.7},
      {'name': 'Espresso Con Miel', 'desc': 'With honey', 'price': 4.3},
      {'name': 'Caffè Ristretto', 'desc': 'Restricted pull', 'price': 3.6},
      {'name': 'Espresso Con Panna', 'desc': 'Whipped cream', 'price': 4.2},
      {'name': 'Caffè Doppio', 'desc': 'Double espresso shot', 'price': 4.4},
      {'name': 'Espresso Macchiato', 'desc': 'Stained espresso', 'price': 3.9},
      {'name': 'Caffè Corretto', 'desc': 'Corrected coffee', 'price': 5.1},
      {'name': 'Espresso Shakerato', 'desc': 'Shaken iced', 'price': 4.6},
      {'name': 'Caffè Cubano', 'desc': 'Cuban style', 'price': 4.1},
    ];

    return espressoData.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;
      return CoffeeProduct(
        id: 'espresso_$index',
        name: data['name'],
        description: data['desc'],
        price: data['price'],
        imageUrl: _getImage(index),
        coffeeType: 'Espresso',
        milkType: null,
        rating: 4.0 + (index % 5) * 0.1,
        isTrending: index < 6, // More trending items
        isPopular: index >= 6 && index < 12,
      );
    }).toList();
  }

  // Latte Category - 30+ items
  static List<CoffeeProduct> getLatteCoffees() {
    final List<Map<String, dynamic>> latteData = [
      {'name': 'Classic Latte', 'desc': 'Smooth and creamy', 'price': 4.5},
      {'name': 'Vanilla Latte', 'desc': 'With vanilla syrup', 'price': 5.0},
      {'name': 'Caramel Latte', 'desc': 'Sweet caramel', 'price': 5.2},
      {'name': 'Hazelnut Latte', 'desc': 'Nutty flavor', 'price': 5.1},
      {'name': 'Cinnamon Latte', 'desc': 'Spiced warmth', 'price': 4.9},
      {'name': 'Pumpkin Spice Latte', 'desc': 'Seasonal favorite', 'price': 5.5},
      {'name': 'Mocha Latte', 'desc': 'Chocolate coffee', 'price': 5.3},
      {'name': 'Coconut Latte', 'desc': 'Tropical twist', 'price': 5.2},
      {'name': 'Almond Latte', 'desc': 'With almond milk', 'price': 5.0},
      {'name': 'Oat Milk Latte', 'desc': 'Creamy oat milk', 'price': 5.1},
      {'name': 'Soy Latte', 'desc': 'Plant-based', 'price': 4.8},
      {'name': 'Matcha Latte', 'desc': 'Green tea latte', 'price': 5.4},
      {'name': 'Turmeric Latte', 'desc': 'Golden milk', 'price': 5.3},
      {'name': 'Lavender Latte', 'desc': 'Floral notes', 'price': 5.2},
      {'name': 'Rose Latte', 'desc': 'Elegant floral', 'price': 5.4},
      {'name': 'Honey Latte', 'desc': 'Natural sweetness', 'price': 5.0},
      {'name': 'Maple Latte', 'desc': 'Maple syrup', 'price': 5.1},
      {'name': 'Irish Cream Latte', 'desc': 'Creamy Irish', 'price': 5.6},
      {'name': 'Chai Latte', 'desc': 'Spiced tea latte', 'price': 5.2},
      {'name': 'London Fog', 'desc': 'Earl Grey latte', 'price': 5.3},
      {'name': 'Cortado', 'desc': 'Equal parts', 'price': 4.5},
      {'name': 'Flat White', 'desc': 'Microfoam', 'price': 4.8},
      {'name': 'Piccolo Latte', 'desc': 'Small latte', 'price': 4.2},
      {'name': 'Breve Latte', 'desc': 'Half and half', 'price': 5.0},
      {'name': 'Caffè Latte', 'desc': 'Italian classic', 'price': 4.6},
      {'name': 'Latte Macchiato', 'desc': 'Stained milk', 'price': 4.7},
      {'name': 'Iced Latte', 'desc': 'Cold and refreshing', 'price': 4.9},
      {'name': 'Frappé Latte', 'desc': 'Blended iced', 'price': 5.2},
      {'name': 'Affogato Latte', 'desc': 'With gelato', 'price': 5.8},
      {'name': 'Red Velvet Latte', 'desc': 'Velvety smooth', 'price': 5.4},
      {'name': 'Salted Caramel Latte', 'desc': 'Sweet and salty', 'price': 5.3},
      {'name': 'Butterscotch Latte', 'desc': 'Buttery sweet', 'price': 5.2},
      {'name': 'Toffee Latte', 'desc': 'Caramel toffee', 'price': 5.1},
      {'name': 'White Chocolate Latte', 'desc': 'Creamy white', 'price': 5.3},
      {'name': 'Dark Chocolate Latte', 'desc': 'Rich dark', 'price': 5.4},
    ];

    return latteData.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;
      return CoffeeProduct(
        id: 'latte_$index',
        name: data['name'],
        description: data['desc'],
        price: data['price'],
        imageUrl: _getImage(index + 2),
        coffeeType: 'Latte',
        milkType: 'Whole Milk',
        rating: 4.1 + (index % 5) * 0.1,
        isTrending: index < 7, // More trending items
        isPopular: index >= 7 && index < 14,
      );
    }).toList();
  }

  // Cold Coffee Category - 30+ items
  static List<CoffeeProduct> getColdCoffees() {
    final List<Map<String, dynamic>> coldData = [
      {'name': 'Iced Americano', 'desc': 'Cold and bold', 'price': 4.0},
      {'name': 'Iced Latte', 'desc': 'Cold creamy', 'price': 4.8},
      {'name': 'Cold Brew', 'desc': 'Smooth cold', 'price': 4.5},
      {'name': 'Nitro Cold Brew', 'desc': 'Creamy nitro', 'price': 5.0},
      {'name': 'Iced Mocha', 'desc': 'Chocolate cold', 'price': 5.2},
      {'name': 'Frappuccino', 'desc': 'Blended ice', 'price': 5.5},
      {'name': 'Caramel Frappe', 'desc': 'Sweet caramel', 'price': 5.6},
      {'name': 'Mocha Frappe', 'desc': 'Chocolate blend', 'price': 5.5},
      {'name': 'Vanilla Frappe', 'desc': 'Vanilla smooth', 'price': 5.4},
      {'name': 'Coffee Smoothie', 'desc': 'Fruit coffee', 'price': 5.3},
      {'name': 'Iced Cappuccino', 'desc': 'Cold foam', 'price': 4.7},
      {'name': 'Iced Macchiato', 'desc': 'Layered cold', 'price': 4.9},
      {'name': 'Vietnamese Iced Coffee', 'desc': 'Sweet condensed', 'price': 4.8},
      {'name': 'Thai Iced Coffee', 'desc': 'Spiced cold', 'price': 4.9},
      {'name': 'Greek Frappé', 'desc': 'Foamy cold', 'price': 4.6},
      {'name': 'Affogato', 'desc': 'Espresso gelato', 'price': 5.5},
      {'name': 'Coffee Slush', 'desc': 'Frozen coffee', 'price': 5.2},
      {'name': 'Iced Cortado', 'desc': 'Cold equal parts', 'price': 4.5},
      {'name': 'Cold Brew Float', 'desc': 'With ice cream', 'price': 5.3},
      {'name': 'Iced Flat White', 'desc': 'Cold microfoam', 'price': 4.8},
      {'name': 'Coffee Milkshake', 'desc': 'Creamy shake', 'price': 5.4},
      {'name': 'Iced Espresso', 'desc': 'Chilled shot', 'price': 3.9},
      {'name': 'Coffee Soda', 'desc': 'Sparkling coffee', 'price': 4.7},
      {'name': 'Iced Red Eye', 'desc': 'Cold strong', 'price': 4.3},
      {'name': 'Frozen Coffee', 'desc': 'Blended frozen', 'price': 5.1},
      {'name': 'Iced Latte Macchiato', 'desc': 'Layered iced', 'price': 4.9},
      {'name': 'Coffee Lemonade', 'desc': 'Citrus coffee', 'price': 4.6},
      {'name': 'Iced Coffee Tonic', 'desc': 'Tonic espresso', 'price': 4.8},
      {'name': 'Cold Brew Latte', 'desc': 'Smooth cold', 'price': 4.7},
      {'name': 'Iced Caramel Macchiato', 'desc': 'Sweet layered', 'price': 5.1},
      {'name': 'Coffee Slushie', 'desc': 'Frozen slush', 'price': 5.0},
      {'name': 'Iced Mocha Latte', 'desc': 'Chocolate cold', 'price': 5.2},
      {'name': 'Cold Brew Float', 'desc': 'Ice cream float', 'price': 5.4},
      {'name': 'Iced Vanilla Latte', 'desc': 'Vanilla cold', 'price': 5.0},
      {'name': 'Coffee Granita', 'desc': 'Italian frozen', 'price': 4.9},
    ];

    return coldData.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;
      return CoffeeProduct(
        id: 'cold_$index',
        name: data['name'],
        description: data['desc'],
        price: data['price'],
        imageUrl: _getImage(index + 4),
        coffeeType: 'Cold Coffee',
        milkType: 'Oat Milk',
        rating: 4.2 + (index % 5) * 0.1,
        isTrending: index < 8, // More trending items
        isPopular: index >= 8 && index < 16,
      );
    }).toList();
  }

  // Special Blends Category - 30+ items
  static List<CoffeeProduct> getSpecialBlends() {
    final List<Map<String, dynamic>> specialData = [
      {'name': 'House Blend', 'desc': 'Signature mix', 'price': 4.5},
      {'name': 'Breakfast Blend', 'desc': 'Morning boost', 'price': 4.3},
      {'name': 'Dark Roast', 'desc': 'Bold and rich', 'price': 4.6},
      {'name': 'Medium Roast', 'desc': 'Balanced flavor', 'price': 4.4},
      {'name': 'Light Roast', 'desc': 'Bright and smooth', 'price': 4.2},
      {'name': 'French Roast', 'desc': 'Deep and smoky', 'price': 4.7},
      {'name': 'Italian Roast', 'desc': 'Classic espresso', 'price': 4.6},
      {'name': 'Vienna Roast', 'desc': 'Medium dark', 'price': 4.5},
      {'name': 'Sumatra Blend', 'desc': 'Earthy notes', 'price': 4.8},
      {'name': 'Ethiopian Blend', 'desc': 'Fruity and floral', 'price': 4.9},
      {'name': 'Colombian Blend', 'desc': 'Well balanced', 'price': 4.7},
      {'name': 'Brazilian Blend', 'desc': 'Nutty and sweet', 'price': 4.6},
      {'name': 'Guatemalan Blend', 'desc': 'Chocolate notes', 'price': 4.8},
      {'name': 'Kenyan Blend', 'desc': 'Bright acidity', 'price': 4.9},
      {'name': 'Costa Rican Blend', 'desc': 'Clean and crisp', 'price': 4.7},
      {'name': 'Jamaican Blue Mountain', 'desc': 'Premium blend', 'price': 6.5},
      {'name': 'Kona Blend', 'desc': 'Hawaiian smooth', 'price': 5.8},
      {'name': 'Espresso Blend', 'desc': 'Perfect for espresso', 'price': 4.6},
      {'name': 'Decaf Blend', 'desc': 'Caffeine free', 'price': 4.5},
      {'name': 'Organic Blend', 'desc': 'Certified organic', 'price': 5.0},
      {'name': 'Fair Trade Blend', 'desc': 'Ethically sourced', 'price': 4.9},
      {'name': 'Single Origin', 'desc': 'Pure origin', 'price': 5.2},
      {'name': 'Hazelnut Blend', 'desc': 'Nutty flavor', 'price': 4.8},
      {'name': 'Vanilla Blend', 'desc': 'Vanilla infused', 'price': 4.9},
      {'name': 'Caramel Blend', 'desc': 'Caramel notes', 'price': 5.0},
      {'name': 'Cinnamon Blend', 'desc': 'Spiced warmth', 'price': 4.7},
      {'name': 'Chocolate Blend', 'desc': 'Cocoa notes', 'price': 5.1},
      {'name': 'Holiday Blend', 'desc': 'Seasonal special', 'price': 5.3},
      {'name': 'Autumn Blend', 'desc': 'Fall flavors', 'price': 5.0},
      {'name': 'Winter Blend', 'desc': 'Warming spices', 'price': 5.1},
      {'name': 'Spring Blend', 'desc': 'Fresh and light', 'price': 4.9},
      {'name': 'Summer Blend', 'desc': 'Bright and fruity', 'price': 4.8},
      {'name': 'Barista Blend', 'desc': 'Professional grade', 'price': 5.2},
      {'name': 'Reserve Blend', 'desc': 'Limited edition', 'price': 5.5},
      {'name': 'Master Blend', 'desc': 'Expert crafted', 'price': 5.4},
    ];

    return specialData.asMap().entries.map((entry) {
      final index = entry.key;
      final data = entry.value;
      return CoffeeProduct(
        id: 'special_$index',
        name: data['name'],
        description: data['desc'],
        price: data['price'],
        imageUrl: _getImage(index + 6),
        coffeeType: 'Special Blends',
        milkType: null,
        rating: 4.3 + (index % 5) * 0.1,
        isTrending: index < 9, // More trending items
        isPopular: index >= 9 && index < 18,
      );
    }).toList();
  }

  // Get all coffees by category
  static List<CoffeeProduct> getCoffeesByCategory(String category) {
    switch (category) {
      case 'Espresso':
        return getEspressoCoffees();
      case 'Latte':
        return getLatteCoffees();
      case 'Cold Coffee':
        return getColdCoffees();
      case 'Special Blends':
        return getSpecialBlends();
      default:
        return [];
    }
  }
}

