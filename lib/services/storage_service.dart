import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/chat_message.dart';
import '../models/daily_task.dart';
import '../models/learning_plan.dart';
import '../models/user_profile.dart';
import '../utils/constants.dart';

/// 本地存储服务
/// Web 平台使用内存存储，移动端使用 SQLite
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  Database? _database;
  SharedPreferences? _prefs;

  // Web 平台内存存储
  final Map<String, List<Map<String, dynamic>>> _memoryDb = {};
  final Map<String, Map<String, dynamic>> _memoryPlans = {};

  /// 初始化
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    if (!kIsWeb) {
      _database = await _initDatabase();
    } else {
      // Web 平台：初始化内存数据库
      _memoryDb['learning_plans'] = [];
      _memoryDb['daily_tasks'] = [];
      _memoryDb['chat_messages'] = [];
    }
  }

  /// 初始化数据库
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.databaseName);

    return openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
    );
  }

  /// 创建表
  Future<void> _onCreate(Database db, int version) async {
    // 学习计划表
    await db.execute('''
      CREATE TABLE learning_plans (
        id TEXT PRIMARY KEY,
        tech_direction TEXT NOT NULL,
        experience_level TEXT NOT NULL,
        learning_goal TEXT NOT NULL,
        total_weeks INTEGER NOT NULL,
        days_per_week INTEGER NOT NULL,
        tasks_per_day INTEGER NOT NULL,
        status TEXT NOT NULL,
        current_day_index INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // 每日任务表
    await db.execute('''
      CREATE TABLE daily_tasks (
        id TEXT PRIMARY KEY,
        plan_id TEXT NOT NULL,
        week_number INTEGER NOT NULL,
        day_number INTEGER NOT NULL,
        task_index INTEGER NOT NULL,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        estimated_minutes INTEGER NOT NULL,
        task_type TEXT NOT NULL,
        status TEXT NOT NULL,
        completed_at TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (plan_id) REFERENCES learning_plans (id)
      )
    ''');

    // 聊天消息表
    await db.execute('''
      CREATE TABLE chat_messages (
        id TEXT PRIMARY KEY,
        session_id TEXT NOT NULL,
        role TEXT NOT NULL,
        content TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        is_generating INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  // ========== 学习计划操作 ==========

  /// 保存学习计划
  Future<void> savePlan(LearningPlan plan) async {
    if (kIsWeb) {
      // Web：内存存储
      _memoryPlans[plan.id] = plan.toMap();
      for (final task in plan.tasks) {
        final taskList = _memoryDb['daily_tasks']!;
        final index = taskList.indexWhere((t) => t['id'] == task.id);
        if (index >= 0) {
          taskList[index] = task.toMap();
        } else {
          taskList.add(task.toMap());
        }
      }
      return;
    }

    final db = _database!;
    await db.insert(
      'learning_plans',
      plan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );

    // 保存任务列表
    for (final task in plan.tasks) {
      await db.insert(
        'daily_tasks',
        task.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
  }

  /// 获取当前计划
  Future<LearningPlan?> getCurrentPlan() async {
    if (kIsWeb) {
      // Web：内存存储
      final activePlan = _memoryPlans.values
          .cast<Map<String, dynamic>>()
          .where((p) => p['status'] == 'active')
          .firstOrNull;
      if (activePlan == null) return null;

      final plan = LearningPlan.fromMap(activePlan);
      plan.tasks = await getTasksByPlanId(plan.id);
      return plan;
    }

    final db = _database!;
    final plans = await db.query(
      'learning_plans',
      where: 'status = ?',
      whereArgs: ['active'],
      limit: 1,
    );

    if (plans.isEmpty) return null;

    final plan = LearningPlan.fromMap(plans.first);
    plan.tasks = await getTasksByPlanId(plan.id);
    return plan;
  }

  /// 更新计划
  Future<void> updatePlan(LearningPlan plan) async {
    if (kIsWeb) {
      _memoryPlans[plan.id] = plan.toMap();
      return;
    }

    final db = _database!;
    await db.update(
      'learning_plans',
      plan.toMap(),
      where: 'id = ?',
      whereArgs: [plan.id],
    );
  }

  /// 删除计划
  Future<void> deletePlan(String planId) async {
    if (kIsWeb) {
      _memoryPlans.remove(planId);
      _memoryDb['daily_tasks']!.removeWhere((t) => t['plan_id'] == planId);
      return;
    }

    final db = _database!;
    await db.delete(
      'learning_plans',
      where: 'id = ?',
      whereArgs: [planId],
    );
    await db.delete(
      'daily_tasks',
      where: 'plan_id = ?',
      whereArgs: [planId],
    );
  }

  // ========== 任务操作 ==========

  /// 获取计划的所有任务
  Future<List<DailyTask>> getTasksByPlanId(String planId) async {
    if (kIsWeb) {
      final tasks = _memoryDb['daily_tasks']!
          .where((t) => t['plan_id'] == planId)
          .toList();
      tasks.sort((a, b) {
        final cmp = (a['week_number'] as int).compareTo(b['week_number'] as int);
        if (cmp != 0) return cmp;
        final cmp2 = (a['day_number'] as int).compareTo(b['day_number'] as int);
        if (cmp2 != 0) return cmp2;
        return (a['task_index'] as int).compareTo(b['task_index'] as int);
      });
      return tasks.map((m) => DailyTask.fromMap(m)).toList();
    }

    final db = _database!;
    final maps = await db.query(
      'daily_tasks',
      where: 'plan_id = ?',
      whereArgs: [planId],
      orderBy: 'week_number, day_number, task_index',
    );
    return maps.map((m) => DailyTask.fromMap(m)).toList();
  }

  /// 更新任务状态
  Future<void> updateTaskStatus(
    String taskId,
    String status, {
    DateTime? completedAt,
  }) async {
    if (kIsWeb) {
      final tasks = _memoryDb['daily_tasks']!;
      final index = tasks.indexWhere((t) => t['id'] == taskId);
      if (index >= 0) {
        tasks[index]['status'] = status;
        if (completedAt != null) {
          tasks[index]['completed_at'] = completedAt.toIso8601String();
        }
      }
      return;
    }

    final db = _database!;
    final updates = <String, dynamic>{'status': status};
    if (completedAt != null) {
      updates['completed_at'] = completedAt.toIso8601String();
    }
    await db.update(
      'daily_tasks',
      updates,
      where: 'id = ?',
      whereArgs: [taskId],
    );
  }

  // ========== 聊天消息操作 ==========

  /// 保存消息
  Future<void> saveMessage(ChatMessage message) async {
    if (kIsWeb) {
      final messages = _memoryDb['chat_messages']!;
      final index = messages.indexWhere((m) => m['id'] == message.id);
      if (index >= 0) {
        messages[index] = message.toMap();
      } else {
        messages.add(message.toMap());
      }
      return;
    }

    final db = _database!;
    await db.insert(
      'chat_messages',
      message.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// 获取会话消息
  Future<List<ChatMessage>> getMessagesBySession(String sessionId,
      {int limit = 50}) async {
    if (kIsWeb) {
      final messages = _memoryDb['chat_messages']!
          .where((m) => m['session_id'] == sessionId)
          .toList();
      messages.sort((a, b) => (a['timestamp'] as String).compareTo(b['timestamp'] as String));
      if (messages.length > limit) {
        messages.removeRange(0, messages.length - limit);
      }
      return messages.map((m) => ChatMessage.fromMap(m)).toList();
    }

    final db = _database!;
    final maps = await db.query(
      'chat_messages',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'timestamp DESC',
      limit: limit,
    );
    return maps.map((m) => ChatMessage.fromMap(m)).toList().reversed.toList();
  }

  /// 删除会话消息
  Future<void> clearSessionMessages(String sessionId) async {
    if (kIsWeb) {
      _memoryDb['chat_messages']!.removeWhere((m) => m['session_id'] == sessionId);
      return;
    }

    final db = _database!;
    await db.delete(
      'chat_messages',
      where: 'session_id = ?',
      whereArgs: [sessionId],
    );
  }

  // ========== SharedPreferences 操作 ==========

  /// 保存用户配置
  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = _prefs!;
    final json = jsonEncode(profile.toMap());
    await prefs.setString(AppConstants.keyUserProfile, json);
  }

  /// 获取用户配置
  Future<UserProfile?> getUserProfile() async {
    final prefs = _prefs!;
    final json = prefs.getString(AppConstants.keyUserProfile);
    if (json == null) return null;
    return UserProfile.fromMap(jsonDecode(json));
  }

  /// 保存 API Key
  Future<void> saveApiKey(String apiKey) async {
    final prefs = _prefs!;
    await prefs.setString(AppConstants.keyApiKey, apiKey);
  }

  /// 获取 API Key
  Future<String?> getApiKey() async {
    final prefs = _prefs!;
    return prefs.getString(AppConstants.keyApiKey);
  }

  /// 保存当前天数索引
  Future<void> saveCurrentDayIndex(int index) async {
    final prefs = _prefs!;
    await prefs.setInt(AppConstants.keyCurrentDay, index);
  }

  /// 获取当前天数索引
  Future<int> getCurrentDayIndex() async {
    final prefs = _prefs!;
    return prefs.getInt(AppConstants.keyCurrentDay) ?? 0;
  }

  /// 清除所有数据
  Future<void> clearAll() async {
    if (kIsWeb) {
      _memoryDb['learning_plans']!.clear();
      _memoryDb['daily_tasks']!.clear();
      _memoryDb['chat_messages']!.clear();
      _memoryPlans.clear();
      await _prefs!.clear();
      return;
    }

    final db = _database!;
    await db.delete('learning_plans');
    await db.delete('daily_tasks');
    await db.delete('chat_messages');
    await _prefs!.clear();
  }
}