import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import '../models/coffee_product.dart';
import '../services/categories_data_service.dart';
import '../widgets/coffee_card.dart';
import '../providers/favorites_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/cart_provider.dart';
import 'product_detail_screen.dart';
import 'customization_screen.dart';
import '../theme/app_theme.dart';
import '../utils/firebase_helper.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  List<CoffeeProduct> _getAllCoffees() {
    final allCoffees = <CoffeeProduct>[];
    allCoffees.addAll(CategoriesDataService.getEspressoCoffees());
    allCoffees.addAll(CategoriesDataService.getLatteCoffees());
    allCoffees.addAll(CategoriesDataService.getColdCoffees());
    allCoffees.addAll(CategoriesDataService.getSpecialBlends());
    return allCoffees;
  }

  List<CoffeeProduct> _getFavoriteCoffees(FavoritesProvider favoritesProvider) {
    final favoriteIds = favoritesProvider.favoriteIds;
    if (favoriteIds.isEmpty) return [];
    
    final allCoffees = _getAllCoffees();
    return allCoffees.where((c) => favoriteIds.contains(c.id)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Update providers when user changes
    if (authProvider.user?.uid != null) {
      favoritesProvider.setUserId(authProvider.user!.uid);
      cartProvider.setUserId(authProvider.user!.uid);
    }
    
    final favoriteIds = favoritesProvider.favoriteIds;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'My Favorites',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        elevation: 0,
        backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.darkBrown,
        foregroundColor: Colors.white,
      ),
      body: favoriteIds.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 100,
                    color: isDark ? AppTheme.lightBrown.withOpacity(0.5) : Colors.brown.shade300,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No Favorites Yet',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppTheme.darkBrown,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Start adding coffees to your favorites',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            )
          : FirebaseHelper.isInitialized
              ? StreamBuilder<firestore.QuerySnapshot>(
                  stream: firestore.FirebaseFirestore.instance
                      .collection('coffees')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    final allCoffees = snapshot.data!.docs
                        .map((doc) => CoffeeProduct.fromFirestore(
                              doc.data() as Map<String, dynamic>,
                              doc.id,
                            ))
                        .toList();
                    final favoriteCoffees = allCoffees
                        .where((c) => favoriteIds.contains(c.id))
                        .toList();

                    if (favoriteCoffees.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.favorite_border,
                              size: 100,
                              color: isDark
                                  ? AppTheme.lightBrown.withOpacity(0.5)
                                  : Colors.brown.shade300,
                            ),
                            const SizedBox(height: 24),
                            Text(
                              'No Favorites Yet',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : AppTheme.darkBrown,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Start adding coffees to your favorites',
                              style: TextStyle(
                                fontSize: 16,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    return _buildFavoriteGrid(
                      context,
                      favoriteCoffees,
                      favoritesProvider,
                      authProvider,
                      isDark,
                    );
                  },
                )
              : _buildFavoriteGrid(
                  context,
                  _getFavoriteCoffees(favoritesProvider),
                  favoritesProvider,
                  authProvider,
                  isDark,
                ),
    );
  }

  Widget _buildFavoriteGrid(
    BuildContext context,
    List<CoffeeProduct> favoriteCoffees,
    FavoritesProvider favoritesProvider,
    AuthProvider authProvider,
    bool isDark,
  ) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.70,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: favoriteCoffees.length,
      itemBuilder: (context, index) {
        final coffee = favoriteCoffees[index];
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
          onAddToCart: () async {
            if (authProvider.user?.uid == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Please login to add items to cart'),
                  backgroundColor: Colors.red,
                ),
              );
              return;
            }

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CustomizationScreen(
                  coffee: coffee,
                  quantity: 1,
                  isBuyNow: false,
                ),
              ),
            );
          },
          onFavorite: () {
            favoritesProvider.toggleFavorite(coffee.id);
          },
        );
      },
    );
  }
}

