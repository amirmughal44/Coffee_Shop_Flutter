import 'package:supabase_flutter/supabase_flutter.dart';
import 'supabase_service.dart';

class Banner {
  final String id;
  final String title;
  final String subtitle;
  final String imageUrl;
  final String? actionUrl;
  final bool isActive;
  final String position; // 'top' or 'bottom'
  final int order;

  Banner({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    this.actionUrl,
    required this.isActive,
    required this.position,
    required this.order,
  });

  factory Banner.fromSupabase(Map<String, dynamic> data) {
    return Banner(
      id: data['id'] ?? '',
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      imageUrl: data['image_url'] ?? '',
      actionUrl: data['action_url'],
      isActive: data['is_active'] ?? false,
      position: data['position'] ?? 'bottom',
      order: data['order'] ?? 0,
    );
  }

  Map<String, dynamic> toSupabase() {
    return {
      'id': id,
      'title': title,
      'subtitle': subtitle,
      'image_url': imageUrl,
      'action_url': actionUrl,
      'is_active': isActive,
      'position': position,
      'order': order,
    };
  }
}

class SupabaseBannerService {
  static const String tableName = 'banners';
  
  // Get active banners by position
  static Future<List<Banner>> getBannersByPosition(String position) async {
    try {
      if (!SupabaseService.isInitialized) {
        return [];
      }
      
      final client = SupabaseService.client;
      final response = await client
          .from(tableName)
          .select()
          .eq('position', position)
          .eq('is_active', true)
          .order('order', ascending: true);
      
      return (response as List)
          .map((json) => Banner.fromSupabase(json))
          .toList();
    } catch (e) {
      return [];
    }
  }
  
  // Get bottom banner (always active)
  static Future<Banner?> getBottomBanner() async {
    try {
      final banners = await getBannersByPosition('bottom');
      return banners.isNotEmpty ? banners.first : null;
    } catch (e) {
      return null;
    }
  }
  
  // Stream banners for real-time updates
  static Stream<List<Banner>> streamBannersByPosition(String position) {
    if (!SupabaseService.isInitialized) {
      return Stream.value([]);
    }
    
    final client = SupabaseService.client;
    return client
        .from(tableName)
        .stream(primaryKey: ['id'])
        .map((data) => (data as List)
            .where((json) => json['position'] == position && json['is_active'] == true)
            .map((json) => Banner.fromSupabase(json))
            .toList()
            ..sort((a, b) => a.order.compareTo(b.order)));
  }
}

