import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/coffee_card.dart';
import '../models/coffee_product.dart';
import '../services/categories_data_service.dart';
import '../services/supabase_product_service.dart';
import '../providers/favorites_provider.dart';
import '../theme/app_theme.dart';
import 'product_detail_screen.dart';
import '../utils/firebase_helper.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final List<String> _categories = ['Espresso', 'Latte', 'Cold Coffee', 'Special Blends'];

  Future<List<CoffeeProduct>> _getCategoryCoffees(String category) async {
    try {
      // Try Supabase first
      final products = await SupabaseProductService.getProductsByCategory(category);
      if (products.isNotEmpty) {
        return products;
      }
    } catch (e) {
      // Fallback to hardcoded data
    }
    // Fallback to hardcoded data
    return CategoriesDataService.getCoffeesByCategory(category);
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context, listen: true);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (FirebaseHelper.isInitialized) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          title: const Text(
            'Categories',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              fontSize: 24,
            ),
          ),
          elevation: 0,
          backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.darkBrown,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('categories')
              .orderBy('orderIndex', descending: false)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final categories = snapshot.data?.docs ?? [];
            if (categories.isEmpty) {
              return const Center(child: Text('No categories found'));
            }

            return ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 16),
              itemCount: categories.length,
              itemBuilder: (context, categoryIndex) {
                final data = categories[categoryIndex].data() as Map<String, dynamic>;
                final categoryName = data['name'] ?? '';

                return StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('coffees')
                      .snapshots(),
                  builder: (context, coffeeSnapshot) {
                    if (coffeeSnapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final coffees = (coffeeSnapshot.data?.docs ?? [])
                        .map((doc) => CoffeeProduct.fromFirestore(
                              doc.data() as Map<String, dynamic>,
                              doc.id,
                            ))
                        .where((coffee) =>
                            coffee.coffeeType == categoryName ||
                            coffee.coffeeType == categories[categoryIndex].id)
                        .toList();

                    final displayCoffees =
                        coffees.length > 6 ? coffees.take(6).toList() : coffees;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Category Header - Beautiful and Modern
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.orange.shade600,
                                      Colors.amber.shade600,
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.orange.withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  categoryName,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '${displayCoffees.length} items',
                                style: TextStyle(
                                  color: isDark ? Colors.white70 : Colors.grey.shade700,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Coffee Grid - 2 rows x 3 columns (6 items per category)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              childAspectRatio: 0.68,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                            itemCount: displayCoffees.length,
                            itemBuilder: (context, index) {
                              final coffee = displayCoffees[index];
                              final isFavorite = favoritesProvider.isFavorite(coffee.id);

                              return CoffeeCard(
                                coffee: coffee,
                                isFavorite: isFavorite,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    PageRouteBuilder(
                                      pageBuilder: (context, animation, secondaryAnimation) =>
                                          ProductDetailScreen(
                                            coffee: coffee,
                                            isFavorite: isFavorite,
                                            onFavorite: () {
                                              favoritesProvider.toggleFavorite(coffee.id);
                                            },
                                          ),
                                      transitionsBuilder:
                                          (context, animation, secondaryAnimation, child) {
                                        return FadeTransition(
                                          opacity: animation,
                                          child: child,
                                        );
                                      },
                                    ),
                                  );
                                },
                                onAddToCart: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('${coffee.name} added to cart'),
                                      backgroundColor: isDark
                                          ? AppTheme.lightBrown
                                          : AppTheme.primaryBrown,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                },
                                onFavorite: () {
                                  favoritesProvider.toggleFavorite(coffee.id);
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            );
          },
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'Categories',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            fontSize: 24,
          ),
        ),
        elevation: 0,
        backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.darkBrown,
        foregroundColor: Colors.white,
        centerTitle: false,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: _categories.length,
        itemBuilder: (context, categoryIndex) {
          final category = _categories[categoryIndex];
          
          return FutureBuilder<List<CoffeeProduct>>(
            future: _getCategoryCoffees(category),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              
              final coffees = snapshot.data ?? [];
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category Header - Beautiful and Modern
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.orange.shade600,
                                Colors.amber.shade600,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Text(
                            category,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          '${coffees.length} items',
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.grey.shade700,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Coffee Grid - 2 rows x 3 columns (6 items per category)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        childAspectRatio: 0.68,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: coffees.length > 6 ? 6 : coffees.length,
                      itemBuilder: (context, index) {
                        final coffee = coffees[index];
                        final isFavorite = favoritesProvider.isFavorite(coffee.id);
                    
                    return CoffeeCard(
                      coffee: coffee,
                      isFavorite: isFavorite,
                      onTap: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) =>
                                ProductDetailScreen(
                                  coffee: coffee,
                                  isFavorite: isFavorite,
                                  onFavorite: () {
                                    favoritesProvider.toggleFavorite(coffee.id);
                                  },
                                ),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return FadeTransition(
                                opacity: animation,
                                child: child,
                              );
                            },
                          ),
                        );
                      },
                      onBuyNow: () {
                        Navigator.push(
                          context,
                          PageRouteBuilder(
                            pageBuilder: (context, animation, secondaryAnimation) =>
                                ProductDetailScreen(
                                  coffee: coffee,
                                  isFavorite: isFavorite,
                                  onFavorite: () {
                                    favoritesProvider.toggleFavorite(coffee.id);
                                  },
                                ),
                            transitionsBuilder: (context, animation, secondaryAnimation, child) {
                              return FadeTransition(
                                opacity: animation,
                                child: child,
                              );
                            },
                          ),
                        );
                      },
                      onAddToCart: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${coffee.name} added to cart'),
                            backgroundColor: isDark
                                ? AppTheme.lightBrown
                                : AppTheme.primaryBrown,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      },
                      onFavorite: () {
                        favoritesProvider.toggleFavorite(coffee.id);
                      },
                    );
                  },
                ),
              ),
              // View All Button for each category
              if (coffees.length > 6)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Center(
                    child: TextButton(
                      onPressed: () {
                        // Navigate to full category view
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => _CategoryDetailScreen(
                              category: category,
                              coffees: coffees,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        'View All ${coffees.length} Items →',
                        style: TextStyle(
                          color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 24),
            ],
          );
        },
      );
        },
      ),
    );
  }
}

