import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/coffee_product.dart';
import '../utils/firebase_helper.dart';

class FirestoreService {
  FirebaseFirestore? _firestore;
  final String _collection = 'coffees';

  FirebaseFirestore get firestore {
    if (_firestore == null) {
      if (FirebaseHelper.isInitialized) {
        _firestore = FirebaseFirestore.instance;
      } else {
        throw Exception('Firebase is not initialized');
      }
    }
    return _firestore!;
  }

  // Get all trending coffees
  Stream<List<CoffeeProduct>> getTrendingCoffees() {
    if (!FirebaseHelper.isInitialized) {
      return Stream.value([]);
    }
    try {
      return firestore
          .collection(_collection)
          .where('isTrending', isEqualTo: true)
          .orderBy('rating', descending: true)
          .limit(20)
          .snapshots()
          .map((snapshot) {
            if (snapshot.docs.isEmpty) return <CoffeeProduct>[];
            return snapshot.docs
                .map((doc) {
                  try {
                    return CoffeeProduct.fromFirestore(
                        doc.data() as Map<String, dynamic>, doc.id);
                  } catch (e) {
                    debugPrint('Error parsing coffee product ${doc.id}: $e');
                    return null;
                  }
                })
                .whereType<CoffeeProduct>()
                .toList();
          })
          .handleError((error) {
            debugPrint('Error getting trending coffees: $error');
            return <CoffeeProduct>[];
          });
    } catch (e) {
      debugPrint('Error in getTrendingCoffees: $e');
      return Stream.value([]);
    }
  }

  // Get all coffees with optional filters
  Stream<List<CoffeeProduct>> getCoffees({
    String? coffeeType,
    String? milkType,
    bool? isTrending,
    bool? isPopular,
    double? maxPrice,
    int limit = 50,
  }) {
    if (!FirebaseHelper.isInitialized) {
      return Stream.value([]);
    }
    try {
      Query query = firestore.collection(_collection);
      bool hasWhereClause = false;
      bool needsInMemorySort = false;

      if (coffeeType != null && coffeeType.isNotEmpty) {
        query = query.where('coffeeType', isEqualTo: coffeeType);
        hasWhereClause = true;
      }

      if (milkType != null && milkType.isNotEmpty) {
        query = query.where('milkType', isEqualTo: milkType);
        hasWhereClause = true;
      }

      if (isTrending != null) {
        query = query.where('isTrending', isEqualTo: isTrending);
        hasWhereClause = true;
      }

      if (isPopular != null) {
        query = query.where('isPopular', isEqualTo: isPopular);
        hasWhereClause = true;
      }

      // Use orderBy only when we have filters that match our indexes
      // Indexes: isTrending (asc) + rating (desc) + _name_ (desc)
      //          coffeeType (asc) + rating (desc) + _name_ (desc)
      // For now, fetch all without orderBy to avoid index issues, then sort in memory
      // This ensures coffees are displayed even if indexes are still building
      needsInMemorySort = true;

      query = query.limit(limit);

      return query.snapshots().map((snapshot) {
        if (snapshot.docs.isEmpty) return <CoffeeProduct>[];
        List<CoffeeProduct> products = snapshot.docs
            .map((doc) {
              try {
                return CoffeeProduct.fromFirestore(
                    doc.data() as Map<String, dynamic>, doc.id);
              } catch (e) {
                debugPrint('Error parsing coffee product ${doc.id}: $e');
                return null;
              }
            })
            .whereType<CoffeeProduct>()
            .toList();

        // Sort by rating in memory if needed
        if (needsInMemorySort) {
          products.sort((a, b) => b.rating.compareTo(a.rating));
        }

        if (maxPrice != null) {
          products = products.where((p) => p.price <= maxPrice).toList();
        }

        return products;
      }).handleError((error) {
        debugPrint('Error getting coffees: $error');
        // Return empty list on error, but log it for debugging
        return <CoffeeProduct>[];
      });
    } catch (e) {
      debugPrint('Error in getCoffees: $e');
      return Stream.value([]);
    }
  }

  // Search coffees by name
  Stream<List<CoffeeProduct>> searchCoffees(String searchQuery) {
    if (!FirebaseHelper.isInitialized) {
      return Stream.value([]);
    }
    if (searchQuery.isEmpty) {
      return getCoffees();
    }

    try {
      return firestore
          .collection(_collection)
          .orderBy('name')
          .startAt([searchQuery.toLowerCase()])
          .endAt(['${searchQuery.toLowerCase()}\uf8ff'])
          .limit(20)
          .snapshots()
          .map((snapshot) {
            if (snapshot.docs.isEmpty) return <CoffeeProduct>[];
            return snapshot.docs
                .map((doc) {
                  try {
                    return CoffeeProduct.fromFirestore(
                        doc.data() as Map<String, dynamic>, doc.id);
                  } catch (e) {
                    debugPrint('Error parsing coffee product ${doc.id}: $e');
                    return null;
                  }
                })
                .whereType<CoffeeProduct>()
                .toList();
          })
          .handleError((error) {
            debugPrint('Error searching coffees: $error');
            return <CoffeeProduct>[];
          });
    } catch (e) {
      debugPrint('Error in searchCoffees: $e');
      return Stream.value([]);
    }
  }

  // Get coffee by ID
  Future<CoffeeProduct?> getCoffeeById(String id) async {
    if (!FirebaseHelper.isInitialized || id.isEmpty) {
      return null;
    }
    try {
      final doc = await firestore.collection(_collection).doc(id).get();
      if (doc.exists && doc.data() != null) {
        return CoffeeProduct.fromFirestore(
            doc.data()! as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      debugPrint('Error getting coffee by ID: $e');
      return null;
    }
  }

  // Get promotional banners
  Stream<List<Map<String, dynamic>>> getPromotionalBanners() {
    if (!FirebaseHelper.isInitialized) {
      return Stream.value([]);
    }
    try {
      return firestore
          .collection('promotional_banners')
          .where('isActive', isEqualTo: true)
          .orderBy('order', descending: false)
          .limit(5)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => {
                    'id': doc.id,
                    ...doc.data() as Map<String, dynamic>,
                  })
              .toList())
          .handleError((error) {
            debugPrint('Error getting promotional banners: $error');
            return <Map<String, dynamic>>[];
          });
    } catch (e) {
      debugPrint('Error in getPromotionalBanners: $e');
      return Stream.value([]);
    }
  }
}

