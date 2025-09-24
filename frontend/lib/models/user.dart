class UserSession {
  final String username;
  final String role;
  final String token;

  UserSession({
    required this.username,
    required this.role,
    required this.token,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      username: json['username'],
      role: json['role'],
      token: json['token'],
    );
  }
}