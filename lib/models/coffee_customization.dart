class CoffeeCustomization {
  final String? size; // Small, Medium, Large, Extra Large
  final String? coffeeType; // Beans, Powder, Ground, Instant
  final String? milkType; // Whole milk, Oat milk, Almond milk, Soy milk, Coconut milk, None
  final String? sugarLevel; // No sugar, Low, Medium, High, Extra
  final String? iceLevel; // No Ice, Light Ice, Regular Ice, Extra Ice
  final List<String> extras; // Cream, Chocolate, Caramel, Vanilla, Hazelnut, Cinnamon

  CoffeeCustomization({
    this.size,
    this.coffeeType,
    this.milkType,
    this.sugarLevel,
    this.iceLevel,
    this.extras = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'size': size,
      'coffeeType': coffeeType,
      'milkType': milkType,
      'sugarLevel': sugarLevel,
      'iceLevel': iceLevel,
      'extras': extras,
    };
  }

  factory CoffeeCustomization.fromMap(Map<String, dynamic> map) {
    return CoffeeCustomization(
      size: map['size'],
      coffeeType: map['coffeeType'],
      milkType: map['milkType'],
      sugarLevel: map['sugarLevel'],
      iceLevel: map['iceLevel'],
      extras: List<String>.from(map['extras'] ?? []),
    );
  }

  CoffeeCustomization copyWith({
    String? size,
    String? coffeeType,
    String? milkType,
    String? sugarLevel,
    String? iceLevel,
    List<String>? extras,
  }) {
    return CoffeeCustomization(
      size: size ?? this.size,
      coffeeType: coffeeType ?? this.coffeeType,
      milkType: milkType ?? this.milkType,
      sugarLevel: sugarLevel ?? this.sugarLevel,
      iceLevel: iceLevel ?? this.iceLevel,
      extras: extras ?? this.extras,
    );
  }
}

