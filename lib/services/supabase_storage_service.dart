import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class SupabaseStorageService {
  static const String bucketName = 'product-images';
  
  // Upload image to Supabase Storage
  static Future<String> uploadImage({
    required File imageFile,
    required String fileName,
    String? folder,
  }) async {
    try {
      if (!SupabaseService.isInitialized) {
        return imageFile.path;
      }
      
      final client = SupabaseService.client;
      
      // Create folder path if provided
      final path = folder != null ? '$folder/$fileName' : fileName;
      
      // Read file bytes
      final fileBytes = await imageFile.readAsBytes();
      
      // Upload to Supabase Storage using uploadBinary for bytes
      await client.storage.from(bucketName).uploadBinary(
        path,
        fileBytes,
        fileOptions: const FileOptions(
          contentType: 'image/jpeg',
          upsert: true,
        ),
      );
      
      // Get public URL
      final publicUrl = client.storage.from(bucketName).getPublicUrl(path);
      
      return publicUrl;
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }
  
  // Delete image from Supabase Storage
  static Future<void> deleteImage(String imageUrl) async {
    try {
      if (!SupabaseService.isInitialized) {
        return;
      }
      
      final client = SupabaseService.client;
      
      // Extract path from URL
      final uri = Uri.parse(imageUrl);
      final path = uri.pathSegments.last;
      
      // Delete from storage
      await client.storage.from(bucketName).remove([path]);
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }
  
  // Get public URL for an image
  static String getPublicUrl(String path) {
    if (!SupabaseService.isInitialized) {
      return path;
    }
    
    final client = SupabaseService.client;
    return client.storage.from(bucketName).getPublicUrl(path);
  }
}

