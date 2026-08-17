import 'package:flutter/material.dart';
import 'app.dart';
import 'services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化本地存储服务（Web 平台使用内存模式）
  await StorageService().init();

  runApp(const CodePaceApp());
}
