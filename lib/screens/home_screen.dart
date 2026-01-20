import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../widgets/promotional_banner.dart';
import '../widgets/coffee_card.dart';
import '../widgets/user_profile_menu.dart';
import '../models/coffee_product.dart';
import '../services/firestore_service.dart';
import '../utils/firebase_helper.dart';
import '../providers/auth_provider.dart';
import 'categories_screen.dart';
import '../providers/favorites_provider.dart';
import '../providers/cart_provider.dart';
import '../providers/theme_provider.dart';
import 'customization_screen.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';
import 'product_detail_screen.dart';
import '../services/mock_admin_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final TextEditingController _searchController = TextEditingController();
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final RefreshController _refreshController = RefreshController(initialRefresh: false);

  String _searchQuery = '';
  String? _selectedCoffeeType;
  String? _selectedMilkType;
  bool _showTrendingOnly = false;
  double? _maxPrice;

  Stream<List<CoffeeProduct>> _getCoffeeStream() {
    // Use mock data for immediate functionality
    return Stream.value(MockDataService.getProductsAsCoffeeProducts());
  }

  List<CoffeeProduct> _searchAllCoffees(String query) {
    // Use mock data
    final allCoffees = MockDataService.getProductsAsCoffeeProducts();
    
    if (query.isEmpty) return allCoffees;
    
    final lowerQuery = query.toLowerCase().trim();
    final queryWords = lowerQuery.split(' ').where((w) => w.isNotEmpty).toList();
    
    return allCoffees.where((coffee) {
      final name = coffee.name.toLowerCase();
      final description = coffee.description.toLowerCase();
      final coffeeType = coffee.coffeeType.toLowerCase();
      
      // Direct contains match
      if (name.contains(lowerQuery) || 
          description.contains(lowerQuery) || 
          coffeeType.contains(lowerQuery)) {
        return true;
      }
      
      // Multi-word search
      if (queryWords.length > 1) {
        return queryWords.every((word) {
          return name.contains(word) ||
                 description.contains(word) ||
                 coffeeType.contains(word);
        });
      }
      
      return false;
    }).toList();
  }

  List<CoffeeProduct> _getFilteredCoffees(bool showTrending) {
    // Use mock data
    var filtered = MockDataService.getProductsAsCoffeeProducts();
    
    if (showTrending) {
      filtered = filtered.where((c) => c.isTrending).toList();
    }
    
    if (_selectedCoffeeType != null) {
      filtered = filtered.where((c) => c.coffeeType == _selectedCoffeeType).toList();
    }
    
    if (_selectedMilkType != null) {
      filtered = filtered.where((c) => c.milkType == _selectedMilkType).toList();
    }
    
    if (_maxPrice != null) {
      filtered = filtered.where((c) => c.price <= _maxPrice!).toList();
    }
    
    return filtered;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  void _onRefresh() async {
    // Refresh data
    setState(() {});
    await Future.delayed(const Duration(milliseconds: 1000));
    _refreshController.refreshCompleted();
  }

  void _showFilterDialog() {
    // Local state for filter dialog
    String? tempCoffeeType = _selectedCoffeeType;
    String? tempMilkType = _selectedMilkType;
    bool tempShowTrending = _showTrendingOnly;
    double? tempMaxPrice = _maxPrice;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          builder: (context, scrollController) => Container(
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Theme.of(context).colorScheme.surface
                  : AppTheme.cream,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header - fixed at top
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Filter Options',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : AppTheme.darkBrown,
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        color: Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : AppTheme.darkBrown,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
            // Coffee Type Filter
            Text(
              'Coffee Type',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : AppTheme.darkBrown,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                'Espresso',
                'Americano',
                'Cappuccino',
                'Latte',
                'Mocha',
                'All'
              ].map((type) {
                final isSelected = tempCoffeeType == type ||
                    (type == 'All' && tempCoffeeType == null);
                return FilterChip(
                  label: Text(type),
                  selected: isSelected,
                  selectedColor: Theme.of(context).brightness == Brightness.dark
                      ? AppTheme.lightBrown.withOpacity(0.3)
                      : AppTheme.primaryBrown.withOpacity(0.3),
                  checkmarkColor: Theme.of(context).brightness == Brightness.dark
                      ? AppTheme.lightBrown
                      : AppTheme.primaryBrown,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? (Theme.of(context).brightness == Brightness.dark
                            ? AppTheme.lightBrown
                            : AppTheme.primaryBrown)
                        : (Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : AppTheme.darkBrown),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  backgroundColor: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey.shade800
                      : Colors.white,
                  onSelected: (selected) {
                    setDialogState(() {
                      tempCoffeeType = selected && type != 'All' ? type : null;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            // Milk Type Filter
            Text(
              'Milk Type',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : AppTheme.darkBrown,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                'Oat Milk',
                'Almond Milk',
                'Soy Milk',
                'Whole Milk',
                'None',
                'All'
              ].map((type) {
                final isSelected = tempMilkType == type ||
                    (type == 'All' && tempMilkType == null);
                return FilterChip(
                  label: Text(type),
                  selected: isSelected,
                  selectedColor: Theme.of(context).brightness == Brightness.dark
                      ? AppTheme.lightBrown.withOpacity(0.3)
                      : AppTheme.primaryBrown.withOpacity(0.3),
                  checkmarkColor: Theme.of(context).brightness == Brightness.dark
                      ? AppTheme.lightBrown
                      : AppTheme.primaryBrown,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? (Theme.of(context).brightness == Brightness.dark
                            ? AppTheme.lightBrown
                            : AppTheme.primaryBrown)
                        : (Theme.of(context).brightness == Brightness.dark
                            ? Colors.white
                            : AppTheme.darkBrown),
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  backgroundColor: Theme.of(context).brightness == Brightness.dark
                      ? Colors.grey.shade800
                      : Colors.white,
                  onSelected: (selected) {
                    setDialogState(() {
                      tempMilkType = selected && type != 'All' ? type : null;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            // Trending/Popular Filter
            Row(
              children: [
                Checkbox(
                  value: tempShowTrending,
                  activeColor: Theme.of(context).brightness == Brightness.dark
                      ? AppTheme.lightBrown
                      : AppTheme.primaryBrown,
                  onChanged: (value) {
                    setDialogState(() {
                      tempShowTrending = value ?? false;
                    });
                  },
                ),
                Text(
                  'Show Trending Only',
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white
                        : AppTheme.darkBrown,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Price Range
            Text(
              'Max Price: \$${(tempMaxPrice ?? 10.0).toStringAsFixed(1)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : AppTheme.darkBrown,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: tempMaxPrice ?? 10.0,
                    min: 0,
                    max: 20,
                    divisions: 20,
                    activeColor: Theme.of(context).brightness == Brightness.dark
                        ? AppTheme.lightBrown
                        : AppTheme.primaryBrown,
                    inactiveColor: Theme.of(context).brightness == Brightness.dark
                        ? Colors.grey.shade700
                        : Colors.grey.shade300,
                    label: '\$${(tempMaxPrice ?? 10.0).toStringAsFixed(1)}',
                    onChanged: (value) {
                      setDialogState(() {
                        tempMaxPrice = value;
                      });
                    },
                  ),
                ),
                TextButton(
                  onPressed: () {
                    setDialogState(() {
                      tempMaxPrice = null;
                    });
                  },
                  child: Text(
                    'Clear',
                    style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? AppTheme.lightBrown
                          : AppTheme.primaryBrown,
                    ),
                  ),
                ),
              ],
            ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
              // Apply Button - fixed at bottom
              Padding(
                padding: const EdgeInsets.all(24),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _selectedCoffeeType = tempCoffeeType;
                        _selectedMilkType = tempMilkType;
                        _showTrendingOnly = tempShowTrending;
                        _maxPrice = tempMaxPrice;
                      });
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).brightness == Brightness.dark
                          ? AppTheme.lightBrown
                          : AppTheme.primaryBrown,
                      foregroundColor: Theme.of(context).brightness == Brightness.dark
                          ? AppTheme.darkBrown
                          : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Apply Filters',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        ),
      ),
    );
  }


  Widget _buildHeaderIconButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback onTap,
    String? tooltip,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Tooltip(
      message: tooltip ?? '',
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: Colors.white.withOpacity(0.25),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: onTap,
            child: Icon(
              icon,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrendingSection(
    BuildContext context,
    FavoritesProvider favoritesProvider,
    CartProvider cartProvider,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (!FirebaseHelper.isInitialized) {
      return FutureBuilder<List<CoffeeProduct>>(
        future: _getTrendingCoffees(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox.shrink();
          }

          final trendingCoffees = snapshot.data ?? [];

          if (trendingCoffees.isEmpty) {
            return const SizedBox.shrink();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Simple Trending Header (removed top banner)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'Trending Coffees',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppTheme.darkBrown,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Trending Grid - 2 rows x 3 columns
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 0.70,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: trendingCoffees.length,
                  itemBuilder: (context, index) {
                    final coffee = trendingCoffees[index];
                    final isFavorite = favoritesProvider.isFavorite(coffee.id);
                    return TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: Duration(milliseconds: 300 + (index * 100)),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: 0.8 + (0.2 * value),
                          child: Opacity(
                            opacity: value,
                            child: CoffeeCard(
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
                                final authProvider = Provider.of<AuthProvider>(context, listen: false);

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
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      );
    }

    return StreamBuilder<List<CoffeeProduct>>(
      stream: _firestoreService.getTrendingCoffees(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }

        final trendingCoffees = snapshot.data ?? [];

        if (trendingCoffees.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Simple Trending Header (removed top banner)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Trending Coffees',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : AppTheme.darkBrown,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Trending Grid - 2 rows x 3 columns
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  childAspectRatio: 0.70,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: trendingCoffees.length,
                itemBuilder: (context, index) {
                  final coffee = trendingCoffees[index];
                  final isFavorite = favoritesProvider.isFavorite(coffee.id);

                  return TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.0, end: 1.0),
                    duration: Duration(milliseconds: 300 + (index * 100)),
                    curve: Curves.easeOut,
                    builder: (context, value, child) {
                      return Transform.scale(
                        scale: 0.8 + (0.2 * value),
                        child: Opacity(
                          opacity: value,
                          child: CoffeeCard(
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
                              final authProvider = Provider.of<AuthProvider>(context, listen: false);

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
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildCategoriesSection(BuildContext context, FavoritesProvider favoritesProvider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!FirebaseHelper.isInitialized) {
      final categories = ['Espresso', 'Latte', 'Cold Coffee', 'Cappuccino'];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Categories Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Categories',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : AppTheme.darkBrown,
                    letterSpacing: 0.5,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Navigate to categories screen
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CategoriesScreen()),
                    );
                  },
                  child: Text(
                    'View All →',
                    style: TextStyle(
                      color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Categories List - Show first 2 categories with 2 rows x 3 columns each
          ...categories.take(2).map((category) {
            final coffees = MockDataService.getProductsByCategoryAsCoffeeProducts(category);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.orange.shade600,
                              Colors.amber.shade600,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          category,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Coffee Grid - 2 rows x 3 columns (6 items)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      childAspectRatio: 0.70, // Adjusted to prevent overflow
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
                        showTrendingBadge: true,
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
                          final authProvider = Provider.of<AuthProvider>(context, listen: false);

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
                  ),
                ),
                const SizedBox(height: 16),
              ],
            );
          }),
        ],
      );
    }

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('categories')
          .orderBy('orderIndex', descending: false)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox.shrink();
        }

        final categories = snapshot.data?.docs ?? [];
        if (categories.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Categories Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppTheme.darkBrown,
                      letterSpacing: 0.5,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CategoriesScreen()),
                      );
                    },
                    child: Text(
                      'View All →',
                      style: TextStyle(
                        color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ...categories.take(2).map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final categoryName = data['name'] ?? '';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.orange.shade600,
                                Colors.amber.shade600,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            categoryName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('coffees')
                          .snapshots(),
                      builder: (context, coffeeSnapshot) {
                        if (!coffeeSnapshot.hasData ||
                            coffeeSnapshot.data!.docs.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        final coffees = coffeeSnapshot.data!.docs
                            .map((doc) => CoffeeProduct.fromFirestore(
                                  doc.data() as Map<String, dynamic>,
                                  doc.id,
                                ))
                            .where((coffee) =>
                                coffee.coffeeType == categoryName ||
                                coffee.coffeeType == doc.id)
                            .toList();

                        if (coffees.isEmpty) {
                          return const SizedBox.shrink();
                        }

                        final displayCoffees =
                            coffees.length > 6 ? coffees.take(6).toList() : coffees;
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 0.70,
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
                              showTrendingBadge: true,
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
                                final authProvider = Provider.of<AuthProvider>(context, listen: false);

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
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              );
            }),
          ],
        );
      },
    );
  }

  Widget _buildCoffeeGrid(List<CoffeeProduct> coffees) {
    if (coffees.isEmpty) {
      return const SizedBox.shrink();
    }

    // 4 items per row grid layout - perfect spacing and sizing
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4,
          childAspectRatio: 0.58, // Adjusted to prevent overflow
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: coffees.length,
                    itemBuilder: (context, index) {
                      final coffee = coffees[index];
                      final favoritesProvider = Provider.of<FavoritesProvider>(context, listen: false);
                      final isFavorite = favoritesProvider.isFavorite(coffee.id);
                      
                      return CoffeeCard(
                        coffee: coffee,
                        isFavorite: isFavorite,
                        showTrendingBadge: false, // Don't show in regular grid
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
                          // Handle add to cart
                          final isDark = Theme.of(context).brightness == Brightness.dark;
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
    );
  }

  Future<List<CoffeeProduct>> _getTrendingCoffees() async {
    // Use mock data
    final allProducts = MockDataService.getProductsAsCoffeeProducts();
    return allProducts.where((p) => p.isTrending).toList();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final cartProvider = Provider.of<CartProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    
    // Update providers when user changes
    if (authProvider.user?.uid != null) {
      favoritesProvider.setUserId(authProvider.user!.uid);
      cartProvider.setUserId(authProvider.user!.uid);
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      drawerEnableOpenDragGesture: false,
      endDrawerEnableOpenDragGesture: false,
      body: SmartRefresher(
        controller: _refreshController,
        onRefresh: _onRefresh,
        enablePullDown: true,
        header: WaterDropMaterialHeader(
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
        child: CustomScrollView(
        slivers: [
          // Redesigned Header
          SliverAppBar(
            pinned: true,
            floating: false,
            expandedHeight: 70,
            collapsedHeight: 70,
            automaticallyImplyLeading: false,
            leadingWidth: 0,
            leading: const SizedBox.shrink(),
            actions: const [],
            backgroundColor: Colors.transparent,
            elevation: 0,
            flexibleSpace: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.darkBrown,
                    const Color(0xFF4A3B32),
                  ],
                ),
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Left Side: Logo + Brand Name
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Logo
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/logo.png',
                                fit: BoxFit.contain,
                                errorBuilder: (context, _, __) => const Icon(
                                  Icons.coffee,
                                  color: Colors.white,
                                  size: 26,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Brand Name - Moved to Left
                          Transform.translate(
                            offset: const Offset(0, -2), 
                            child: Text(
                              'WawBeans',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.2,
                                height: 1.0,
                                shadows: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.3),
                                    offset: const Offset(1, 2),
                                    blurRadius: 3,
                                  ),
                                  BoxShadow(
                                    color: AppTheme.orangeAccent.withOpacity(0.5),
                                    offset: const Offset(0, 0),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      
                      // Controls - Shifted left (14px + 3px = 17px padding)
                      Padding(
                        padding: const EdgeInsets.only(right: 17), 
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Theme Toggle - Reduced size (38px)
                            Transform.translate(
                              offset: const Offset(0, -4),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.12),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: Icon(
                                    themeProvider.themeMode == ThemeMode.dark
                                        ? Icons.light_mode_rounded
                                        : Icons.dark_mode_rounded,
                                    color: Colors.white,
                                    size: 19,
                                  ),
                                  onPressed: () => themeProvider.toggleTheme(),
                                  tooltip: 'Toggle Theme',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Avatar - Reduced size (38px)
                            Transform.translate(
                              offset: const Offset(0, -4),
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.3),
                                    width: 2,
                                  ),
                                ),
                                child: InkWell(
                                  onTap: () => _scaffoldKey.currentState?.openEndDrawer(),
                                  borderRadius: BorderRadius.circular(19),
                                  child: Center(
                                    child: Text(
                                      authProvider.user?.displayName?.isNotEmpty == true
                                          ? authProvider.user!.displayName!
                                              .trim()
                                              .substring(0, 1)
                                              .toUpperCase()
                                          : 'G',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Content
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            const SizedBox(height: 12),
                // Search and Filter Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: Theme.of(context).brightness == Brightness.dark
                                ? Theme.of(context).colorScheme.surface
                                : Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            style: TextStyle(
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Search coffees...',
                              hintStyle: TextStyle(
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? Colors.grey.shade400
                                    : Colors.grey.shade600,
                              ),
                              prefixIcon: Icon(
                                Icons.search,
                                color: Theme.of(context).brightness == Brightness.dark
                                    ? AppTheme.lightBrown
                                    : AppTheme.primaryBrown,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                // Promotional Banner (Bottom Banner - Always Visible)
                const PromotionalBanner(),
                const SizedBox(height: 24),
                // Trending Coffees Grid - Special Display (without top banner header)
                _buildTrendingSection(context, favoritesProvider, cartProvider),
                const SizedBox(height: 32),
                // Categories Section
                _buildCategoriesSection(context, favoritesProvider),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
        ),
      ),
      endDrawer: UserProfileMenu(
        userName: authProvider.user?.displayName ?? 'Guest',
        userEmail: authProvider.user?.email,
        favoriteItems: favoritesProvider.favoriteIds,
        onLogout: () async {
          await authProvider.signOut();
          if (mounted) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          }
        },
      ),
    );
  }
}

