import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class AppConfig {
  static String get supabaseUrl =>
      _required('SUPABASE_URL');

  static String get supabasePublishableKey =>
      _required('SUPABASE_PUBLISHABLE_KEY');

  static String get googleWebClientId =>
      _required('GOOGLE_WEB_CLIENT_ID');

  static String _required(String key) {
    final value = dotenv.env[key]?.trim();

    if (value == null || value.isEmpty) {
      throw StateError('Missing environment variable: $key');
    }

    return value;
  }
}