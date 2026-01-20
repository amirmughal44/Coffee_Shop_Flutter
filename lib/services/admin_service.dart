import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AdminService {
  static const String adminCollection = 'admins';
  
  // Check if user is admin
  static Future<bool> isAdmin(String? userId) async {
    if (userId == null) return false;
    
    try {
      final doc = await FirebaseFirestore.instance
          .collection(adminCollection)
          .doc(userId)
          .get();
      
      return doc.exists && (doc.data()?['isAdmin'] == true);
    } catch (e) {
      return false;
    }
  }
  
  // Add admin (for initial setup)
  static Future<void> addAdmin(String userId, {String? email}) async {
    await FirebaseFirestore.instance
        .collection(adminCollection)
        .doc(userId)
        .set({
      'isAdmin': true,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
  
  // Remove admin
  static Future<void> removeAdmin(String userId) async {
    await FirebaseFirestore.instance
        .collection(adminCollection)
        .doc(userId)
        .delete();
  }
}

