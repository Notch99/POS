import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static const String url = 'https://vlssikqccxhqbduqiydh.supabase.co';
  static const String publishableKey =
      'sb_publishable_8v2uOJ9QvFmZbopwLjFdSQ_ioNvVnZ3';

  static Future<void> initialize() {
    return Supabase.initialize(
      url: url,
      publishableKey: publishableKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;

  static DateTime parseDate(dynamic value) {
    if (value is DateTime) return value.toLocal();
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value)?.toLocal() ?? DateTime.now();
    }
    return DateTime.now();
  }
}
