class AuthResponse {
  const AuthResponse({
    required this.accessToken,
    required this.tokenType,
    required this.userId,
    required this.name,
    required this.email,
    required this.role,
  });

  final String accessToken;
  final String tokenType;
  final int userId;
  final String name;
  final String email;
  final String role;

  bool get isAdmin => role == 'ADMIN';

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['accessToken'] as String,
      tokenType: json['tokenType'] as String? ?? 'Bearer',
      userId: (json['userId'] as num).toInt(),
      name: json['name'] as String,
      email: json['email'] as String,
      role: json['role'] as String,
    );
  }
}
