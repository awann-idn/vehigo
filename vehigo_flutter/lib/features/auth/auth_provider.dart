import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/models/user_profile.dart';
import '../../core/supabase/supabase_client.dart';

class AppAuthState {
  const AppAuthState({
    this.session,
    this.user,
    this.profile,
    this.isLoading = true,
    this.profileError,
  });

  final Session? session;
  final User? user;
  final UserProfile? profile;
  final bool isLoading;
  final String? profileError;

  UserRole? get role => profile?.role;
  bool get isAuthenticated => session != null && user != null;

  AppAuthState copyWith({
    Session? session,
    User? user,
    UserProfile? profile,
    bool? isLoading,
    String? profileError,
    bool clearSession = false,
    bool clearProfile = false,
    bool clearError = false,
  }) {
    return AppAuthState(
      session: clearSession ? null : (session ?? this.session),
      user: clearSession ? null : (user ?? this.user),
      profile: clearProfile ? null : (profile ?? this.profile),
      isLoading: isLoading ?? this.isLoading,
      profileError: clearError ? null : (profileError ?? this.profileError),
    );
  }
}

class AuthNotifier extends Notifier<AppAuthState> {
  StreamSubscription<AuthState>? _sub;

  @override
  AppAuthState build() {
    _sub?.cancel();
    _sub = supabase.auth.onAuthStateChange.listen((data) {
      unawaited(_handleAuthChange(data.session));
    });
    ref.onDispose(() {
      _sub?.cancel();
    });

    final currentSession = supabase.auth.currentSession;
    if (currentSession != null) {
      Future.microtask(() => _handleAuthChange(currentSession));
      return AppAuthState(
        session: currentSession,
        user: currentSession.user,
        isLoading: true,
      );
    }

    return const AppAuthState(isLoading: false);
  }

  Future<void> _handleAuthChange(Session? session) async {
    if (session == null) {
      state = const AppAuthState(isLoading: false);
      return;
    }
    state = state.copyWith(
      session: session,
      user: session.user,
      isLoading: true,
      clearError: true,
    );
    await _fetchProfile(session.user.id);
    state = state.copyWith(isLoading: false);
  }

  Future<void> _fetchProfile(String userId) async {
    try {
      final data = await supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .maybeSingle();

      if (data != null) {
        state = state.copyWith(
          profile: UserProfile.fromJson(data),
          clearError: true,
        );
      } else {
        state = state.copyWith(
          profile: UserProfile(id: userId),
          clearError: true,
        );
      }
    } catch (err) {
      state = state.copyWith(
        profileError: err.toString(),
        clearProfile: true,
      );
    }
  }

  Future<void> refreshProfile() async {
    final userId = state.user?.id;
    if (userId != null) {
      await _fetchProfile(userId);
    }
  }

  Future<void> updateRole(UserRole newRole) async {
    final user = state.user;
    if (user == null) return;
    if (newRole != UserRole.penyewa && newRole != UserRole.mitra) {
      throw ArgumentError('Only penyewa or mitra can be selected.');
    }

    await supabase
        .from('profiles')
        .update({
          'role': newRole.name,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', user.id);

    final current = state.profile ?? UserProfile(id: user.id);
    state = state.copyWith(
      profile: current.copyWith(role: newRole),
      clearError: true,
    );
  }

  Future<void> signOut() async {
    try {
      await supabase.auth.signOut();
    } finally {
      state = const AppAuthState(isLoading: false);
    }
  }
}

final authProvider = NotifierProvider<AuthNotifier, AppAuthState>(
  AuthNotifier.new,
);
