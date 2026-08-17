/// 聊天消息模型
class ChatMessage {
  /// 消息ID
  final String id;

  /// 会话ID
  final String sessionId;

  /// 角色: user/assistant
  final String role;

  /// 消息内容
  String content;

  /// 发送时间
  final DateTime timestamp;

  /// 是否正在生成中（流式输出）
  bool isGenerating;

  ChatMessage({
    required this.id,
    required this.sessionId,
    required this.role,
    required this.content,
    DateTime? timestamp,
    this.isGenerating = false,
  }) : timestamp = timestamp ?? DateTime.now();

  /// 从Map创建
  factory ChatMessage.fromMap(Map<String, dynamic> map) {
    return ChatMessage(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      role: map['role'] as String,
      content: map['content'] as String,
      timestamp: DateTime.parse(map['timestamp'] as String),
      isGenerating: (map['is_generating'] as int?) == 1,
    );
  }

  /// 转换为Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'role': role,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
      'is_generating': isGenerating ? 1 : 0,
    };
  }

  /// 复制并修改
  ChatMessage copyWith({
    String? content,
    bool? isGenerating,
  }) {
    return ChatMessage(
      id: id,
      sessionId: sessionId,
      role: role,
      content: content ?? this.content,
      timestamp: timestamp,
      isGenerating: isGenerating ?? this.isGenerating,
    );
  }

  /// 是否为用户消息
  bool get isUser => role == 'user';

  /// 是否为AI消息
  bool get isAssistant => role == 'assistant';
}