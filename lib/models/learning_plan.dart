import 'daily_task.dart';

/// 学习计划模型
class LearningPlan {
  /// 计划ID
  final String id;

  /// 技术方向
  final String techDirection;

  /// 当前水平
  final String experienceLevel;

  /// 学习目标
  final String learningGoal;

  /// 计划总周数
  final int totalWeeks;

  /// 每周天数
  final int daysPerWeek;

  /// 每日任务数
  final int tasksPerDay;

  /// 计划状态: active/completed/paused
  String status;

  /// 当前天数索引 (从0开始，0=第1周第1天)
  int currentDayIndex;

  /// 创建时间
  final DateTime createdAt;

  /// 任务列表
  List<DailyTask> tasks;

  LearningPlan({
    required this.id,
    required this.techDirection,
    required this.experienceLevel,
    required this.learningGoal,
    this.totalWeeks = 4,
    this.daysPerWeek = 5,
    this.tasksPerDay = 2,
    this.status = 'active',
    this.currentDayIndex = 0,
    DateTime? createdAt,
    this.tasks = const [],
  }) : createdAt = createdAt ?? DateTime.now();

  /// 从数据库Map创建
  factory LearningPlan.fromMap(Map<String, dynamic> map) {
    return LearningPlan(
      id: map['id'] as String,
      techDirection: map['tech_direction'] as String,
      experienceLevel: map['experience_level'] as String,
      learningGoal: map['learning_goal'] as String,
      totalWeeks: map['total_weeks'] as int,
      daysPerWeek: map['days_per_week'] as int,
      tasksPerDay: map['tasks_per_day'] as int,
      status: map['status'] as String,
      currentDayIndex: map['current_day_index'] as int,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// 转换为数据库Map（不含任务列表）
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tech_direction': techDirection,
      'experience_level': experienceLevel,
      'learning_goal': learningGoal,
      'total_weeks': totalWeeks,
      'days_per_week': daysPerWeek,
      'tasks_per_day': tasksPerDay,
      'status': status,
      'current_day_index': currentDayIndex,
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// 复制并修改
  LearningPlan copyWith({
    String? status,
    int? currentDayIndex,
    List<DailyTask>? tasks,
  }) {
    return LearningPlan(
      id: id,
      techDirection: techDirection,
      experienceLevel: experienceLevel,
      learningGoal: learningGoal,
      totalWeeks: totalWeeks,
      daysPerWeek: daysPerWeek,
      tasksPerDay: tasksPerDay,
      status: status ?? this.status,
      currentDayIndex: currentDayIndex ?? this.currentDayIndex,
      createdAt: createdAt,
      tasks: tasks ?? this.tasks,
    );
  }

  /// 总天数
  int get totalDays => totalWeeks * daysPerWeek;

  /// 总任务数
  int get totalTasks => tasks.length;

  /// 已完成任务数
  int get completedTasks => tasks.where((t) => t.isCompleted).length;

  /// 整体完成百分比
  double get overallProgress =>
      totalTasks > 0 ? completedTasks / totalTasks : 0.0;

  /// 获取指定天的任务
  List<DailyTask> getTasksForDay(int week, int day) {
    return tasks
        .where((t) => t.weekNumber == week && t.dayNumber == day)
        .toList()
      ..sort((a, b) => a.taskIndex.compareTo(b.taskIndex));
  }

  /// 获取当前天的任务
  List<DailyTask> get currentDayTasks {
    final week = (currentDayIndex ~/ daysPerWeek) + 1;
    final day = (currentDayIndex % daysPerWeek) + 1;
    return getTasksForDay(week, day);
  }

  /// 获取指定周的任务
  List<DailyTask> getTasksForWeek(int week) {
    return tasks.where((t) => t.weekNumber == week).toList();
  }

  /// 获取周完成进度
  double getWeekProgress(int week) {
    final weekTasks = getTasksForWeek(week);
    if (weekTasks.isEmpty) return 0.0;
    final completed = weekTasks.where((t) => t.isCompleted).length;
    return completed / weekTasks.length;
  }
}