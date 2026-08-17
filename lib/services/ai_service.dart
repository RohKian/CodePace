import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/chat_message.dart';
import '../utils/constants.dart';

/// DeepSeek AI 服务
class AiService {
  final Dio _dio;

  AiService({Dio? dio}) : _dio = dio ?? _createDio();

  static Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConstants.aiBaseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 120),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );
  }

  /// 设置 API Key
  void setApiKey(String apiKey) {
    _dio.options.headers['Authorization'] = 'Bearer $apiKey';
  }

  /// 发送聊天消息（非流式）
  Future<String> sendMessage(
    List<ChatMessage> history,
    String userMessage, {
    String? systemPrompt,
  }) async {
    final messages = <Map<String, String>>[];

    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      messages.add({
        'role': 'system',
        'content': systemPrompt,
      });
    }

    for (final msg in history) {
      messages.add({
        'role': msg.role,
        'content': msg.content,
      });
    }

    messages.add({
      'role': 'user',
      'content': userMessage,
    });

    final response = await _dio.post(
      '/v1/chat/completions',
      data: {
        'model': AppConstants.aiModel,
        'messages': messages,
        'temperature': 0.7,
        'max_tokens': 2048,
      },
    );

    if (response.statusCode == 200) {
      final data = response.data as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>;
      if (choices.isNotEmpty) {
        final message = choices[0]['message'] as Map<String, dynamic>;
        return message['content'] as String;
      }
    }

    throw Exception('AI 响应异常: ${response.statusCode}');
  }

  /// 发送聊天消息（流式 SSE）
  Stream<String> sendMessageStream(
    List<ChatMessage> history,
    String userMessage, {
    String? systemPrompt,
  }) async* {
    final messages = <Map<String, String>>[];

    if (systemPrompt != null && systemPrompt.isNotEmpty) {
      messages.add({
        'role': 'system',
        'content': systemPrompt,
      });
    }

    for (final msg in history) {
      messages.add({
        'role': msg.role,
        'content': msg.content,
      });
    }

    messages.add({
      'role': 'user',
      'content': userMessage,
    });

    final response = await _dio.post<ResponseBody>(
      '/v1/chat/completions',
      data: {
        'model': AppConstants.aiModel,
        'messages': messages,
        'temperature': 0.7,
        'max_tokens': 2048,
        'stream': true,
      },
      options: Options(
        responseType: ResponseType.stream,
      ),
    );

    if (response.statusCode != 200) {
      throw Exception('AI 响应异常: ${response.statusCode}');
    }

    final stream = response.data!.stream;
    await for (final bytes in stream) {
      final chunk = utf8.decode(bytes);
      final lines = chunk.split('\n');
      for (final line in lines) {
        if (line.startsWith('data: ')) {
          final data = line.substring(6);
          if (data == '[DONE]') continue;

          try {
            final jsonData = jsonDecode(data) as Map<String, dynamic>;
            final choices = jsonData['choices'] as List<dynamic>?;
            if (choices != null && choices.isNotEmpty) {
              final delta = choices[0]['delta'] as Map<String, dynamic>?;
              final content = delta?['content'] as String?;
              if (content != null && content.isNotEmpty) {
                yield content;
              }
            }
          } catch (_) {
            // 忽略解析错误
          }
        }
      }
    }
  }

  /// 生成学习计划
  Future<String> generateLearningPlan({
    required String techDirection,
    required String experienceLevel,
    required String learningGoal,
  }) async {
    final prompt = '''
你是一个编程学习规划专家。用户想学习 $techDirection，当前水平：$experienceLevel，目标：$learningGoal。

请生成一个为期 ${AppConstants.planWeeks} 周的学习计划，每周 ${AppConstants.daysPerWeek} 天，每天 ${AppConstants.tasksPerDay} 个任务。
每个任务包含：任务标题（15字以内）、任务描述（50字以内）、预计用时（分钟）、任务类型（阅读/编码/项目/复习）。

输出格式：严格的 JSON 数组，每周一个对象，格式如下：
[
  {
    "week": 1,
    "days": [
      {
        "day": 1,
        "tasks": [
          {"title": "...", "description": "...", "estimated_minutes": 30, "task_type": "阅读"}
        ]
      }
    ]
  }
]
''';

    final response = await _dio.post(
      '/v1/chat/completions',
      data: {
        'model': AppConstants.aiModel,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
        'temperature': 0.7,
        'max_tokens': 4096,
      },
    );

    if (response.statusCode == 200) {
      final data = response.data as Map<String, dynamic>;
      final choices = data['choices'] as List<dynamic>;
      if (choices.isNotEmpty) {
        final message = choices[0]['message'] as Map<String, dynamic>;
        return message['content'] as String;
      }
    }

    throw Exception('生成计划失败: ${response.statusCode}');
  }

  /// 构建上下文感知的系统提示词
  static String buildContextPrompt({
    required String techDirection,
    required int week,
    required int day,
    required List<String> todayTasks,
  }) {
    return '''
用户正在学习 $techDirection，当前阶段：第$week周第$day天。
今日学习任务：${todayTasks.join('、')}。

你是编程学习助手，请基于以上背景回答用户问题。如果问题超出当前学习阶段很多，请温和地建议先专注当前内容。回答要简洁实用，避免冗长。
''';
  }
}