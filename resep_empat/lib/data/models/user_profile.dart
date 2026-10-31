/// Profil pengguna aplikasi.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    required this.email,
    this.bio = '',
    this.photoPath = '',
    this.joinedAt,
  });

  final String id;
  final String name;
  final String email;
  final String bio;

  /// Path file lokal foto profil (opsional, hasil unggahan).
  final String photoPath;
  final DateTime? joinedAt;

  String get initial => name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

  UserProfile copyWith({String? name, String? bio, String? photoPath}) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      email: email,
      bio: bio ?? this.bio,
      photoPath: photoPath ?? this.photoPath,
      joinedAt: joinedAt,
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
      bio: (json['bio'] as String?) ?? '',
      photoPath: (json['photoPath'] as String?) ?? '',
      joinedAt: json['joinedAt'] == null
          ? null
          : DateTime.tryParse(json['joinedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'bio': bio,
        'photoPath': photoPath,
        'joinedAt': joinedAt?.toIso8601String(),
      };
}
