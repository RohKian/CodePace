import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/daily_task.dart';
import '../models/learning_plan.dart';
import '../providers/chat_provider.dart';
import '../providers/plan_provider.dart';
import '../services/ai_service.dart';
import '../utils/theme.dart';
import 'chat_screen.dart';

/// 任务详情页面
class TaskDetailScreen extends StatelessWidget {
  final DailyTask task;
  final LearningPlan plan;

  const TaskDetailScreen({
    super.key,
    required this.task,
    required this.plan,
  });

  @override
  Widget build(BuildContext context) {
    final typeColor = Color(
        DailyTask.taskTypeColors[task.taskType] ?? 0xFF757575);

    return Scaffold(
      appBar: AppBar(
        title: Text(task.title),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 任务信息卡片
            _buildTaskInfoCard(typeColor),
            const SizedBox(height: 20),

            // 学习资源推荐
            _buildSectionTitle('推荐学习资源'),
            const SizedBox(height: 12),
            _buildResourceList(),
            const SizedBox(height: 24),

            // 操作按钮
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskInfoCard(Color typeColor) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: typeColor.withAlpha(26),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    task.taskType,
                    style: TextStyle(
                      color: typeColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Spacer(),
                Icon(Icons.timer_outlined,
                    color: AppTheme.textSecondaryColor, size: 16),
                const SizedBox(width: 4),
                Text(
                  '${task.estimatedMinutes} 分钟',
                  style: const TextStyle(
                    color: AppTheme.textSecondaryColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              task.description,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '第 ${task.weekNumber} 周 · 第 ${task.dayNumber} 天 · 任务 ${task.taskIndex}',
              style: const TextStyle(
                color: AppTheme.textSecondaryColor,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  /// 根据技术方向和任务标题生成推荐资源
  Widget _buildResourceList() {
    final resources = _getRecommendedResources();

    return Builder(
      builder: (context) {
        return Column(
          children: resources.map((res) {
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(res['icon'] as IconData, color: AppTheme.primaryColor),
                title: Text(res['title'] as String),
                subtitle: Text(res['desc'] as String),
                trailing: const Icon(Icons.open_in_new, size: 16),
                onTap: () => _openUrl(context, res['url'] as String),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  List<Map<String, dynamic>> _getRecommendedResources() {
    final direction = plan.techDirection;
    final title = task.title.toLowerCase();

    // 基础通用资源
    final resources = <Map<String, dynamic>>[
      {
        'title': '官方技术文档',
        'desc': '最权威的技术参考文档',
        'icon': Icons.description_outlined,
        'url': _getOfficialDocsUrl(direction),
      },
      {
        'title': '菜鸟教程 - $direction',
        'desc': '中文入门教程，适合初学者',
        'icon': Icons.school_outlined,
        'url': 'https://www.runoob.com/${_getRunoobKeyword(direction)}',
      },
      {
        'title': 'B站相关视频教程',
        'desc': '搜索"$direction ${task.title}"相关视频',
        'icon': Icons.play_circle_outline,
        'url':
            'https://search.bilibili.com/all?keyword=${Uri.encodeComponent('$direction ${task.title} 教程')}',
      },
    ];

    // 根据任务类型添加特定资源
    if (task.taskType == '编码' || title.contains('语法') || title.contains('基础')) {
      resources.add({
        'title': '编程练习题',
        'desc': '通过实战练习巩固知识点',
        'icon': Icons.code_outlined,
        'url': _getPracticeUrl(direction),
      });
    }

    if (title.contains('ui') ||
        title.contains('界面') ||
        title.contains('布局') ||
        title.contains('组件')) {
      resources.add({
        'title': 'UI 组件库文档',
        'desc': '学习常用 UI 组件的使用方法',
        'icon': Icons.widgets_outlined,
        'url': _getUiDocsUrl(direction),
      });
    }

    if (title.contains('api') ||
        title.contains('网络') ||
        title.contains('请求') ||
        title.contains('http')) {
      resources.add({
        'title': 'API 设计最佳实践',
        'desc': '学习 RESTful API 设计规范',
        'icon': Icons.api_outlined,
        'url': 'https://restfulapi.net/',
      });
    }

    return resources;
  }

  String _getOfficialDocsUrl(String direction) {
    return switch (direction) {
      '前端开发' => 'https://developer.mozilla.org/zh-CN/',
      '后端开发' => 'https://docs.python.org/zh-cn/3/',
      '移动开发' => 'https://flutter.dev/docs',
      '人工智能' => 'https://pytorch.org/docs/',
      '数据科学' => 'https://pandas.pydata.org/docs/',
      'DevOps' => 'https://docs.docker.com/',
      '全栈开发' => 'https://developer.mozilla.org/zh-CN/',
      _ => 'https://developer.mozilla.org/zh-CN/',
    };
  }

  String _getRunoobKeyword(String direction) {
    return switch (direction) {
      '前端开发' => 'html',
      '后端开发' => 'python',
      '移动开发' => 'dart',
      '人工智能' => 'python3',
      '数据科学' => 'python3',
      'DevOps' => 'linux',
      '全栈开发' => 'html',
      _ => 'html',
    };
  }

  String _getPracticeUrl(String direction) {
    return switch (direction) {
      '前端开发' => 'https://leetcode.cn/problemset/all/',
      '后端开发' => 'https://leetcode.cn/problemset/all/',
      '移动开发' => 'https://flutter.github.io/samples/',
      '人工智能' => 'https://www.kaggle.com/learn',
      '数据科学' => 'https://www.kaggle.com/learn',
      'DevOps' => 'https://labs.play-with-docker.com/',
      '全栈开发' => 'https://leetcode.cn/problemset/all/',
      _ => 'https://leetcode.cn/problemset/all/',
    };
  }

  String _getUiDocsUrl(String direction) {
    return switch (direction) {
      '前端开发' => 'https://ant.design/components/overview-cn/',
      '移动开发' => 'https://flutter.github.io/samples/',
      _ => 'https://flutter.github.io/samples/',
    };
  }

  Future<void> _openUrl(BuildContext context, String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('无法打开链接: $url')),
        );
      }
    }
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _askAiForHelp(context),
            icon: const Icon(Icons.smart_toy),
            label: const Text('向AI求助'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _markAsCompleted(context),
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('标记完成'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.secondaryColor,
              side: const BorderSide(color: AppTheme.secondaryColor),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  void _askAiForHelp(BuildContext context) {
    final chatProvider = context.read<ChatProvider>();

    // 构建上下文提示词
    final week = (plan.currentDayIndex ~/ plan.daysPerWeek) + 1;
    final day = (plan.currentDayIndex % plan.daysPerWeek) + 1;
    final systemPrompt = AiService.buildContextPrompt(
      techDirection: plan.techDirection,
      week: week,
      day: day,
      todayTasks: plan.currentDayTasks.map((t) => t.title).toList(),
    );

    // 发送求助消息
    final question = '我在做"${task.title}"这个任务，遇到了困难。'
        '任务描述是：${task.description}。'
        '请帮我详细讲解一下这个知识点，并给出一些学习建议。';

    chatProvider.sendMessage(question, systemPrompt: systemPrompt);

    // 跳转到 AI 问答页面
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ChatScreen()),
    );
  }

  void _markAsCompleted(BuildContext context) async {
    await context.read<PlanProvider>().updateTaskStatus(
          task.id,
          'completed',
        );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('任务已标记为完成')),
      );
      Navigator.pop(context);
    }
  }
}