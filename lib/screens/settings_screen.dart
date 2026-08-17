import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/chat_provider.dart';
import '../providers/plan_provider.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import 'create_plan_screen.dart';

/// 设置页面
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _apiKeyController = TextEditingController();
  bool _obscureText = true;
  bool _hasKey = false;

  @override
  void initState() {
    super.initState();
    _loadApiKey();
  }

  Future<void> _loadApiKey() async {
    final provider = context.read<ChatProvider>();
    await provider.loadApiKey();
    setState(() {
      _hasKey = provider.hasApiKey;
    });
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // API Key 设置
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.key, color: AppTheme.primaryColor),
                      const SizedBox(width: 8),
                      Text(
                        'API Key',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '配置你的 API Key 以使用 AI 功能',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _apiKeyController,
                          decoration: InputDecoration(
                            hintText: _hasKey ? '已配置，输入新 Key 可覆盖' : '输入 API Key',
                          ),
                          obscureText: _obscureText,
                        ),
                      ),
                      IconButton(
                        icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility),
                        onPressed: () {
                          setState(() {
                            _obscureText = !_obscureText;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (_hasKey)
                    Row(
                      children: [
                        Icon(Icons.check_circle, size: 14, color: AppTheme.secondaryColor),
                        const SizedBox(width: 4),
                        Text(
                          'API Key 已配置',
                          style: TextStyle(fontSize: 12, color: AppTheme.secondaryColor),
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saveApiKey,
                      child: const Text('保存'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 学习计划管理
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.add, color: AppTheme.secondaryColor),
                  title: const Text('创建新计划'),
                  subtitle: const Text('开始一个新的学习计划'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const CreatePlanScreen()),
                  ),
                ),
                const Divider(height: 1),
                Consumer<PlanProvider>(
                  builder: (context, provider, child) {
                    if (!provider.hasPlan) {
                      return const SizedBox.shrink();
                    }
                    return ListTile(
                      leading: Icon(Icons.delete_outline,
                          color: AppTheme.errorColor),
                      title: const Text('删除当前计划'),
                      subtitle: const Text('清除所有学习数据和进度'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _showDeletePlanDialog,
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 关于
          Card(
            child: Column(
              children: [
                ListTile(
                  leading:
                      Icon(Icons.info_outline, color: AppTheme.primaryColor),
                  title: const Text('关于 CodePace'),
                  subtitle: const Text(AppConstants.appSlogan),
                ),
                const Divider(height: 1),
                const ListTile(
                  title: Text('版本'),
                  trailing: Text('1.0.0'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _saveApiKey() async {
    final key = _apiKeyController.text.trim();
    if (key.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入有效的 API Key')),
      );
      return;
    }

    await context.read<ChatProvider>().setApiKey(key);
    if (mounted) {
      setState(() {
        _hasKey = true;
        _apiKeyController.clear();
        _obscureText = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API Key 已保存')),
      );
    }
  }

  void _showDeletePlanDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除计划'),
        content: const Text(
          '确定要删除当前学习计划吗？所有学习进度将被清除，此操作不可恢复。',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            onPressed: () async {
              Navigator.pop(context);
              await context.read<PlanProvider>().deletePlan();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('计划已删除')),
                );
              }
            },
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}