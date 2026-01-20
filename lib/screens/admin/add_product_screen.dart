import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/coffee_product.dart';
import '../../services/supabase_product_service.dart';
import '../../services/supabase_storage_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/firebase_helper.dart';

class AddProductScreen extends StatefulWidget {
  final CoffeeProduct? existingProduct;

  const AddProductScreen({
    super.key,
    this.existingProduct,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  
  String? _selectedCategoryId;
  String? _selectedMilkType;
  bool _isTrending = false;
  bool _isPopular = false;
  File? _selectedImage;
  String? _imageUrl;
  bool _isLoading = false;

  List<Map<String, String>> _categoryOptions = [
    {'id': 'Espresso', 'name': 'Espresso'},
    {'id': 'Latte', 'name': 'Latte'},
    {'id': 'Cold Coffee', 'name': 'Cold Coffee'},
    {'id': 'Special Blends', 'name': 'Special Blends'},
    {'id': 'Cappuccino', 'name': 'Cappuccino'},
    {'id': 'Mocha', 'name': 'Mocha'},
  ];
  final List<String> _milkTypes = ['Whole Milk', 'Oat Milk', 'Almond Milk', 'Soy Milk', 'None'];

  @override
  void initState() {
    super.initState();
    if (widget.existingProduct != null) {
      final product = widget.existingProduct!;
      _nameController.text = product.name;
      _descriptionController.text = product.description;
      _priceController.text = product.price.toString();
      _selectedCategoryId = product.coffeeType;
      _selectedMilkType = product.milkType;
      _isTrending = product.isTrending;
      _isPopular = product.isPopular;
      _imageUrl = product.imageUrl;
    } else {
      _selectedCategoryId = _categoryOptions.first['id'];
    }
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    if (!FirebaseHelper.isInitialized) {
      _syncCategorySelection();
      return;
    }

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('categories')
          .orderBy('orderIndex', descending: false)
          .get();
      final options = snapshot.docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'name': (data['name'] ?? '').toString(),
        };
      }).where((item) => (item['name'] ?? '').isNotEmpty).toList();

      if (options.isNotEmpty && mounted) {
        setState(() {
          _categoryOptions = options;
          if (_selectedCategoryId == null) {
            _selectedCategoryId = _categoryOptions.first['id'];
          }
          _syncCategorySelection();
        });
      } else {
        _syncCategorySelection();
      }
    } catch (_) {
      _syncCategorySelection();
    }
  }

  void _syncCategorySelection() {
    if (_selectedCategoryId == null) {
      _selectedCategoryId = _categoryOptions.first['id'];
      return;
    }
    final byId = _categoryOptions
        .any((option) => option['id'] == _selectedCategoryId);
    if (byId) return;
    final matchByName = _categoryOptions.firstWhere(
      (option) => option['name'] == _selectedCategoryId,
      orElse: () => _categoryOptions.first,
    );
    _selectedCategoryId = matchByName['id'];
  }

  String _getSelectedCategoryName() {
    final option = _categoryOptions.firstWhere(
      (item) => item['id'] == _selectedCategoryId,
      orElse: () => _categoryOptions.first,
    );
    return option['name'] ?? 'Espresso';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1200,
    );

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _imageUrl = null; // Clear existing URL when new image is selected
      });
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedImage == null && _imageUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an image'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String finalImageUrl = _imageUrl ?? '';

      // Upload image if new image is selected
      if (_selectedImage != null) {
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        final categoryFolder =
            _getSelectedCategoryName().toLowerCase().replaceAll(' ', '-');
        finalImageUrl = await SupabaseStorageService.uploadImage(
          imageFile: _selectedImage!,
          fileName: fileName,
          folder: categoryFolder,
        );
      }

      final product = CoffeeProduct(
        id: widget.existingProduct?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text),
        imageUrl: finalImageUrl,
        coffeeType: _getSelectedCategoryName(),
        milkType: _selectedMilkType,
        rating: widget.existingProduct?.rating ?? 4.0,
        isTrending: _isTrending,
        isPopular: _isPopular,
      );

      if (widget.existingProduct != null) {
        await SupabaseProductService.updateProduct(product);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Product updated successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await SupabaseProductService.addProduct(product);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Product added successfully'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingProduct == null ? 'Add Product' : 'Edit Product',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        backgroundColor: isDark ? AppTheme.darkBrown : AppTheme.darkBrown,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Selection
              Text(
                'Product Image',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppTheme.darkBrown,
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey.shade800 : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                      width: 2,
                      style: BorderStyle.solid,
                    ),
                  ),
                  child: _selectedImage != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            _selectedImage!,
                            fit: BoxFit.cover,
                          ),
                        )
                      : _imageUrl != null && _imageUrl!.isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: _imageUrl!.startsWith('assets/')
                                  ? Image.asset(
                                      _imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          _buildImagePlaceholder(isDark),
                                    )
                                  : Image.network(
                                      _imageUrl!,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) =>
                                          _buildImagePlaceholder(isDark),
                                    ),
                            )
                          : _buildImagePlaceholder(isDark),
                ),
              ),
              const SizedBox(height: 24),
              // Product Name
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Product Name',
                  prefixIcon: Icon(Icons.coffee),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Product name is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Description
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  prefixIcon: Icon(Icons.description),
                ),
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Description is required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Price
              TextFormField(
                controller: _priceController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Price',
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Price is required';
                  }
                  final price = double.tryParse(value);
                  if (price == null || price <= 0) {
                    return 'Please enter a valid price';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Category
              DropdownButtonFormField<String>(
                value: _selectedCategoryId,
                decoration: const InputDecoration(
                  labelText: 'Category',
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categoryOptions.map((category) {
                  return DropdownMenuItem(
                    value: category['id'],
                    child: Text(category['name'] ?? ''),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategoryId = value!;
                  });
                },
              ),
              const SizedBox(height: 16),
              // Milk Type
              DropdownButtonFormField<String>(
                value: _selectedMilkType,
                decoration: const InputDecoration(
                  labelText: 'Milk Type (Optional)',
                  prefixIcon: Icon(Icons.local_drink),
                ),
                items: [
                  const DropdownMenuItem<String>(
                    value: null,
                    child: Text('None'),
                  ),
                  ..._milkTypes.map((milk) {
                    return DropdownMenuItem(
                      value: milk,
                      child: Text(milk),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedMilkType = value;
                  });
                },
              ),
              const SizedBox(height: 24),
              // Trending & Popular
              CheckboxListTile(
                title: const Text('Trending Product'),
                value: _isTrending,
                onChanged: (value) {
                  setState(() {
                    _isTrending = value ?? false;
                  });
                },
              ),
              CheckboxListTile(
                title: const Text('Popular Product'),
                value: _isPopular,
                onChanged: (value) {
                  setState(() {
                    _isPopular = value ?? false;
                  });
                },
              ),
              const SizedBox(height: 32),
              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
                    foregroundColor: isDark ? AppTheme.darkBrown : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          widget.existingProduct == null ? 'Add Product' : 'Update Product',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImagePlaceholder(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_photo_alternate,
            size: 48,
            color: isDark ? AppTheme.lightBrown : AppTheme.primaryBrown,
          ),
          const SizedBox(height: 8),
          Text(
            'Tap to select image',
            style: TextStyle(
              color: isDark ? Colors.white70 : Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

