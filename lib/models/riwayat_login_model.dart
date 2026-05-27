class RiwayatLoginModel {
  final int id;
  final String ipAddress;
  final int attempts;
  final String? blockedUntil;
  final String createdAt;
  final String updatedAt;

  RiwayatLoginModel({
    required this.id,
    required this.ipAddress,
    required this.attempts,
    required this.blockedUntil,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RiwayatLoginModel.fromJson(Map<String, dynamic> json) {
    return RiwayatLoginModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      ipAddress: json['ip_address']?.toString() ?? '',
      attempts: int.tryParse(json['attempts'].toString()) ?? 0,
      blockedUntil: json['blocked_until']?.toString(),
      createdAt: json['created_at']?.toString() ?? '',
      updatedAt: json['updated_at']?.toString() ?? '',
    );
  }
}