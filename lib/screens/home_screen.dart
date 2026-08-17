import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/daily_task.dart';
import '../providers/plan_provider.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import 'create_plan_screen.dart';
import 'plan_detail_screen.dart';
import 'chat_screen.dart';
import 'progress_screen.dart';
import 'settings_screen.dart';

/// 主页：今日任务 + 快捷入口
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: Consumer<PlanProvider>(
        builder: (context, planProvider, child) {
          if (planProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!planProvider.hasPlan) {
            return _buildNoPlanView(context);
          }

          return _buildTodayTasksView(context, planProvider);
        },
      ),
      floatingActionButton: Consumer<PlanProvider>(
        builder: (context, planProvider, _) {
          if (!planProvider.hasPlan) return const SizedBox.shrink();
          return FloatingActionButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ChatScreen()),
            ),
            child: const Icon(Icons.smart_toy),
          );
        },
      ),
    );
  }

  /// 无计划时的视图
  Widget _buildNoPlanView(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 80,
              color: Theme.of(context).colorScheme.primary.withAlpha(128),
            ),
            const SizedBox(height: 24),
            Text(
              '还没有学习计划',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '创建一个个性化学习计划，开始你的编程之旅',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondaryColor,
                  ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => const CreatePlanScreen()),
              ),
              icon: const Icon(Icons.add),
              label: const Text('创建学习计划'),
            ),
          ],
        ),
      ),
    );
  }

  /// 今日任务视图
  Widget _buildTodayTasksView(BuildContext context, PlanProvider provider) {
    final plan = provider.currentPlan!;
    final currentTasks = plan.currentDayTasks;
    final week = (plan.currentDayIndex ~/ plan.daysPerWeek) + 1;
    final day = (plan.currentDayIndex % plan.daysPerWeek) + 1;
    final completedCount =
        currentTasks.where((t) => t.isCompleted).length;
    final allCompleted = completedCount == currentTasks.length;

    return RefreshIndicator(
      onRefresh: provider.refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 进度卡片
            _buildProgressCard(context, plan, week, day, completedCount,
                currentTasks.length),
            const SizedBox(height: 20),

            // 今日任务标题
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '今日任务',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                TextButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const PlanDetailScreen()),
                  ),
                  icon: const Icon(Icons.visibility, size: 18),
                  label: const Text('查看全部'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // 任务列表
            if (currentTasks.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('今日暂无任务')),
                ),
              )
            else
              ...currentTasks.map((task) => _buildTaskCard(
                    context,
                    task,
                    provider,
                  )),

            const SizedBox(height: 20),

            // 导航按钮
            _buildNavigationGrid(context),

            // 如果全部完成，显示进入下一天按钮
            if (allCompleted && currentTasks.isNotEmpty) ...[
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showAdvanceDayDialog(context, provider),
                  icon: const Icon(Icons.arrow_forward),
                  label: const Text('进入下一天'),
                ),
              ),
            ],

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  /// 进度卡片
  Widget _buildProgressCard(
    BuildContext context,
    dynamic plan,
    int week,
    int day,
    int completed,
    int total,
  ) {
    final progress = total > 0 ? completed / total : 0.0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.techDirection,
                      style:
                          Theme.of(context).textTheme.titleLarge?.copyWith(
                                color: AppTheme.primaryColor,
                              ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '第 $week 周 · 第 $day 天',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 60,
                      height: 60,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 6,
                        backgroundColor: AppTheme.dividerColor,
                        valueColor: const AlwaysStoppedAnimation(
                            AppTheme.secondaryColor),
                      ),
                    ),
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: plan.overallProgress,
              backgroundColor: AppTheme.dividerColor,
              valueColor:
                  const AlwaysStoppedAnimation(AppTheme.primaryColor),
            ),
            const SizedBox(height: 4),
            Text(
              '整体进度: ${(plan.overallProgress * 100).toInt()}%',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  /// 任务卡片
  Widget _buildTaskCard(
    BuildContext context,
    dynamic task,
    PlanProvider provider,
  ) {
    final isCompleted = task.isCompleted;
    final typeColor = Color(
        DailyTask.taskTypeColors[task.taskType] ?? 0xFF757575);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: typeColor.withAlpha(26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              task.taskType.substring(0, 1),
              style: TextStyle(
                color: typeColor,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            decoration: isCompleted ? TextDecoration.lineThrough : null,
            color: isCompleted ? AppTheme.textSecondaryColor : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              task.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.timer, size: 14, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(
                  '${task.estimatedMinutes} 分钟',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
        trailing: Checkbox(
          value: isCompleted,
          onChanged: (value) {
            if (value != null) {
              provider.updateTaskStatus(
                task.id,
                value ? 'completed' : 'pending',
              );
            }
          },
        ),
      ),
    );
  }

  /// 导航网格
  Widget _buildNavigationGrid(BuildContext context) {
    final items = [
      _NavItem('计划详情', Icons.calendar_month, Colors.blue, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const PlanDetailScreen()),
        );
      }),
      _NavItem('学习进度', Icons.trending_up, Colors.green, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProgressScreen()),
        );
      }),
      _NavItem('AI 问答', Icons.smart_toy, Colors.orange, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ChatScreen()),
        );
      }),
      _NavItem('设置', Icons.settings, Colors.grey, () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SettingsScreen()),
        );
      }),
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 4,
      children: items
          .map((item) => _buildNavItem(context, item))
          .toList(),
    );
  }

  Widget _buildNavItem(BuildContext context, _NavItem item) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: item.color.withAlpha(26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: item.color),
          ),
          const SizedBox(height: 8),
          Text(
            item.label,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  /// 进入下一天确认对话框
  void _showAdvanceDayDialog(BuildContext context, PlanProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('进入下一天'),
        content: const Text('确认今日任务已完成，进入下一天的学习吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              provider.advanceDay();
            },
            child: const Text('确认'),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  _NavItem(this.label, this.icon, this.color, this.onTap);
}