// Full category detail screen
class _CategoryDetailScreen extends StatelessWidget {
  final String category;
  final List<CoffeeProduct> coffees;

  const _CategoryDetailScreen({
    required this.category,
    required this.coffees,
  });

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context, listen: true);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          category,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            fontSize: 22,
          ),
        ),
        elevation: 0,
        backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.darkBrown,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            childAspectRatio: 0.68,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: coffees.length,
          itemBuilder: (context, index) {
            final coffee = coffees[index];
            final isFavorite = favoritesProvider.isFavorite(coffee.id);
            
            return CoffeeCard(
              coffee: coffee,
              isFavorite: isFavorite,
              onTap: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        ProductDetailScreen(
                          coffee: coffee,
                          isFavorite: isFavorite,
                          onFavorite: () {
                            favoritesProvider.toggleFavorite(coffee.id);
                          },
                        ),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                  ),
                );
              },
              onBuyNow: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) =>
                        ProductDetailScreen(
                          coffee: coffee,
                          isFavorite: isFavorite,
                          onFavorite: () {
                            favoritesProvider.toggleFavorite(coffee.id);
                          },
                        ),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeTransition(
                        opacity: animation,
                        child: child,
                      );
                    },
                  ),
                );
              },
              onAddToCart: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${coffee.name} added to cart'),
                    backgroundColor: isDark
                        ? AppTheme.lightBrown
                        : AppTheme.primaryBrown,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
              },
              onFavorite: () {
                favoritesProvider.toggleFavorite(coffee.id);
              },
            );
          },
        ),
      ),
    );
  }
}
