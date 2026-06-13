class AdminUser {
  const AdminUser({
    required this.id,
    required this.email,
    required this.role,
    required this.createdAt,
  });

  final int id;
  final String email;
  final String role;
  final DateTime createdAt;

  factory AdminUser.fromJson(Map<String, dynamic> json) {
    return AdminUser(
      id: int.tryParse('${json['id'] ?? 0}') ?? 0,
      email: '${json['email'] ?? ''}',
      role: '${json['role'] ?? 'User'}',
      createdAt:
          DateTime.tryParse(
            '${json['created_at'] ?? json['createdAt'] ?? ''}',
          ) ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'role': role,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
