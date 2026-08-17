import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/chat_provider.dart';
import 'providers/plan_provider.dart';
import 'screens/home_screen.dart';
import 'utils/theme.dart';

/// 应用根组件
class CodePaceApp extends StatelessWidget {
  const CodePaceApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PlanProvider()..loadCurrentPlan(),
        ),
        ChangeNotifierProvider(
          create: (_) => ChatProvider()..loadApiKey(),
        ),
      ],
      child: MaterialApp(
        title: 'CodePace',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}