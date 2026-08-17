/// 用户配置模型
class UserProfile {
  /// API Key
  String? apiKey;

  /// 用户名
  String? nickname;

  /// 创建时间
  final DateTime createdAt;

  /// 更新时间
  DateTime updatedAt;

  UserProfile({
    this.apiKey,
    this.nickname,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// 从Map创建
  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      apiKey: map['api_key'] as String?,
      nickname: map['nickname'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
    );
  }

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'api_key': apiKey,
      'nickname': nickname,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// 复制并修改
  UserProfile copyWith({
    String? apiKey,
    String? nickname,
  }) {
    return UserProfile(
      apiKey: apiKey ?? this.apiKey,
      nickname: nickname ?? this.nickname,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }

  /// 是否已配置API Key
  bool get hasApiKey => apiKey != null && apiKey!.isNotEmpty;
}