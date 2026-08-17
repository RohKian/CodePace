/// 应用常量配置
class AppConstants {
  AppConstants._();

  /// 应用名称
  static const String appName = 'CodePace';

  /// 应用标语
  static const String appSlogan = '编码节奏，让学习更有计划';

  /// 数据库名称
  static const String databaseName = 'codepace.db';

  /// 数据库版本
  static const int databaseVersion = 1;

  /// SharedPreferences 键
  static const String keyApiKey = 'deepseek_api_key';
  static const String keyUserProfile = 'user_profile';
  static const String keyCurrentPlan = 'current_plan';
  static const String keyCurrentDay = 'current_day_index';
  static const String keyChatHistory = 'chat_history';

  /// Kimi (Moonshot) API 配置
  static const String aiBaseUrl = 'https://api.moonshot.cn';
  static const String aiModel = 'moonshot-v1-8k';

  /// 学习计划配置
  static const int planWeeks = 4;
  static const int daysPerWeek = 5;
  static const int tasksPerDay = 2;

  /// 技术方向选项
  static const List<String> techDirections = [
    '前端开发',
    '后端开发',
    '移动开发',
    '人工智能',
    '数据科学',
    'DevOps',
    '全栈开发',
  ];

  /// 当前水平选项
  static const List<String> experienceLevels = [
    '完全零基础',
    '学过基础语法，没做过项目',
    '做过小项目，想系统提升',
    '有工作经验，想深入学习',
  ];

  /// 任务类型
  static const String taskTypeReading = '阅读';
  static const String taskTypeCoding = '编码';
  static const String taskTypeProject = '项目';
  static const String taskTypeReview = '复习';

  /// 任务状态
  static const String taskStatusPending = 'pending';
  static const String taskStatusCompleted = 'completed';
  static const String taskStatusSkipped = 'skipped';
  static const String taskStatusDifficult = 'difficult';
}