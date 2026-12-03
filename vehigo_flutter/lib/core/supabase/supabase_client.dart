import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/env.dart';

/// Convenience accessor for the initialized Supabase client.
SupabaseClient get supabase => Supabase.instance.client;

/// Initializes Supabase with PKCE auth flow for Android/iOS deep links (`vehigo://`).
Future<void> initSupabase() async {
  if (!Env.isConfigured) {
    throw StateError(
      'Missing SUPABASE_URL or SUPABASE_ANON_KEY. '
      'Provide them via --dart-define or .env.',
    );
  }
  await Supabase.initialize(
    url: Env.supabaseUrl,
    publishableKey: Env.supabaseAnonKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
    ),
  );
}
