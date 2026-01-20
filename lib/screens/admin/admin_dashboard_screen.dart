import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../../services/admin_service.dart';
import 'admin_products_screen.dart';
import 'admin_categories_screen.dart';
import 'admin_sales_screen.dart';
import 'admin_users_screen.dart';
import '../../screens/login_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  int _totalSales = 0;
  int _totalOrders = 0;
  double _totalRevenue = 0.0;
  int _totalUsers = 0;
  List<Map<String, dynamic>> _bestSellingProducts = [];
  Map<String, double> _categorySales = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Load orders and calculate metrics
      final ordersSnapshot = await _firestore
          .collection('orders')
          .get();

      _totalOrders = ordersSnapshot.docs.length;
      _totalRevenue = 0.0;
      final productCounts = <String, int>{};
      final categoryRevenue = <String, double>{};

      for (var doc in ordersSnapshot.docs) {
        final data = doc.data();
        final total = (data['total'] ?? 0.0).toDouble();
        _totalRevenue += total;

        // Count products
        final items = data['items'] as List<dynamic>? ?? [];
        for (var item in items) {
          final productId = item['productId'] as String? ?? '';
          final quantity = (item['quantity'] ?? 1) as int;
          productCounts[productId] = (productCounts[productId] ?? 0) + quantity;

          final category = item['category'] as String? ?? 'Unknown';
          categoryRevenue[category] = (categoryRevenue[category] ?? 0.0) + (total / items.length);
        }
      }

      _totalSales = ordersSnapshot.docs
          .where((doc) => doc.data()['status'] == 'completed')
          .length;

      // Get best selling products
      final sortedProducts = productCounts.entries.toList()
        ..sort((a, b) => b.value.compareTo(a.value));
      
      _bestSellingProducts = sortedProducts.take(5).map((entry) {
        return {
          'productId': entry.key,
          'count': entry.value,
        };
      }).toList();

      _categorySales = categoryRevenue;

      // Load total users
      final usersSnapshot = await _firestore
          .collection('users')
          .get();
      _totalUsers = usersSnapshot.docs.length;
    } catch (e) {
      debugPrint('Error loading dashboard data: $e');
    }

    setState(() {
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Admin Dashboard',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.darkBrown,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.signOut();
              if (mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false,
                );
              }
            },
            tooltip: 'Logout',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Stats Grid
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 1.3,
                      children: [
                        _buildStatCard(
                          context,
                          'Total Sales',
                          '$_totalSales',
                          Icons.shopping_cart,
                          Colors.green,
                          isDark,
                        ),
                        _buildStatCard(
                          context,
                          'Total Orders',
                          '$_totalOrders',
                          Icons.receipt_long,
                          Colors.blue,
                          isDark,
                        ),
                        _buildStatCard(
                          context,
                          'Total Revenue',
                          '\$${_totalRevenue.toStringAsFixed(2)}',
                          Icons.attach_money,
                          Colors.orange,
                          isDark,
                        ),
                        _buildStatCard(
                          context,
                          'Total Users',
                          '$_totalUsers',
                          Icons.people,
                          Colors.purple,
                          isDark,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Quick Actions
                    Text(
                      'Quick Actions',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : AppTheme.darkBrown,
                      ),
                    ),
                    const SizedBox(height: 16),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      childAspectRatio: 2.1,
                      children: [
                        _buildActionCard(
                          context,
                          'Products',
                          Icons.coffee,
                          Colors.brown,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AdminProductsScreen(),
                              ),
                            );
                          },
                          isDark,
                        ),
                        _buildActionCard(
                          context,
                          'Categories',
                          Icons.category,
                          Colors.blue,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AdminCategoriesScreen(),
                              ),
                            );
                          },
                          isDark,
                        ),
                        _buildActionCard(
                          context,
                          'Sales',
                          Icons.bar_chart,
                          Colors.green,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AdminSalesScreen(),
                              ),
                            );
                          },
                          isDark,
                        ),
                        _buildActionCard(
                          context,
                          'Users',
                          Icons.people,
                          Colors.purple,
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AdminUsersScreen(),
                              ),
                            );
                          },
                          isDark,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    // Best Selling Products
                    if (_bestSellingProducts.isNotEmpty) ...[
                      Text(
                        'Best Selling Products',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppTheme.darkBrown,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._bestSellingProducts.map((product) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.coffee),
                            title: Text('Product ID: ${product['productId']}'),
                            trailing: Text(
                              '${product['count']} sold',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                    const SizedBox(height: 24),
                    // Category Sales
                    if (_categorySales.isNotEmpty) ...[
                      Text(
                        'Category Revenue',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : AppTheme.darkBrown,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ..._categorySales.entries.map((entry) {
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const Icon(Icons.category),
                            title: Text(entry.key),
                            trailing: Text(
                              '\$${entry.value.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withOpacity(0.8),
              color,
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.9),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
    bool isDark,
  ) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white : AppTheme.darkBrown,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: isDark ? Colors.white70 : Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

