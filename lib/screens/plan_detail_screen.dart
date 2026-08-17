import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/daily_task.dart';
import '../models/learning_plan.dart';
import '../providers/plan_provider.dart';
import '../utils/theme.dart';
import 'task_detail_screen.dart';

/// 计划详情页面
class PlanDetailScreen extends StatelessWidget {
  const PlanDetailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('计划详情')),
      body: Consumer<PlanProvider>(
        builder: (context, provider, child) {
          if (!provider.hasPlan) {
            return const Center(child: Text('暂无计划'));
          }

          final plan = provider.currentPlan!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: plan.totalWeeks,
            itemBuilder: (context, weekIndex) {
              final week = weekIndex + 1;
              final weekTasks = plan.getTasksForWeek(week);
              final weekProgress = plan.getWeekProgress(week);

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: ExpansionTile(
                  title: Row(
                    children: [
                      Text('第 $week 周'),
                      const SizedBox(width: 12),
                      Expanded(
                        child: LinearProgressIndicator(
                          value: weekProgress,
                          backgroundColor: AppTheme.dividerColor,
                          valueColor: const AlwaysStoppedAnimation(
                              AppTheme.secondaryColor),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${(weekProgress * 100).toInt()}%',
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                  children: <Widget>[
                    for (int day = 1; day <= plan.daysPerWeek; day++)
                      _buildDayTile(context, plan, week, day, provider),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDayTile(
    BuildContext context,
    LearningPlan plan,
    int week,
    int day,
    PlanProvider provider,
  ) {
    final tasks = plan.getTasksForDay(week, day);
    final isCurrentDay = plan.currentDayIndex ==
        (week - 1) * plan.daysPerWeek + (day - 1);

    return Container(
      decoration: BoxDecoration(
        color: isCurrentDay ? AppTheme.primaryColor.withAlpha(13) : null,
        border: isCurrentDay
            ? const Border(
                left: BorderSide(color: AppTheme.primaryColor, width: 4),
              )
            : null,
      ),
      child: ListTile(
        title: Row(
          children: [
            Text(
              '第 $day 天',
              style: TextStyle(
                fontWeight: isCurrentDay ? FontWeight.bold : null,
                color: isCurrentDay ? AppTheme.primaryColor : null,
              ),
            ),
            if (isCurrentDay) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '今日',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: tasks.map((task) {
            final typeColor = Color(
                DailyTask.taskTypeColors[task.taskType] ?? 0xFF757575);
            return InkWell(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TaskDetailScreen(
                      task: task,
                      plan: plan,
                    ),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Icon(
                      task.isCompleted
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 16,
                      color: task.isCompleted
                          ? AppTheme.secondaryColor
                          : typeColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        task.title,
                        style: TextStyle(
                          decoration: task.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: task.isCompleted
                              ? AppTheme.textSecondaryColor
                              : null,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: AppTheme.textSecondaryColor,
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}