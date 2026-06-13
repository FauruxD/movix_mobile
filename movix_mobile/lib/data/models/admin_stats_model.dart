class AdminStats {
  const AdminStats({required this.totalFilms, required this.totalUsers});

  final int totalFilms;
  final int totalUsers;

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      totalFilms: int.tryParse('${json['total_films'] ?? 0}') ?? 0,
      totalUsers: int.tryParse('${json['total_users'] ?? 0}') ?? 0,
    );
  }
}
