import 'package:flutter/foundation.dart';
import '../models/learning_plan.dart';
import '../services/plan_service.dart';
import '../services/storage_service.dart';

/// 学习计划状态管理
class PlanProvider extends ChangeNotifier {
  final PlanService _planService;
  final StorageService _storage;

  LearningPlan? _currentPlan;
  bool _isLoading = false;
  String? _error;

  PlanProvider({
    PlanService? planService,
    StorageService? storage,
  })  : _planService = planService ?? PlanService(),
        _storage = storage ?? StorageService();

  LearningPlan? get currentPlan => _currentPlan;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasPlan => _currentPlan != null;

  /// 加载当前计划
  Future<void> loadCurrentPlan() async {
    _setLoading(true);
    try {
      _currentPlan = await _planService.getCurrentPlan();
      _error = null;
    } catch (e) {
      _error = '加载计划失败: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// 创建新计划
  Future<void> createPlan({
    required String techDirection,
    required String experienceLevel,
    required String learningGoal,
  }) async {
    _setLoading(true);
    try {
      _currentPlan = await _planService.createPlan(
        techDirection: techDirection,
        experienceLevel: experienceLevel,
        learningGoal: learningGoal,
      );
      _error = null;
    } catch (e) {
      _error = '创建计划失败: $e';
    } finally {
      _setLoading(false);
    }
  }

  /// 更新任务状态
  Future<void> updateTaskStatus(String taskId, String status) async {
    if (_currentPlan == null) return;

    try {
      await _planService.updateTaskStatus(
        taskId,
        status,
        completedAt: status == 'completed' ? DateTime.now() : null,
      );

      // 更新本地状态
      final task = _currentPlan!.tasks.firstWhere((t) => t.id == taskId);
      task.status = status;
      if (status == 'completed') {
        task.completedAt = DateTime.now();
      }

      notifyListeners();
    } catch (e) {
      _error = '更新任务状态失败: $e';
      notifyListeners();
    }
  }

  /// 推进到下一日
  Future<void> advanceDay() async {
    if (_currentPlan == null) return;

    try {
      await _planService.advanceDay(_currentPlan!);
      notifyListeners();
    } catch (e) {
      _error = '推进日程失败: $e';
      notifyListeners();
    }
  }

  /// 删除计划
  Future<void> deletePlan() async {
    if (_currentPlan == null) return;

    try {
      await _planService.deletePlan(_currentPlan!.id);
      _currentPlan = null;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = '删除计划失败: $e';
      notifyListeners();
    }
  }

  /// 刷新计划
  Future<void> refresh() async {
    await loadCurrentPlan();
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