# Phone Assist

基于 Flutter 的跨平台手机助手桌面工具，通过 ADB 连接和管理 Android 设备。

支持 macOS / Windows / Linux。

## 功能

### 首页
- 设备选择与连接管理
- CPU、内存、存储、电池实时信息
- 设备详细信息展示（型号、Android 版本、IP 地址等）

### 常用功能
- 安装 APK
- 输入文本（远程输入）
- 截图保存
- 查看当前 Activity
- 读取剪贴板
- 系统功能：重启、Root 检测、WiFi 信息、CPU 信息、网络状态、电池状态、屏幕分辨率、开发者选项

### 应用管理
- 已安装应用列表
- 应用详情（版本、UID、SDK、安装时间等）
- 应用操作：卸载、启动、停止、重启、清除数据、重置权限、授权、导出 APK

### 文件浏览
- 设备文件系统浏览
- 快捷目录导航（相册、下载、文档、音乐等）
- 文件搜索（当前目录过滤）
- 上传 / 下载 / 删除文件
- 新建文件夹

### 投屏
- 实时屏幕预览（基于 screencap 连续截图）
- 触控交互：点击、滑动
- 虚拟按键：返回、Home、最近任务、音量、电源
- 缩放控制
- 弹出为独立窗口
- 支持 scrcpy 高帧率模式（自动检测）

### 设置
- ADB 路径配置（自动检测 / 手动选择）
- 语言切换（中文 / English）

## 开发

### 环境要求
- Flutter 3.9+
- Dart 3.9+
- ADB（Android SDK Platform Tools）

### 运行

```bash
flutter pub get
flutter run -d macos    # macOS
flutter run -d windows  # Windows
flutter run -d linux    # Linux
```

### 项目结构

```
lib/
├── main.dart                     # 入口（支持主窗口 + 子窗口）
├── app.dart                      # 应用壳 + 导航
├── core/adb/                     # ADB 命令封装
│   ├── adb_tool.dart             # ADB 操作接口
│   ├── adb_path_manager.dart     # ADB 路径管理
│   └── adb_result.dart           # 命令结果模型
├── models/                       # 数据模型
├── providers/                    # Riverpod 状态管理
│   ├── devices_provider.dart
│   ├── common_provider.dart
│   ├── app_provider.dart
│   ├── file_browser_provider.dart
│   ├── screen_mirror_provider.dart
│   └── settings_provider.dart
├── features/                     # 各功能模块界面
│   ├── home/
│   ├── common/
│   ├── app_manager/
│   ├── file_browser/
│   ├── screen_mirror/
│   └── settings/
├── widgets/                      # 通用组件
└── l10n/                         # 国际化资源
```

### 技术栈
- **状态管理**: Riverpod (StateNotifier)
- **ADB 通信**: dart:io Process.run
- **国际化**: Flutter l10n / ARB
- **多窗口**: desktop_multi_window
- **UI**: Material 3 + NavigationRail
