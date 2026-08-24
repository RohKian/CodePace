# CodePace - 编码节奏

#  （已上传至GitHub个人项目仓库，网址：https://[github.com/RohKian/CodePace](https://github.com/RohKian/CodePace)）  


一款面向编程学习者的 Flutter 移动应用，核心定位是"计划管理 + AI 辅助学习"。帮助用户制定个性化编程学习计划，追踪每日任务完成情况，并通过 AI 问答辅助理解技术概念。

## 功能特性

- **AI 生成学习计划**：根据技术方向、当前水平和学习目标，自动生成 4 周结构化学习计划
- **每日任务打卡**：清晰的每日任务列表，支持完成/跳过/标记困难
- **AI 学习助手**：基于 DeepSeek API 的技术问答，理解上下文（当前学习阶段）
- **进度统计**：周进度和整体完成度可视化
- **本地数据存储**：所有数据本地保存，无需登录

## 技术栈

- Flutter 3.19+ / Dart 3.3+
- Provider 状态管理
- sqflite + shared_preferences 本地存储
- dio HTTP 客户端
- DeepSeek API（AI 功能）

## 项目结构

```
lib/
├── main.dart              # 入口
├── app.dart               # MaterialApp 配置
├── models/                # 数据模型
├── services/              # 业务服务层
├── providers/             # 状态管理
├── screens/               # 页面
├── utils/                 # 工具类
```

## 快速开始

1. 确保已安装 Flutter SDK
2. 获取依赖：`flutter pub get`
3. 运行应用：`flutter run`

## 配置说明

在"设置"页面配置你的 API Key 后，即可使用 AI 生成学习计划和 AI 问答功能。

## 开发规范

项目根目录下的 `.clinerules` 文件包含完整的开发规范（skill），涵盖：

- 项目概述与目标用户
- 核心功能模块与技术栈
- 设计规范（配色、字体、交互）
- 项目结构与代码规范
- AI 提示词模板
- 测试要求与发布检查清单

---

> 核心价值不是功能多，而是"让学习计划真正被执行"。保持简单，保持专注。
