class Profile {
  final int? profileId;
  final String username;
  /// Stored as a hash (never plaintext).
  final String passwordHash;
  final DateTime? createdAt;
  final DateTime? lastLogin;

  const Profile({
    this.profileId,
    required this.username,
    required this.passwordHash,
    this.createdAt,
    this.lastLogin,
  });

  Profile copyWith({
    int? profileId,
    String? username,
    String? passwordHash,
    DateTime? createdAt,
    DateTime? lastLogin,
  }) {
    return Profile(
      profileId: profileId ?? this.profileId,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
      lastLogin: lastLogin ?? this.lastLogin,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'profile_id': profileId,
      'username': username,
      'password_hash': passwordHash,
      'created_at': createdAt?.toIso8601String(),
      'last_login': lastLogin?.toIso8601String(),
    }..removeWhere((key, value) => value == null);
  }

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      profileId: map['profile_id'] as int?,
      username: map['username'] as String,
      passwordHash: map['password_hash'] as String,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      lastLogin: map['last_login'] != null
          ? DateTime.parse(map['last_login'] as String)
          : null,
    );
  }
}

