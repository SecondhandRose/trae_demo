# 熏听宝 - macOS 12+ 安装指南

本指南专门为 **macOS 12 (Monterey)** 及更高版本优化，支持 Intel 和 Apple Silicon (M1/M2/M3) 芯片。

---

## ✅ 系统要求

| 要求 | 最低配置 | 推荐配置 |
|------|----------|----------|
| macOS 版本 | macOS 12 (Monterey) | macOS 13+ (Ventura/Sonoma) |
| RAM | 8GB | 16GB+ |
| 可用空间 | 10GB | 20GB+ |
| 架构 | Intel 或 Apple Silicon | Apple Silicon |

---

## 🚀 快速安装（三种方式）

### 方式一：自动脚本安装（最简单）

1. **下载项目文件**

   首先，将云服务器上的项目文件复制到你的Mac：

   ```bash
   # 在Mac上创建目录
   mkdir -p ~/Documents/xuntingbao
   cd ~/Documents/xuntingbao

   # 如果有SSH/SFTP，从云服务器复制文件
   # 或手动复制所有文件
   ```

2. **运行安装脚本**

   ```bash
   # 复制安装脚本到Mac
   # 假设你已将项目复制到 ~/Documents/xuntingbao
   cd ~/Documents/xuntingbao

   # 赋予脚本执行权限
   chmod +x scripts/install_flutter_mac.sh

   # 运行安装脚本
   ./scripts/install_flutter_mac.sh
   ```

3. **重新加载Shell配置**

   ```bash
   # 如果使用zsh（默认）
   source ~/.zshrc

   # 或如果使用bash
   source ~/.bash_profile
   ```

---

### 方式二：Homebrew安装（推荐）

1. **安装Homebrew（如果还没安装）**

   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

2. **安装Flutter**

   ```bash
   # Homebrew安装Flutter（推荐）
   brew install --cask flutter

   # 验证安装
   flutter --version
   ```

3. **配置环境变量（如果需要）**

   ```bash
   echo 'export PUB_HOSTED_URL=https://pub.flutter-io.cn' &gt;&gt; ~/.zshrc
   echo 'export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn' &gt;&gt; ~/.zshrc
   source ~/.zshrc
   ```

---

### 方式三：手动安装（完全控制）

1. **下载Flutter SDK**

   - 访问：https://docs.flutter.dev/get-started/install/macos
   - 根据你的芯片选择下载：
     - **Apple Silicon (M1/M2/M3)**: `flutter_macos_arm64_*.zip`
     - **Intel**: `flutter_macos_*.zip`

2. **解压并配置**

   ```bash
   # 解压到用户目录
   cd ~
   unzip ~/Downloads/flutter_macos_arm64_3.16.0-stable.zip

   # 添加到PATH
   echo 'export PATH="$PATH:$HOME/flutter/bin"' &gt;&gt; ~/.zshrc
   source ~/.zshrc
   ```

3. **验证安装**

   ```bash
   flutter --version
   ```

---

## 📦 安装Android Studio（必需）

### 1. 下载并安装

- 访问：https://developer.android.com/studio
- 下载macOS版本的Android Studio
- 安装并启动

### 2. 配置SDK

1. 启动Android Studio
2. 完成首次设置向导
3. 安装Android SDK（API 21+）
4. 安装Android SDK Command-line Tools

### 3. 接受许可协议

```bash
flutter doctor --android-licenses
```

---

## 📱 设置项目

### 1. 复制项目文件

```bash
# 创建项目目录
mkdir -p ~/Documents/xuntingbao
cd ~/Documents/xuntingbao

# 从云服务器复制所有文件
# 或手动下载
```

### 2. 安装依赖

```bash
cd ~/Documents/xuntingbao
flutter pub get
```

---

## 🔧 flutter doctor检查

运行诊断命令检查环境：

```bash
flutter doctor
```

你应该看到类似输出：

```
[✓] Flutter (Channel stable, 3.16.0, ...)
[✓] Android toolchain - develop for Android devices
[✓] Xcode - develop for iOS and macOS (可选)
[✓] Chrome - develop for the web (可选)
[✓] Android Studio (version 2023.1)
[✓] Connected device (1 available)
[✓] Network resources
```

**不用担心可选组件的警告！** 对于开发Android应用，只需要前两个勾即可。

---

## 🚀 运行应用

### 方式一：在iPhone或iPad上运行（需要Xcode）

```bash
# 列出可用设备
flutter devices

# 运行应用
flutter run
```

### 方式二：在Android设备或模拟器上运行

```bash
# 1. 打开Android Studio
# 2. 创建Android模拟器
# 3. 启动模拟器

# 4. 运行应用
flutter run
```

### 方式三：在macOS桌面运行

```bash
flutter run -d macos
```

### 方式四：构建APK

```bash
# Debug版本
flutter build apk --debug

# Release版本
flutter build apk --release

# APK位置
open build/app/outputs/flutter-apk/
```

---

## 🔍 macOS特定技巧

### 1. 打开iOS模拟器

```bash
open -a Simulator
```

### 2. 创建Android模拟器

```bash
# 列出可用设备
flutter emulators

# 创建新模拟器
flutter emulators --create

# 启动模拟器
flutter emulators --launch &lt;emulator_id&gt;
```

### 3. 常用开发命令

```bash
# 热重载（运行中按r）
# 热重启（运行中按R）

# 查看日志
flutter logs

# 清理构建缓存
flutter clean
flutter pub get

# 性能分析模式
flutter run --profile
```

---

## 📋 完整检查清单

### 安装前

- [ ] macOS 12或更高版本
- [ ] 至少10GB可用空间
- [ ] 管理员权限

### 安装后检查

- [ ] `flutter --version` 正常
- [ ] `flutter doctor` 无严重错误
- [ ] Android SDK已安装
- [ ] 项目依赖已安装 (`flutter pub get`)
- [ ] 可以运行 `flutter build apk --debug`

---

## 🚫 常见问题

### Q1: "zsh: command not found: flutter"

**A:** 重新加载配置：
```bash
source ~/.zshrc
```

或手动添加PATH：
```bash
echo 'export PATH="$PATH:$HOME/flutter/bin"' &gt;&gt; ~/.zshrc
source ~/.zshrc
```

### Q2: 网络下载慢

**A:** 使用国内镜像（已在脚本中配置）：
```bash
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
```

### Q3: Android Studio模拟器慢

**A:** 启用硬件加速：
1. Android Studio → AVD Manager
2. 编辑模拟器
3. Graphics 选择 "Hardware - GLES 2.0"

### Q4: Xcode问题（可选）

**A:** iOS开发需要Xcode，但Android开发不需要：
```bash
# 只安装命令行工具
xcode-select --install
```

### Q5: Apple Silicon (M1/M2/M3) 兼容性

**A:** 现代Flutter完全支持Apple Silicon，确保下载arm64版本即可！

---

## 📚 更多资源

- Flutter中文文档：https://flutter.cn/docs
- Flutter官方文档：https://docs.flutter.dev
- Apple开发者文档：https://developer.apple.com/documentation
- Android开发者文档：https://developer.android.com/docs

---

## 🎉 下一步

安装完成后，你可以：

1. ✅ 查看项目代码
2. ✅ 运行应用在模拟器上
3. ✅ 连接真实设备测试
4. ✅ 构建APK分享给其他人

祝你开发愉快！🌟
