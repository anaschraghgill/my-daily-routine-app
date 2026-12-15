class AppUser {
  final String name;
  final String email;
  final String passwordHash;
  final DateTime createdAt;

  AppUser({
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        name: j['name'] as String,
        email: j['email'] as String,
        passwordHash: j['passwordHash'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
      );
}
