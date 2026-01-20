import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/user_data_service.dart';

/// Provider for managing user favorites
class FavoritesProvider extends ChangeNotifier {
  final UserDataService _userDataService = UserDataService();
  String? _userId;
  List<String> _favoriteIds = [];
  bool _isLoading = false;

  List<String> get favoriteIds => _favoriteIds;
  bool get isLoading => _isLoading;
  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  /// Set user ID and load favorites
  void setUserId(String? userId) {
    if (_userId != userId) {
      _userId = userId;
      _favoriteIds = [];
      if (userId != null) {
        _loadFavorites();
      }
    }
  }

  /// Load favorites from Firestore
  void _loadFavorites() {
    if (_userId == null) return;

    _userDataService.getFavorites(_userId!).listen(
      (favorites) {
        _favoriteIds = favorites;
        notifyListeners();
      },
      onError: (error) {
        debugPrint('Error loading favorites: $error');
      },
    );
  }

  /// Toggle favorite status
  Future<bool> toggleFavorite(String productId) async {
    if (_userId == null) return false;

    try {
      _isLoading = true;
      notifyListeners();

      if (_favoriteIds.contains(productId)) {
        await _userDataService.removeFromFavorites(_userId!, productId);
        _favoriteIds.remove(productId);
      } else {
        await _userDataService.addToFavorites(_userId!, productId);
        _favoriteIds.add(productId);
      }

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error toggling favorite: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Add to favorites
  Future<bool> addFavorite(String productId) async {
    if (_userId == null) return false;
    if (_favoriteIds.contains(productId)) return true;

    try {
      await _userDataService.addToFavorites(_userId!, productId);
      _favoriteIds.add(productId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error adding favorite: $e');
      return false;
    }
  }

  /// Remove from favorites
  Future<bool> removeFavorite(String productId) async {
    if (_userId == null) return false;
    if (!_favoriteIds.contains(productId)) return true;

    try {
      await _userDataService.removeFromFavorites(_userId!, productId);
      _favoriteIds.remove(productId);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error removing favorite: $e');
      return false;
    }
  }
}

