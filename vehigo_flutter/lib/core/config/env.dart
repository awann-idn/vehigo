import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Environment configuration supporting both `--dart-define` and `.env`.
abstract final class Env {
  static String get supabaseUrl {
    const defined = String.fromEnvironment('SUPABASE_URL');
    if (defined.isNotEmpty) return defined;
    return dotenv.maybeGet('EXPO_PUBLIC_SUPABASE_URL') ??
        dotenv.maybeGet('SUPABASE_URL') ??
        '';
  }

  static String get supabaseAnonKey {
    const defined = String.fromEnvironment('SUPABASE_ANON_KEY');
    if (defined.isNotEmpty) return defined;
    return dotenv.maybeGet('EXPO_PUBLIC_SUPABASE_ANON_KEY') ??
        dotenv.maybeGet('SUPABASE_ANON_KEY') ??
        '';
  }

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
