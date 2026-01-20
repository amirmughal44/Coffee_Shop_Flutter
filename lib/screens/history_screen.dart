import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart' as firestore;
import '../models/order.dart';
import '../models/cart_item.dart';
import '../services/order_service.dart';
import '../services/user_data_service.dart';
import '../providers/auth_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/cart_provider.dart';
import '../theme/app_theme.dart';
import '../models/coffee_product.dart';
import '../services/categories_data_service.dart';
import '../utils/firebase_helper.dart';
import 'order_confirmation_screen.dart';
import 'product_detail_screen.dart';
import 'pending_order_detail_screen.dart';
import 'dart:async';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> with SingleTickerProviderStateMixin {
  final _orderService = OrderService();
  final _userDataService = UserDataService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final userId = authProvider.user?.uid;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    if (userId == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text(
            'History',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          elevation: 0,
          backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.darkBrown,
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.lock_outline,
                size: 64,
                color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
              ),
              const SizedBox(height: 16),
              Text(
                'Please login to view history',
                style: TextStyle(
                  fontSize: 18,
                  color: isDark ? Colors.white70 : Colors.grey.shade700,
                ),
              ),
            ],
          ),
        ),
      );
    }
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text(
          'History',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
            fontSize: 24,
          ),
        ),
        elevation: 0,
        backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.darkBrown,
        foregroundColor: Colors.white,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: isDark ? AppTheme.lightBrown : Colors.white,
          labelColor: isDark ? AppTheme.lightBrown : Colors.white,
          unselectedLabelColor: Colors.white70,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
          tabs: const [
            Tab(text: 'Pending'),
            Tab(text: 'Completed'),
            Tab(text: 'Cancelled'),
            Tab(text: 'Favorites'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPendingTab(userId, isDark),
          _buildCompletedTab(userId, isDark),
          _buildCancelledTab(userId, isDark),
          _buildFavoritesTab(userId, isDark),
        ],
      ),
    );
  }

  Widget _buildCompletedTab(String userId, bool isDark) {
    return StreamBuilder<List<Order>>(
      stream: _orderService.getUserOrders(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allOrders = snapshot.data ?? [];
        final completedOrders = allOrders.where((order) => order.status == OrderStatus.completed).toList();

        if (completedOrders.isEmpty) {
          return _buildEmptyState(
            icon: Icons.check_circle_outline,
            title: 'No Completed Orders',
            subtitle: 'Your completed orders will appear here',
            isDark: isDark,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: completedOrders.length,
          itemBuilder: (context, index) {
            final order = completedOrders[index];
            return _buildOrderCard(order, isDark);
          },
        );
      },
    );
  }

  Widget _buildCancelledTab(String userId, bool isDark) {
    return StreamBuilder<List<Order>>(
      stream: _orderService.getUserOrders(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allOrders = snapshot.data ?? [];
        final cancelledOrders = allOrders.where((order) => order.status == OrderStatus.cancelled).toList();

        if (cancelledOrders.isEmpty) {
          return _buildEmptyState(
            icon: Icons.cancel_outlined,
            title: 'No Cancelled Orders',
            subtitle: 'Cancelled orders will appear here',
            isDark: isDark,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: cancelledOrders.length,
          itemBuilder: (context, index) {
            final order = cancelledOrders[index];
            return _buildOrderCard(order, isDark);
          },
        );
      },
    );
  }

  Widget _buildPendingTab(String userId, bool isDark) {
    return StreamBuilder<List<Order>>(
      stream: _orderService.getUserOrders(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final allOrders = snapshot.data ?? [];
        final pendingOrders = allOrders.where((order) => order.status == OrderStatus.pending).toList();

        if (pendingOrders.isEmpty) {
          return _buildEmptyState(
            icon: Icons.pending_outlined,
            title: 'No Pending Orders',
            subtitle: 'Your pending orders will appear here',
            isDark: isDark,
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: pendingOrders.length,
          itemBuilder: (context, index) {
            final order = pendingOrders[index];
            return _buildPendingOrderCard(order, isDark);
          },
        );
      },
    );
  }

  Widget _buildFavoritesTab(String userId, bool isDark) {
    final favoritesProvider = Provider.of<FavoritesProvider>(context);
    final favoriteIds = favoritesProvider.favoriteIds;

    if (favoriteIds.isEmpty) {
      return _buildEmptyState(
        icon: Icons.favorite_border,
        title: 'No Favorites',
        subtitle: 'Items you favorite will appear here',
        isDark: isDark,
      );
    }

    if (FirebaseHelper.isInitialized) {
      return StreamBuilder<firestore.QuerySnapshot>(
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

          final favoriteCoffees =
              allCoffees.where((c) => favoriteIds.contains(c.id)).toList();

          if (favoriteCoffees.isEmpty) {
            return _buildEmptyState(
              icon: Icons.favorite_border,
              title: 'No Favorites',
              subtitle: 'Items you favorite will appear here',
              isDark: isDark,
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.75,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: favoriteCoffees.length,
            itemBuilder: (context, index) {
              final coffee = favoriteCoffees[index];
              return _buildFavoriteCard(coffee, favoritesProvider, isDark);
            },
          );
        },
      );
    }

    // Fallback to local mock data
    final allCoffees = <CoffeeProduct>[];
    allCoffees.addAll(CategoriesDataService.getEspressoCoffees());
    allCoffees.addAll(CategoriesDataService.getLatteCoffees());
    allCoffees.addAll(CategoriesDataService.getColdCoffees());
    allCoffees.addAll(CategoriesDataService.getSpecialBlends());

    final favoriteCoffees = allCoffees.where((c) => favoriteIds.contains(c.id)).toList();

    if (favoriteCoffees.isEmpty) {
      return _buildEmptyState(
        icon: Icons.favorite_border,
        title: 'No Favorites',
        subtitle: 'Items you favorite will appear here',
        isDark: isDark,
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.75,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: favoriteCoffees.length,
      itemBuilder: (context, index) {
        final coffee = favoriteCoffees[index];
        return _buildFavoriteCard(coffee, favoritesProvider, isDark);
      },
    );
  }

  Widget _buildPendingOrderCard(Order order, bool isDark) {
    return _PendingOrderCardWidget(
      order: order,
      isDark: isDark,
      onTap: () {
        final minutes = order.deliveryType == DeliveryType.homeDelivery ? 30 : 5;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PendingOrderDetailScreen(
              order: order,
              orderId: order.id,
              minutes: minutes,
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrderCard(Order order, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
            spreadRadius: 2,
          ),
        ],
        border: Border.all(
          color: _getStatusColor(order.status).withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: () {
          // Calculate minutes based on delivery type
          final minutes = order.deliveryType == DeliveryType.homeDelivery ? 30 : 5;
          
          // Navigate to pending order detail for pending orders, otherwise order confirmation
          if (order.status == OrderStatus.pending) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PendingOrderDetailScreen(
                  order: order,
                  orderId: order.id,
                  minutes: minutes,
                ),
              ),
            );
          } else {
            final deliveryType = order.deliveryType == DeliveryType.homeDelivery 
                ? 'Home Delivery' 
                : 'Takeaway';
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => OrderConfirmationScreen(
                  orderId: order.id,
                  order: order,
                  deliveryType: deliveryType,
                  minutes: minutes,
                ),
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      Text(
                        'Order #${order.id.substring(0, 8)}',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppTheme.darkBrown,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${order.orderDate.day}/${order.orderDate.month}/${order.orderDate.year} ${order.orderDate.hour}:${order.orderDate.minute.toString().padLeft(2, '0')}',
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.grey.shade600,
                          fontSize: 14,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(25),
                      border: Border.all(
                        color: _getStatusColor(order.status),
                        width: 2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _getStatusColor(order.status).withOpacity(0.2),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _getStatusIcon(order.status),
                          color: _getStatusColor(order.status),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          order.statusText,
                          style: TextStyle(
                            color: _getStatusColor(order.status),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...order.items.take(3).map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            '${item.quantity}x ${item.product.name}',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : AppTheme.darkBrown,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        Text(
                          '\$ ${item.totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )),
              if (order.items.length > 3)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '+ ${order.items.length - 3} more items',
                    style: TextStyle(
                      color: isDark ? Colors.white60 : Colors.grey.shade500,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.deliveryTypeText,
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        order.paymentMethod,
                        style: TextStyle(
                          color: isDark ? Colors.white70 : Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    '\$ ${order.totalAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPendingItemCard(CartItem item, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Container(
                width: 100,
                height: 100,
                color: Colors.brown.shade200,
                child: item.product.imageUrl.isNotEmpty
                    ? _buildProductImage(item.product.imageUrl, isDark)
                    : _buildPlaceholderImage(isDark),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.product.name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : AppTheme.darkBrown,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Quantity: ${item.quantity}',
                    style: TextStyle(
                      color: isDark ? Colors.white70 : Colors.grey.shade600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '\$ ${item.totalPrice.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.15),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.orange,
                  width: 1.5,
                ),
              ),
              child: const Text(
                'Pending',
                style: TextStyle(
                  color: Colors.orange,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoriteCard(
    CoffeeProduct coffee,
    FavoritesProvider favoritesProvider,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProductDetailScreen(
                    coffee: coffee,
                    isFavorite: true,
                  ),
                ),
              );
            },
            borderRadius: BorderRadius.circular(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    child: Container(
                      width: double.infinity,
                      color: Colors.brown.shade200,
                      child: coffee.imageUrl.isNotEmpty
                          ? _buildProductImage(coffee.imageUrl, isDark)
                          : _buildPlaceholderImage(isDark),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coffee.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppTheme.darkBrown,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        coffee.description,
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.grey.shade600,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '\$ ${coffee.price.toStringAsFixed(1)}',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                            ),
                          ),
                          Icon(
                            Icons.favorite,
                            color: Colors.red,
                            size: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Remove from favorites button
          Positioned(
            top: 8,
            right: 8,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Remove from Favorites?'),
                      content: Text('Remove ${coffee.name} from your favorites?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Remove', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                  
                  if (confirmed == true) {
                    await favoritesProvider.toggleFavorite(coffee.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('${coffee.name} removed from favorites'),
                          backgroundColor: Colors.orange,
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  }
                },
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.darkBrown.withOpacity(0.3)
                  : Colors.brown.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 64,
              color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : AppTheme.darkBrown,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 16,
              color: isDark ? Colors.white70 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage(bool isDark) {
    return Container(
      color: isDark
          ? AppTheme.darkBrown.withOpacity(0.3)
          : AppTheme.cream,
      child: Center(
        child: Icon(
          Icons.local_cafe,
          size: 40,
          color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
        ),
      ),
    );
  }

  Widget _buildProductImage(String imageUrl, bool isDark) {
    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(isDark),
      );
    }

    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(isDark),
      );
    }

    final filePath = imageUrl.replaceFirst('file://', '');
    return Image.file(
      File(filePath),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(isDark),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.orange;
      case OrderStatus.completed:
        return Colors.green;
      case OrderStatus.cancelled:
        return Colors.grey;
    }
  }

  IconData _getStatusIcon(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Icons.access_time;
      case OrderStatus.completed:
        return Icons.check_circle;
      case OrderStatus.cancelled:
        return Icons.cancel;
    }
  }
}

// Widget for pending orders with live timer
class _PendingOrderCardWidget extends StatefulWidget {
  final Order order;
  final bool isDark;
  final VoidCallback onTap;

  const _PendingOrderCardWidget({
    required this.order,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_PendingOrderCardWidget> createState() => _PendingOrderCardWidgetState();
}

class _PendingOrderCardWidgetState extends State<_PendingOrderCardWidget> {
  Timer? _timer;
  int _remainingSeconds = 0;

  @override
  void initState() {
    super.initState();
    _calculateRemainingTime();
    _startTimer();
  }

  void _calculateRemainingTime() {
    final totalMinutes = widget.order.estimatedMinutes;
    final orderAge = DateTime.now().difference(widget.order.orderDate).inSeconds;
    final totalSeconds = totalMinutes * 60;
    _remainingSeconds = (totalSeconds - orderAge).clamp(0, totalSeconds);
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          _calculateRemainingTime();
          if (_remainingSeconds <= 0) {
            _timer?.cancel();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: widget.isDark ? Colors.grey.shade900 : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #${widget.order.id.substring(0, 8)}',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: widget.isDark ? Colors.white : AppTheme.darkBrown,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.order.orderDate.day}/${widget.order.orderDate.month}/${widget.order.orderDate.year} ${widget.order.orderDate.hour}:${widget.order.orderDate.minute.toString().padLeft(2, '0')}',
                          style: TextStyle(
                            color: widget.isDark ? Colors.white70 : Colors.grey.shade600,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.orange,
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.access_time, color: Colors.orange, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          'Preparing',
                          style: TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Timer Display
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryBrown.withOpacity(0.1),
                      AppTheme.darkBrown.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.primaryBrown.withOpacity(0.3),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.timer_outlined,
                      color: AppTheme.primaryBrown,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Remaining: ${_formatTime(_remainingSeconds)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryBrown,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Order Items Preview
              ...widget.order.items.take(2).map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: Colors.brown.shade200,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: item.product.imageUrl.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: _buildProductImage(
                                          item.product.imageUrl,
                                          widget.isDark,
                                        ),
                                      )
                                    : Icon(Icons.local_cafe, size: 20, color: AppTheme.primaryBrown),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  '${item.quantity}x ${item.product.name}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: widget.isDark ? Colors.white : AppTheme.darkBrown,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '\$ ${item.totalPrice.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: widget.isDark ? Colors.white70 : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  )),
              if (widget.order.items.length > 2)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    '+ ${widget.order.items.length - 2} more items',
                    style: TextStyle(
                      color: widget.isDark ? Colors.white60 : Colors.grey.shade500,
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: widget.isDark ? Colors.white : AppTheme.darkBrown,
                    ),
                  ),
                  Text(
                    '\$ ${widget.order.totalAmount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: widget.isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage(String imageUrl, bool isDark) {
    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildPlaceholderImage(isDark),
      );
    }

    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _buildPlaceholderImage(isDark),
      );
    }

    final filePath = imageUrl.replaceFirst('file://', '');
    return Image.file(
      File(filePath),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) =>
          _buildPlaceholderImage(isDark),
    );
  }

  Widget _buildPlaceholderImage(bool isDark) {
    return Container(
      color: isDark
          ? AppTheme.darkBrown.withOpacity(0.3)
          : AppTheme.cream,
      child: Center(
        child: Icon(
          Icons.local_cafe,
          size: 20,
          color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
        ),
      ),
    );
  }
}
