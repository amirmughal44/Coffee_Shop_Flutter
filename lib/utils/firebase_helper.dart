import 'package:firebase_core/firebase_core.dart';

class FirebaseHelper {
  static bool? _isInitialized;
  
  /// Check if Firebase is initialized
  /// Returns false if Firebase is not initialized or if there's an error
  static bool get isInitialized {
    if (_isInitialized == null) {
      try {
        // Try to access Firebase app to check if initialized
        // This will throw an exception if Firebase is not initialized
        final app = Firebase.app();
        _isInitialized = app != null;
      } catch (e) {
        // Firebase is not initialized or there's an error
        _isInitialized = false;
      }
    }
    return _isInitialized ?? false;
  }

  /// Reset the check (useful for testing or after initialization)
  static void reset() {
    _isInitialized = null;
  }

  /// Manually set initialization status (useful after initializing Firebase)
  static void setInitialized(bool value) {
    _isInitialized = value;
  }
}

