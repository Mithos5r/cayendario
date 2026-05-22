class FcmTokenModel {
  FcmTokenModel({
    required this.userId,
    required this.token,
    required this.platform,
    required this.updatedAt,
  });

  final String userId;
  final String token;
  final String platform;
  final DateTime updatedAt;

  factory FcmTokenModel.fromMap(Map<String, dynamic> map, String id) {
    return FcmTokenModel(
      userId: map['userId'] as String? ?? '',
      token: map['token'] as String? ?? '',
      platform: map['platform'] as String? ?? '',
      updatedAt: (map['updatedAt'] as DateTime?) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'token': token,
      'platform': platform,
      'updatedAt': updatedAt,
    };
  }
}
