import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/coffee_product.dart';
import '../theme/app_theme.dart';

class CoffeeCard extends StatefulWidget {
  final CoffeeProduct coffee;
  final VoidCallback? onBuyNow;
  final VoidCallback? onAddToCart;
  final VoidCallback? onFavorite;
  final bool isFavorite;
  final VoidCallback? onTap;
  final bool showTrendingBadge; // New parameter to control trending badge

  const CoffeeCard({
    super.key,
    required this.coffee,
    this.onBuyNow,
    this.onAddToCart,
    this.onFavorite,
    this.isFavorite = false,
    this.onTap,
    this.showTrendingBadge = false, // Default to false
  });

  @override
  State<CoffeeCard> createState() => _CoffeeCardState();
}

class _CoffeeCardState extends State<CoffeeCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
    _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
    _controller.reverse();
    if (widget.onTap != null) {
      Future.delayed(const Duration(milliseconds: 100), () {
        widget.onTap?.call();
      });
    }
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.4)
                    : Colors.black.withOpacity(0.12),
                blurRadius: 16,
                spreadRadius: 0,
                offset: const Offset(0, 6),
              ),
              BoxShadow(
                color: (isDark ? AppTheme.lightBrown : AppTheme.primaryBrown)
                    .withOpacity(0.05),
                blurRadius: 8,
                spreadRadius: 2,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(
              color: isDark
                  ? Colors.white.withOpacity(0.05)
                  : Colors.brown.withOpacity(0.1),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Section with better styling - larger image
              Expanded(
                flex: 5, // Increased from 4 to 5 for larger images
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                      ),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: Theme.of(context).brightness == Brightness.dark
                                ? [
                                    AppTheme.darkBrown.withOpacity(0.3),
                                    AppTheme.darkBrown.withOpacity(0.2),
                                  ]
                                : [
                                    AppTheme.cream,
                                    AppTheme.cream.withOpacity(0.8),
                                  ],
                          ),
                        ),
                        child: widget.coffee.imageUrl.isNotEmpty
                            ? _buildCoffeeImage(widget.coffee.imageUrl)
                            : _buildPlaceholderImage(),
                      ),
                    ),
                    // Favorite Button - Enhanced with animation
                    if (widget.onFavorite != null)
                      Positioned(
                        top: 10,
                        left: 10,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: widget.onFavorite,
                            borderRadius: BorderRadius.circular(22),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                gradient: widget.isFavorite
                                    ? LinearGradient(
                                        colors: [
                                          Colors.red.shade600,
                                          Colors.red.shade400,
                                        ],
                                      )
                                    : null,
                                color: widget.isFavorite
                                    ? null
                                    : Colors.black.withOpacity(0.5),
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: widget.isFavorite
                                    ? [
                                        BoxShadow(
                                          color: Colors.red.withOpacity(0.4),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Icon(
                                widget.isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Content Section - Compact layout to prevent overflow
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Name - compact
                    Text(
                      widget.coffee.name,
                      style: TextStyle(
                        color: Theme.of(context).textTheme.titleLarge?.color ?? Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.1,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 1),
                    // Description - compact
                    Text(
                      widget.coffee.description,
                      style: TextStyle(
                        color: (Theme.of(context).textTheme.bodyMedium?.color ?? Colors.white).withOpacity(0.7),
                        fontSize: 8,
                        fontWeight: FontWeight.w400,
                        height: 1.0,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    // Price - compact
                    Text(
                      '\$ ${widget.coffee.price.toStringAsFixed(1)}',
                      style: TextStyle(
                        color: Theme.of(context).textTheme.titleLarge?.color ?? Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.1,
                      ),
                    ),
                    const SizedBox(height: 3),
                    // Action Buttons Row - Enhanced with better design
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Add to Favorites Button
                        Expanded(
                          child: Container(
                            height: 24,
                            decoration: BoxDecoration(
                              gradient: widget.isFavorite
                                  ? LinearGradient(
                                      colors: [
                                        Colors.red.shade500,
                                        Colors.red.shade400,
                                      ],
                                    )
                                  : null,
                              color: widget.isFavorite
                                  ? null
                                  : Colors.grey.shade400,
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: widget.isFavorite
                                  ? [
                                      BoxShadow(
                                        color: Colors.red.withOpacity(0.3),
                                        blurRadius: 4,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: widget.onFavorite,
                                child: Center(
                                  child: Icon(
                                    widget.isFavorite
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: Colors.white,
                                    size: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 3),
                        // Add to Cart Button
                        Expanded(
                          child: Container(
                            height: 24,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.orange.shade600,
                                  Colors.orange.shade500,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(6),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.orange.withOpacity(0.3),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Material(
                              color: Colors.transparent,
                              child: InkWell(
                                borderRadius: BorderRadius.circular(6),
                                onTap: widget.onAddToCart,
                                child: const Center(
                                  child: Icon(
                                    Icons.shopping_cart_outlined,
                                    color: Colors.white,
                                    size: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  AppTheme.darkBrown.withOpacity(0.4),
                  AppTheme.darkBrown.withOpacity(0.2),
                ]
              : [
                  Colors.brown.shade100,
                  Colors.brown.shade50,
                ],
        ),
      ),
      child: Center(
        child: Icon(
          Icons.local_cafe,
          size: 50,
          color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
        ),
      ),
    );
  }

  Widget _buildCoffeeImage(String imageUrl) {
    if (imageUrl.startsWith('assets/')) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
      );
    }

    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        placeholder: (context, url) => Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: Theme.of(context).brightness == Brightness.dark
                  ? [
                      AppTheme.darkBrown.withOpacity(0.4),
                      AppTheme.darkBrown.withOpacity(0.2),
                    ]
                  : [
                      Colors.brown.shade200,
                      Colors.brown.shade100,
                    ],
            ),
          ),
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.brown,
              ),
            ),
          ),
        ),
        errorWidget: (context, url, error) {
          debugPrint('Error loading network image: $url - $error');
          return _buildPlaceholderImage();
        },
        fadeInDuration: const Duration(milliseconds: 300),
        fadeOutDuration: const Duration(milliseconds: 100),
      );
    }

    final filePath = imageUrl.replaceFirst('file://', '');
    return Image.file(
      File(filePath),
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
    );
  }
}
