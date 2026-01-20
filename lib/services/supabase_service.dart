import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  // Supabase Configuration
  static const String supabaseUrl = 'https://zltqmbsqakfhqtfvvqei.supabase.co';
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InpsdHFtYnNxYWtmaHF0ZnZ2cWVpIiwicm9sZSI6ImFub24iLCJpYXQiOjE3MzY4NTU0NzIsImV4cCI6MjA1MjQzMTQ3Mn0.NbFPLzCChhmeXKrqb2bOnA_R8q2BoZk';
  
  static SupabaseClient? _client;
  
  // Initialize Supabase
  static Future<void> initialize() async {
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        anonKey: supabaseAnonKey,
      );
      _client = Supabase.instance.client;
    } catch (e) {
      throw Exception('Failed to initialize Supabase: $e');
    }
  }
  
  // Get Supabase client
  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('Supabase not initialized. Call initialize() first.');
    }
    return _client!;
  }
  
  // Check if Supabase is initialized
  static bool get isInitialized => _client != null;
}

