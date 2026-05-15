# 熏听宝 - 英语启蒙熏听工具

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Flutter Version](https://img.shields.io/badge/flutter-3.16.0-blue.svg)](https://flutter.dev/)
[![Platform](https://img.shields.io/badge/platform-Android%20%7C%20Android%20TV-green.svg)]()

一款面向3-12岁儿童的英语启蒙熏听工具，通过跨设备协同（TV端观看视频 + 手机端音频熏听）帮助儿童在日常生活中自然习得英语。

## 🎯 核心特性

- ✅ **跨设备协同**：TV端观看 + 手机端熏听无缝衔接
- ✅ **网盘集成**：支持百度网盘和WebDAV协议
- ✅ **智能关联**：自动识别视频对应的音频文件
- ✅ **进度追踪**：观看进度自动保存和同步
- ✅ **后台播放**：手机端支持后台音频播放
- ✅ **跨平台**：Flutter开发，一套代码支持TV和手机端

## 📋 项目结构

```
xuntingbao/
├── lib/
│   ├── core/                    # 核心配置和常量
│   │   └── constants/
│   ├── domain/                  # 领域实体
│   │   └── entities/
│   ├── services/                # 业务服务
│   │   ├── baidu_pan/          # 百度网盘服务
│   │   ├── webdav/             # WebDAV服务
│   │   ├── player/             # 播放器服务
│   │   └── sync/               # 数据同步服务
│   ├── presentation/            # 表现层
│   │   ├── blocs/              # BLoC状态管理
│   │   ├── pages/              # UI页面
│   │   │   ├── tv/             # TV端页面
│   │   │   └── phone/          # 手机端页面
│   │   └── widgets/            # UI组件
│   ├── app.dart                # 应用配置
│   ├── injection_container.dart # 依赖注入
│   └── main.dart               # 应用入口
├── docs/                        # 项目文档
│   ├── product_requirements.md  # 产品需求文档
│   ├── technical_architecture.md # 技术架构文档
│   ├── INSTALLATION.md         # 安装指南
│   └── INSTALLATION_MAC.md     # macOS安装指南
├── scripts/                     # 自动化脚本
│   ├── install_flutter.sh      # Linux安装脚本
│   ├── install_flutter_mac.sh  # macOS安装脚本
│   ├── verify_project.sh       # 项目验证脚本
│   └── package_project.sh      # 项目打包脚本
└── android/                     # Android平台配置
```

## 🚀 快速开始

### 方式一：使用安装脚本（推荐）

#### macOS

```bash
# 克隆项目
git clone https://github.com/yourusername/xuntingbao.git
cd xuntingbao

# 运行安装脚本
chmod +x scripts/install_flutter_mac.sh
./scripts/install_flutter_mac.sh
```

#### Linux / 云服务器

```bash
# 克隆项目
git clone https://github.com/yourusername/xuntingbao.git
cd xuntingbao

# 运行安装脚本
chmod +x scripts/install_flutter.sh
./scripts/install_flutter.sh
```

### 方式二：手动安装

#### 1. 前置要求

- Flutter SDK 3.16.0+
- Dart SDK 3.0+
- Android Studio (推荐)
- Android SDK API 21+

#### 2. 安装Flutter

- **Windows/Mac/Linux**: 访问 https://flutter.dev/docs/get-started/install

#### 3. 克隆项目

```bash
git clone https://github.com/yourusername/xuntingbao.git
cd xuntingbao
```

#### 4. 安装依赖

```bash
flutter pub get
```

#### 5. 运行项目

```bash
# 检查可用设备
flutter devices

# 运行应用
flutter run
```

## 📱 使用指南

### 设备选择

首次启动会显示设备选择界面：

1. **TV端**：大屏幕视频观看体验
2. **手机端**：音频熏听和随身播放

### 工作流程

```
┌─────────────────────────────────────────────────────┐
│                   TV端（观看视频）                    │
├─────────────────────────────────────────────────────┤
│  1. 连接百度网盘 / WebDAV                            │
│  2. 浏览并选择视频资源                                │
│  3. 使用遥控器播放视频                                │
│  4. 系统自动记录观看进度                              │
│  5. 自动查找对应音频并添加到熏听列表                  │
└────────────────────┬────────────────────────────────┘
                     │ 数据自动同步
                     ▼
┌─────────────────────────────────────────────────────┐
│                  手机端（熏听音频）                   │
├─────────────────────────────────────────────────────┤
│  1. 自动同步熏听列表                                 │
│  2. 选择并播放音频                                   │
│  3. 支持后台播放和定时关闭                           │
└─────────────────────────────────────────────────────┘
```

## 🔧 构建与发布

### 构建APK

```bash
# Debug版本
flutter build apk --debug

# Release版本
flutter build apk --release

# App Bundle
flutter build appbundle --release
```

### 构建产物位置

```
build/app/outputs/flutter-apk/app-{release|debug}.apk
```

## 📚 文档

- **[产品需求文档](docs/product_requirements.md)** - 详细产品需求和设计
- **[技术架构文档](docs/technical_architecture.md)** - 系统架构和技术选型
- **[安装指南](docs/INSTALLATION.md)** - 通用环境安装指南
- **[macOS安装指南](docs/INSTALLATION_MAC.md)** - macOS专属安装指南
- **[快速开始](QUICKSTART.md)** - 项目快速上手指南

## 🛠️ 技术栈

| 技术 | 版本 | 用途 |
|------|------|------|
| Flutter | 3.16.0+ | 跨平台UI框架 |
| Dart | 3.0+ | 开发语言 |
| BLoC | 8.1.3+ | 状态管理 |
| video_player | 2.8.1+ | 视频播放 |
| just_audio | 0.9.34+ | 音频播放 |

## 🔐 安全说明

- 用户认证令牌使用加密存储
- 网盘连接信息不保存到代码库
- 敏感信息请在本地配置文件中设置

## 📋 开发计划

- [x] MVP版本核心功能
- [ ] WebDAV完整支持
- [ ] 家长控制面板
- [ ] 学习进度统计
- [ ] 社区功能
- [ ] iOS版本支持

## 🤝 贡献

欢迎Issue和Pull Request！

## 📄 许可证

本项目采用 MIT License - 详见 [LICENSE](LICENSE) 文件

## 💬 联系方式

- Project Link: https://github.com/yourusername/xuntingbao
- Issues: https://github.com/yourusername/xuntingbao/issues

## 🙏 致谢

感谢所有贡献者！

---

**熏听宝 - 让英语学习更自然！** 🎓
