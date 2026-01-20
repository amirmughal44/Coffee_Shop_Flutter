import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'supabase_service.dart';
import '../utils/firebase_helper.dart';

class Category {
  final String id;
  final String name;
  final String imageUrl;
  final bool isActive;
  final int order;

  Category({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.isActive,
    required this.order,
  });

  factory Category.fromSupabase(Map<String, dynamic> data) {
    return Category(
      id: data['id'] ?? '',
      name: data['name'] ?? '',
      imageUrl: data['image_url'] ?? '',
      isActive: data['is_active'] ?? true,
      order: data['order'] ?? 0,
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'name': name,
      'image_url': imageUrl,
      'is_active': isActive,
      'order': order,
    };
  }
}

class SupabaseCategoryService {
  static const String tableName = 'categories';
  
  // Get all categories
  static Future<List<Category>> getAllCategories() async {
    try {
      if (FirebaseHelper.isInitialized) {
        final snapshot = await FirebaseFirestore.instance
            .collection(tableName)
            .orderBy('orderIndex', descending: false)
            .get();
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return Category(
            id: doc.id,
            name: data['name'] ?? '',
            imageUrl: data['imageUrl'] ?? '',
            isActive: data['isActive'] ?? true,
            order: data['orderIndex'] ?? 0,
          );
        }).toList();
      }
      if (!SupabaseService.isInitialized) {
        return [];
      }
      
      final client = SupabaseService.client;
      final response = await client
          .from(tableName)
          .select()
          .order('order', ascending: true);
      
      return (response as List)
          .map((json) => Category.fromSupabase(json))
          .toList();
    } catch (e) {
      return [];
    }
  }
  
  // Get active categories
  static Future<List<Category>> getActiveCategories() async {
    try {
      if (FirebaseHelper.isInitialized) {
        final snapshot = await FirebaseFirestore.instance
            .collection(tableName)
            .where('isActive', isEqualTo: true)
            .orderBy('orderIndex', descending: false)
            .get();
        return snapshot.docs.map((doc) {
          final data = doc.data();
          return Category(
            id: doc.id,
            name: data['name'] ?? '',
            imageUrl: data['imageUrl'] ?? '',
            isActive: data['isActive'] ?? true,
            order: data['orderIndex'] ?? 0,
          );
        }).toList();
      }
      if (!SupabaseService.isInitialized) {
        return [];
      }
      
      final client = SupabaseService.client;
      final response = await client
          .from(tableName)
          .select()
          .eq('is_active', true)
          .order('order', ascending: true);
      
      return (response as List)
          .map((json) => Category.fromSupabase(json))
          .toList();
    } catch (e) {
      return [];
    }
  }
  
  // Add category
  static Future<String> addCategory(Category category) async {
    try {
      if (FirebaseHelper.isInitialized) {
        final docRef =
            await FirebaseFirestore.instance.collection(tableName).add({
          'name': category.name,
          'imageUrl': category.imageUrl,
          'isActive': category.isActive,
          'orderIndex': category.order,
          'createdAt': FieldValue.serverTimestamp(),
        });
        return docRef.id;
      }
      if (!SupabaseService.isInitialized) {
        throw Exception('Supabase not initialized');
      }
      
      final client = SupabaseService.client;
      final response = await client
          .from(tableName)
          .insert(category.toSupabase())
          .select()
          .single();
      
      return response['id'] as String;
    } catch (e) {
      throw Exception('Failed to add category: $e');
    }
  }
  
  // Update category
  static Future<void> updateCategory(Category category) async {
    try {
      if (FirebaseHelper.isInitialized) {
        await FirebaseFirestore.instance
            .collection(tableName)
            .doc(category.id)
            .set({
          'name': category.name,
          'imageUrl': category.imageUrl,
          'isActive': category.isActive,
          'orderIndex': category.order,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
        return;
      }
      if (!SupabaseService.isInitialized) {
        throw Exception('Supabase not initialized');
      }
      
      final client = SupabaseService.client;
      await client
          .from(tableName)
          .update(category.toSupabase())
          .eq('id', category.id);
    } catch (e) {
      throw Exception('Failed to update category: $e');
    }
  }
  
  // Delete category
  static Future<void> deleteCategory(String id) async {
    try {
      if (FirebaseHelper.isInitialized) {
        await FirebaseFirestore.instance.collection(tableName).doc(id).delete();
        return;
      }
      if (!SupabaseService.isInitialized) {
        throw Exception('Supabase not initialized');
      }
      
      final client = SupabaseService.client;
      await client
          .from(tableName)
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Failed to delete category: $e');
    }
  }
  
  // Stream categories
  static Stream<List<Category>> streamCategories() {
    if (FirebaseHelper.isInitialized) {
      return FirebaseFirestore.instance
          .collection(tableName)
          .orderBy('orderIndex', descending: false)
          .snapshots()
          .map((snapshot) => snapshot.docs.map((doc) {
                final data = doc.data();
                return Category(
                  id: doc.id,
                  name: data['name'] ?? '',
                  imageUrl: data['imageUrl'] ?? '',
                  isActive: data['isActive'] ?? true,
                  order: data['orderIndex'] ?? 0,
                );
              }).toList());
    }
    if (!SupabaseService.isInitialized) {
      return Stream.value([]);
    }
    
    final client = SupabaseService.client;
    return client
        .from(tableName)
        .stream(primaryKey: ['id'])
        .order('order', ascending: true)
        .map((data) => (data as List)
            .map((json) => Category.fromSupabase(json))
            .toList());
  }
}

