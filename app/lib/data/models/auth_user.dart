class AuthUser {
  const AuthUser({required this.id, required this.username});

  final int id;
  final String username;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as num).toInt(),
      username: json['username'] as String,
    );
  }
}
