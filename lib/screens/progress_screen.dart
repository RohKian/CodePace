import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/plan_provider.dart';
import '../utils/theme.dart';

/// 学习进度页面
class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('学习进度')),
      body: Consumer<PlanProvider>(
        builder: (context, provider, child) {
          if (!provider.hasPlan) {
            return const Center(child: Text('暂无学习计划'));
          }

          final plan = provider.currentPlan!;
          final totalTasks = plan.totalTasks;
          final completedTasks = plan.completedTasks;
          final overallProgress = plan.overallProgress;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 总体统计卡片
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Text(
                          '总体进度',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: 150,
                          height: 150,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircularProgressIndicator(
                                value: overallProgress,
                                strokeWidth: 12,
                                backgroundColor: AppTheme.dividerColor,
                                valueColor: const AlwaysStoppedAnimation(
                                  AppTheme.primaryColor,
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${(overallProgress * 100).toInt()}%',
                                    style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '$completedTasks / $totalTasks 任务',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppTheme.textSecondaryColor,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 周进度
                Text(
                  '每周进度',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                ...List.generate(plan.totalWeeks, (index) {
                  final week = index + 1;
                  final progress = plan.getWeekProgress(week);
                  final weekTasks = plan.getTasksForWeek(week);
                  final completed =
                      weekTasks.where((t) => t.isCompleted).length;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text('第 $week 周'),
                              Text(
                                '$completed / ${weekTasks.length} 任务',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.textSecondaryColor,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          LinearProgressIndicator(
                            value: progress,
                            backgroundColor: AppTheme.dividerColor,
                            valueColor: AlwaysStoppedAnimation(
                              progress >= 1.0
                                  ? AppTheme.secondaryColor
                                  : AppTheme.primaryColor,
                            ),
                            minHeight: 8,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          const SizedBox(height: 4),
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              '${(progress * 100).toInt()}%',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppTheme.textSecondaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 20),

                // 学习统计
                Text(
                  '学习统计',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _buildStatCard(
                  context,
                  '已完成任务',
                  '$completedTasks 个',
                  Icons.check_circle,
                  AppTheme.secondaryColor,
                ),
                _buildStatCard(
                  context,
                  '剩余任务',
                  '${totalTasks - completedTasks} 个',
                  Icons.pending_actions,
                  AppTheme.accentColor,
                ),
                _buildStatCard(
                  context,
                  '学习天数',
                  '${plan.currentDayIndex + 1} / ${plan.totalDays} 天',
                  Icons.calendar_today,
                  AppTheme.primaryColor,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withAlpha(26),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        trailing: Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}