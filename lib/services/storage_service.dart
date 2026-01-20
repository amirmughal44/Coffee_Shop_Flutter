import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

/// Service for handling Firebase Storage operations
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();

  /// Upload image to Firebase Storage
  Future<String?> uploadImage({
    required File imageFile,
    required String path,
    String? fileName,
  }) async {
    try {
      final ref = _storage.ref().child(path).child(
            fileName ?? DateTime.now().millisecondsSinceEpoch.toString(),
          );
      final uploadTask = ref.putFile(imageFile);
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  /// Upload user profile photo
  Future<String?> uploadProfilePhoto({
    required File imageFile,
    required String userId,
  }) async {
    return uploadImage(
      imageFile: imageFile,
      path: 'users/$userId',
      fileName: 'profile_photo.jpg',
    );
  }

  /// Upload product image
  Future<String?> uploadProductImage({
    required File imageFile,
    required String productId,
  }) async {
    return uploadImage(
      imageFile: imageFile,
      path: 'products/$productId',
      fileName: 'product_image.jpg',
    );
  }

  /// Pick image from gallery
  Future<File?> pickImageFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick image: $e');
    }
  }

  /// Pick image from camera
  Future<File?> pickImageFromCamera() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1024,
        maxHeight: 1024,
      );
      if (image != null) {
        return File(image.path);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to pick image: $e');
    }
  }

  /// Delete image from Firebase Storage
  Future<void> deleteImage(String imageUrl) async {
    try {
      final ref = _storage.refFromURL(imageUrl);
      await ref.delete();
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }
}

