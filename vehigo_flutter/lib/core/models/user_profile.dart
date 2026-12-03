/// User role stored in `profiles.role`.
enum UserRole {
  penyewa,
  mitra,
  admin;

  static UserRole? fromString(String? value) {
    if (value == null || value.isEmpty) return null;
    for (final role in UserRole.values) {
      if (role.name == value) return role;
    }
    return null;
  }
}

/// User profile record from the `profiles` table.
class UserProfile {
  const UserProfile({
    required this.id,
    this.role,
    this.fullName,
    this.phone,
    this.avatarUrl,
  });

  final String id;
  final UserRole? role;
  final String? fullName;
  final String? phone;
  final String? avatarUrl;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      role: UserRole.fromString(json['role'] as String?),
      fullName: json['full_name'] as String?,
      phone: json['phone'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );
  }

  UserProfile copyWith({
    UserRole? role,
    String? fullName,
    String? phone,
    String? avatarUrl,
  }) {
    return UserProfile(
      id: id,
      role: role ?? this.role,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      avatarUrl: avatarUrl ?? this.avatarUrl,
    );
  }
}
