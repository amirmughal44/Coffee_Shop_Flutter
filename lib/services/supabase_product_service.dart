import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/coffee_product.dart';
import 'supabase_service.dart';
import '../utils/firebase_helper.dart';

class SupabaseProductService {
  static const String tableName = 'products';
  
  // Get all products
  static Future<List<CoffeeProduct>> getAllProducts() async {
    try {
      if (FirebaseHelper.isInitialized) {
        final snapshot =
            await FirebaseFirestore.instance.collection('coffees').get();
        return snapshot.docs
            .map((doc) => CoffeeProduct.fromFirestore(doc.data(), doc.id))
            .toList();
      }
      if (!SupabaseService.isInitialized) {
        return [];
      }
      
      final client = SupabaseService.client;
      final response = await client
          .from(tableName)
          .select()
          .order('created_at', ascending: false);
      
      return (response as List)
          .map((json) => CoffeeProduct.fromSupabase(json))
          .toList();
    } catch (e) {
      return [];
    }
  }
  
  // Get products by category
  static Future<List<CoffeeProduct>> getProductsByCategory(String category) async {
    try {
      if (FirebaseHelper.isInitialized) {
        final snapshot = await FirebaseFirestore.instance
            .collection('coffees')
            .where('coffeeType', isEqualTo: category)
            .get();
        return snapshot.docs
            .map((doc) => CoffeeProduct.fromFirestore(doc.data(), doc.id))
            .toList();
      }
      if (!SupabaseService.isInitialized) {
        return [];
      }
      
      final client = SupabaseService.client;
      final response = await client
          .from(tableName)
          .select()
          .eq('category', category)
          .order('created_at', ascending: false);
      
      return (response as List)
          .map((json) => CoffeeProduct.fromSupabase(json))
          .toList();
    } catch (e) {
      return [];
    }
  }
  
  // Get trending products
  static Future<List<CoffeeProduct>> getTrendingProducts() async {
    try {
      if (FirebaseHelper.isInitialized) {
        final snapshot = await FirebaseFirestore.instance
            .collection('coffees')
            .where('isTrending', isEqualTo: true)
            .get();
        return snapshot.docs
            .map((doc) => CoffeeProduct.fromFirestore(doc.data(), doc.id))
            .toList();
      }
      if (!SupabaseService.isInitialized) {
        return [];
      }
      
      final client = SupabaseService.client;
      final response = await client
          .from(tableName)
          .select()
          .eq('is_trending', true)
          .order('created_at', ascending: false);
      
      return (response as List)
          .map((json) => CoffeeProduct.fromSupabase(json))
          .toList();
    } catch (e) {
      return [];
    }
  }
  
  // Get product by ID
  static Future<CoffeeProduct?> getProductById(String id) async {
    try {
      if (FirebaseHelper.isInitialized) {
        final doc = await FirebaseFirestore.instance
            .collection('coffees')
            .doc(id)
            .get();
        if (!doc.exists) return null;
        return CoffeeProduct.fromFirestore(doc.data() ?? {}, doc.id);
      }
      if (!SupabaseService.isInitialized) {
        return null;
      }
      
      final client = SupabaseService.client;
      final response = await client
          .from(tableName)
          .select()
          .eq('id', id)
          .single();
      
      return CoffeeProduct.fromSupabase(response);
    } catch (e) {
      return null;
    }
  }
  
  // Add new product (Admin)
  static Future<String> addProduct(CoffeeProduct product) async {
    try {
      if (FirebaseHelper.isInitialized) {
        final docRef = FirebaseFirestore.instance
            .collection('coffees')
            .doc(product.id.isNotEmpty
                ? product.id
                : FirebaseFirestore.instance.collection('coffees').doc().id);
        await docRef.set({
          ...product.toFirestore(),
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
          .insert(product.toSupabase())
          .select()
          .single();
      
      return response['id'] as String;
    } catch (e) {
      throw Exception('Failed to add product: $e');
    }
  }
  
  // Update product (Admin)
  static Future<void> updateProduct(CoffeeProduct product) async {
    try {
      if (FirebaseHelper.isInitialized) {
        await FirebaseFirestore.instance
            .collection('coffees')
            .doc(product.id)
            .set({
          ...product.toFirestore(),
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
          .update(product.toSupabase())
          .eq('id', product.id);
    } catch (e) {
      throw Exception('Failed to update product: $e');
    }
  }
  
  // Delete product (Admin)
  static Future<void> deleteProduct(String id) async {
    try {
      if (FirebaseHelper.isInitialized) {
        await FirebaseFirestore.instance.collection('coffees').doc(id).delete();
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
      throw Exception('Failed to delete product: $e');
    }
  }
  
  // Stream products for real-time updates
  static Stream<List<CoffeeProduct>> streamProducts() {
    if (FirebaseHelper.isInitialized) {
      return FirebaseFirestore.instance
          .collection('coffees')
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => CoffeeProduct.fromFirestore(doc.data(), doc.id))
              .toList());
    }
    if (!SupabaseService.isInitialized) {
      return Stream.value([]);
    }
    
    final client = SupabaseService.client;
    return client
        .from(tableName)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => (data as List)
            .map((json) => CoffeeProduct.fromSupabase(json))
            .toList());
  }
  
  // Stream products by category
  static Stream<List<CoffeeProduct>> streamProductsByCategory(String category) {
    if (FirebaseHelper.isInitialized) {
      return FirebaseFirestore.instance
          .collection('coffees')
          .where('coffeeType', isEqualTo: category)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => CoffeeProduct.fromFirestore(doc.data(), doc.id))
              .toList());
    }
    if (!SupabaseService.isInitialized) {
      return Stream.value([]);
    }
    
    final client = SupabaseService.client;
    return client
        .from(tableName)
        .stream(primaryKey: ['id'])
        .eq('category', category)
        .order('created_at', ascending: false)
        .map((data) => (data as List)
            .map((json) => CoffeeProduct.fromSupabase(json))
            .toList());
  }
}

