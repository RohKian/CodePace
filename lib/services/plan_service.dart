import 'dart:convert';
import 'package:uuid/uuid.dart';
import '../models/daily_task.dart';
import '../models/learning_plan.dart';
import '../utils/constants.dart';
import 'ai_service.dart';
import 'storage_service.dart';

/// 学习计划服务
class PlanService {
  final AiService _aiService;
  final StorageService _storage;

  PlanService({
    AiService? aiService,
    StorageService? storage,
  })  : _aiService = aiService ?? AiService(),
        _storage = storage ?? StorageService();

  /// 生成并保存学习计划
  Future<LearningPlan> createPlan({
    required String techDirection,
    required String experienceLevel,
    required String learningGoal,
  }) async {
    // 加载并设置 API Key
    final apiKey = await _storage.getApiKey();
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('请先配置 API Key');
    }
    _aiService.setApiKey(apiKey);

    // 调用 AI 生成计划
    final planJson = await _aiService.generateLearningPlan(
      techDirection: techDirection,
      experienceLevel: experienceLevel,
      learningGoal: learningGoal,
    );

    // 解析 JSON
    final planData = _parsePlanJson(planJson);

    // 创建计划对象
    final planId = const Uuid().v4();
    final plan = LearningPlan(
      id: planId,
      techDirection: techDirection,
      experienceLevel: experienceLevel,
      learningGoal: learningGoal,
      totalWeeks: AppConstants.planWeeks,
      daysPerWeek: AppConstants.daysPerWeek,
      tasksPerDay: AppConstants.tasksPerDay,
      status: 'active',
      currentDayIndex: 0,
    );

    // 生成任务列表
    final tasks = <DailyTask>[];
    for (final weekData in planData) {
      final week = weekData['week'] as int;
      final days = weekData['days'] as List<dynamic>;

      for (final dayData in days) {
        final day = dayData['day'] as int;
        final taskList = dayData['tasks'] as List<dynamic>;

        for (var i = 0; i < taskList.length; i++) {
          final taskData = taskList[i] as Map<String, dynamic>;
          tasks.add(DailyTask(
            id: const Uuid().v4(),
            planId: planId,
            weekNumber: week,
            dayNumber: day,
            taskIndex: i + 1,
            title: taskData['title'] as String,
            description: taskData['description'] as String,
            estimatedMinutes: taskData['estimated_minutes'] as int,
            taskType: taskData['task_type'] as String,
          ));
        }
      }
    }

    plan.tasks = tasks;

    // 保存到数据库
    await _storage.savePlan(plan);

    return plan;
  }

  /// 解析 AI 返回的 JSON
  List<Map<String, dynamic>> _parsePlanJson(String jsonString) {
    // 尝试提取 JSON 代码块
    var content = jsonString.trim();

    // 移除 markdown 代码块标记
    if (content.startsWith('```json')) {
      content = content.substring(7);
    } else if (content.startsWith('```')) {
      content = content.substring(3);
    }
    if (content.endsWith('```')) {
      content = content.substring(0, content.length - 3);
    }

    content = content.trim();

    // 解析 JSON
    final List<dynamic> parsed = jsonDecode(content) as List<dynamic>;
    return parsed.cast<Map<String, dynamic>>();
  }

  /// 更新任务状态
  Future<void> updateTaskStatus(
    String taskId,
    String status, {
    DateTime? completedAt,
  }) async {
    await _storage.updateTaskStatus(taskId, status, completedAt: completedAt);
  }

  /// 获取当前计划
  Future<LearningPlan?> getCurrentPlan() async {
    return _storage.getCurrentPlan();
  }

  /// 推进到下一日
  Future<void> advanceDay(LearningPlan plan) async {
    final nextDay = plan.currentDayIndex + 1;
    if (nextDay < plan.totalDays) {
      plan.currentDayIndex = nextDay;
      await _storage.updatePlan(plan);
      await _storage.saveCurrentDayIndex(nextDay);
    } else {
      // 计划完成
      plan.status = 'completed';
      await _storage.updatePlan(plan);
    }
  }

  /// 删除计划
  Future<void> deletePlan(String planId) async {
    await _storage.deletePlan(planId);
  }
}