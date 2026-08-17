import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/plan_provider.dart';
import '../utils/constants.dart';
import '../utils/theme.dart';
import 'home_screen.dart';

/// 创建学习计划页面
class CreatePlanScreen extends StatefulWidget {
  const CreatePlanScreen({super.key});

  @override
  State<CreatePlanScreen> createState() => _CreatePlanScreenState();
}

class _CreatePlanScreenState extends State<CreatePlanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _goalController = TextEditingController();

  String? _selectedDirection;
  String? _selectedLevel;

  @override
  void dispose() {
    _goalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('创建学习计划')),
      body: Consumer<PlanProvider>(
        builder: (context, provider, child) {
          return Stack(
            children: [
              _buildForm(context),
              if (provider.isLoading)
                Container(
                  color: Colors.black.withAlpha(128),
                  child: const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text(
                          'AI 正在生成学习计划...',
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '让我们为你定制学习计划',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '回答几个问题，AI 将为你生成 4 周的学习计划',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppTheme.textSecondaryColor,
                  ),
            ),
            const SizedBox(height: 32),

            // 技术方向
            Text(
              '你想学习什么方向？',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: AppConstants.techDirections.map((direction) {
                final isSelected = _selectedDirection == direction;
                return ChoiceChip(
                  label: Text(direction),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _selectedDirection = selected ? direction : null;
                    });
                  },
                  selectedColor: AppTheme.primaryColor,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textPrimaryColor,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // 当前水平
            Text(
              '你目前的水平？',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Column(
              children: AppConstants.experienceLevels.map((level) {
                return RadioListTile<String>(
                  title: Text(level),
                  value: level,
                  groupValue: _selectedLevel,
                  onChanged: (value) {
                    setState(() {
                      _selectedLevel = value;
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // 学习目标
            Text(
              '你的学习目标？',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _goalController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: '例如：3个月后能独立开发一个完整的网站...',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '请输入学习目标';
                }
                return null;
              },
            ),
            const SizedBox(height: 32),

            // 提交按钮
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _submit,
                icon: const Icon(Icons.auto_awesome),
                label: const Text('生成学习计划'),
              ),
            ),
            const SizedBox(height: 16),

            // 提示信息
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.accentColor.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: AppTheme.accentColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '需要配置 API Key 才能生成计划',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.accentColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submit() async {
    if (_selectedDirection == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择技术方向')),
      );
      return;
    }

    if (_selectedLevel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择当前水平')),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final provider = context.read<PlanProvider>();
    await provider.createPlan(
      techDirection: _selectedDirection!,
      experienceLevel: _selectedLevel!,
      learningGoal: _goalController.text.trim(),
    );

    if (provider.error != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.error!),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
      return;
    }

    if (provider.hasPlan && mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (route) => false,
      );
    }
  }
}