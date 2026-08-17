import 'package:flutter/foundation.dart';
import '../models/chat_message.dart';
import '../services/ai_service.dart';
import '../services/storage_service.dart';

/// AI 聊天状态管理
class ChatProvider extends ChangeNotifier {
  final AiService _aiService;
  final StorageService _storage;

  List<ChatMessage> _messages = [];
  bool _isLoading = false;
  String? _error;
  String? _apiKey;

  ChatProvider({
    AiService? aiService,
    StorageService? storage,
  })  : _aiService = aiService ?? AiService(),
        _storage = storage ?? StorageService();

  List<ChatMessage> get messages => List.unmodifiable(_messages);
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasApiKey => _apiKey != null && _apiKey!.isNotEmpty;

  /// 加载 API Key
  Future<void> loadApiKey() async {
    _apiKey = await _storage.getApiKey();
    if (_apiKey != null && _apiKey!.isNotEmpty) {
      _aiService.setApiKey(_apiKey!);
    }
    notifyListeners();
  }

  /// 设置 API Key
  Future<void> setApiKey(String apiKey) async {
    _apiKey = apiKey;
    _aiService.setApiKey(apiKey);
    await _storage.saveApiKey(apiKey);
    notifyListeners();
  }

  /// 加载历史消息
  Future<void> loadMessages({String sessionId = 'default'}) async {
    try {
      _messages = await _storage.getMessagesBySession(sessionId);
      notifyListeners();
    } catch (e) {
      _error = '加载消息失败: $e';
      notifyListeners();
    }
  }

  /// 发送消息（流式）
  Future<void> sendMessage(
    String content, {
    String? systemPrompt,
    String sessionId = 'default',
  }) async {
    if (_apiKey == null || _apiKey!.isEmpty) {
      _error = '请先配置 API Key';
      notifyListeners();
      return;
    }

    // 添加用户消息
    final userMessage = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sessionId: sessionId,
      role: 'user',
      content: content,
    );
    _messages.add(userMessage);
    await _storage.saveMessage(userMessage);
    notifyListeners();

    // 添加 AI 占位消息
    final aiMessageId =
        '${DateTime.now().millisecondsSinceEpoch}_ai';
    final aiMessage = ChatMessage(
      id: aiMessageId,
      sessionId: sessionId,
      role: 'assistant',
      content: '',
      isGenerating: true,
    );
    _messages.add(aiMessage);
    notifyListeners();

    _setLoading(true);

    try {
      // 构建历史消息，排除正在生成的AI消息和刚添加的用户消息
      //（用户消息会作为 userMessage 参数单独传入）
      final history = _messages
          .where((m) => !m.isGenerating)
          .toList();
      if (history.isNotEmpty && history.last.role == 'user') {
        history.removeLast();
      }

      final stream = _aiService.sendMessageStream(
        history,
        content,
        systemPrompt: systemPrompt,
      );

      await for (final chunk in stream) {
        aiMessage.content += chunk;
        notifyListeners();
      }

      aiMessage.isGenerating = false;
      await _storage.saveMessage(aiMessage);
      _error = null;
    } catch (e) {
      aiMessage.isGenerating = false;
      aiMessage.content = '抱歉，请求失败: $e';
      _error = 'AI 请求失败: $e';
      await _storage.saveMessage(aiMessage);
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  /// 清空消息
  Future<void> clearMessages({String sessionId = 'default'}) async {
    await _storage.clearSessionMessages(sessionId);
    _messages = [];
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}