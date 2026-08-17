/// 每日任务模型
class DailyTask {
  /// 任务ID
  final String id;

  /// 所属计划ID
  final String planId;

  /// 第几周 (1-4)
  final int weekNumber;

  /// 第几天 (1-5)
  final int dayNumber;

  /// 任务序号 (1-2)
  final int taskIndex;

  /// 任务标题
  final String title;

  /// 任务描述
  final String description;

  /// 预计用时(分钟)
  final int estimatedMinutes;

  /// 任务类型: 阅读/编码/项目/复习
  final String taskType;

  /// 任务状态: pending/completed/skipped/difficult
  String status;

  /// 完成时间
  DateTime? completedAt;

  /// 创建时间
  final DateTime createdAt;

  DailyTask({
    required this.id,
    required this.planId,
    required this.weekNumber,
    required this.dayNumber,
    required this.taskIndex,
    required this.title,
    required this.description,
    required this.estimatedMinutes,
    required this.taskType,
    this.status = 'pending',
    this.completedAt,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  /// 从数据库Map创建
  factory DailyTask.fromMap(Map<String, dynamic> map) {
    return DailyTask(
      id: map['id'] as String,
      planId: map['plan_id'] as String,
      weekNumber: map['week_number'] as int,
      dayNumber: map['day_number'] as int,
      taskIndex: map['task_index'] as int,
      title: map['title'] as String,
      description: map['description'] as String,
      estimatedMinutes: map['estimated_minutes'] as int,
      taskType: map['task_type'] as String,
      status: map['status'] as String,
      completedAt: map['completed_at'] != null
          ? DateTime.parse(map['completed_at'] as String)
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  /// 转换为数据库Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'plan_id': planId,
      'week_number': weekNumber,
      'day_number': dayNumber,
      'task_index': taskIndex,
      'title': title,
      'description': description,
      'estimated_minutes': estimatedMinutes,
      'task_type': taskType,
      'status': status,
      'completed_at': completedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  /// 复制并修改
  DailyTask copyWith({
    String? status,
    DateTime? completedAt,
  }) {
    return DailyTask(
      id: id,
      planId: planId,
      weekNumber: weekNumber,
      dayNumber: dayNumber,
      taskIndex: taskIndex,
      title: title,
      description: description,
      estimatedMinutes: estimatedMinutes,
      taskType: taskType,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
      createdAt: createdAt,
    );
  }

  /// 是否已完成
  bool get isCompleted => status == 'completed';

  /// 是否被跳过
  bool get isSkipped => status == 'skipped';

  /// 是否标记困难
  bool get isDifficult => status == 'difficult';

  /// 任务类型颜色
  static Map<String, int> get taskTypeColors => {
        '阅读': 0xFF2196F3,
        '编码': 0xFF4CAF50,
        '项目': 0xFFFF9800,
        '复习': 0xFF9C27B0,
      };
}