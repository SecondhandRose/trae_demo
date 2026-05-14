# 熏听宝 - 环境安装与测试指南

## 📱 环境要求

### 必需软件
- **Flutter SDK 3.x**（推荐 3.16.0 或更高）
- **Dart SDK 3.x**（随Flutter SDK一同安装）
- **Java Development Kit (JDK) 11+**
- **Android Studio** 或 **VS Code**（带Flutter插件）
- **Android SDK**（API Level 21+）
- **Git**

### 可选
- **Android手机** 或 **Android TV设备**（真机测试）
- **Android模拟器**（Android Studio中创建）

---

## 🖥️ Flutter环境安装

### 方案一：在云服务器上安装（Linux Ubuntu/Debian）

#### 1. 系统更新
```bash
sudo apt update &amp;&amp; sudo apt upgrade -y
```

#### 2. 安装依赖
```bash
sudo apt install -y curl git unzip xz-utils zip libglu1-mesa clang cmake ninja-build pkg-config libgtk-3-dev
```

#### 3. 安装JDK
```bash
sudo apt install -y openjdk-11-jdk
```

验证JDK安装：
```bash
java -version
```

#### 4. 下载并安装Flutter SDK
```bash
# 下载Flutter（根据需要选择最新版本）
cd ~
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.0-stable.tar.xz

# 解压
tar -xf flutter_linux_3.16.0-stable.tar.xz

# 添加到PATH
echo 'export PATH="$PATH:$HOME/flutter/bin"' &gt;&gt; ~/.bashrc
echo 'export PATH="$PATH:$HOME/flutter/bin/cache/dart-sdk/bin"' &gt;&gt; ~/.bashrc

# 使配置生效
source ~/.bashrc
```

验证Flutter安装：
```bash
flutter --version
```

#### 5. 运行Flutter Doctor检查环境
```bash
flutter doctor
```

根据提示解决缺少的依赖项。

---

### 方案二：本地Windows/Mac安装

#### Windows
1. 下载Flutter SDK：https://flutter.dev/docs/get-started/install/windows
2. 解压到 `C:\flutter`
3. 添加到系统PATH：`C:\flutter\bin`
4. 安装Android Studio并配置SDK
5. 运行 `flutter doctor`

#### Mac
1. 下载Flutter SDK：https://flutter.dev/docs/get-started/install/macos
2. 解压并添加到PATH
3. 安装Android Studio或Xcode
4. 运行 `flutter doctor`

---

## 📦 项目配置

### 1. 进入项目目录
```bash
cd /workspace/xuntingbao
```

### 2. 安装依赖
```bash
flutter pub get
```

### 3. 配置百度网盘API（可选）
编辑 `lib/core/constants/storage_keys.dart`，填入您的：
- 百度网盘App Key
- 百度网盘App Secret
- 回调URL（如：`xuntingbao://callback`）

### 4. 检查项目结构
```bash
# 查看项目文件
ls -la

# 查看Flutter状态
flutter analyze
```

---

## 🚀 运行测试

### 1. 检查可用设备
```bash
flutter devices
```

### 2. 创建Android模拟器（如果没有真机）
```bash
# 列出可用的系统镜像
flutter emulators

# 创建模拟器（示例）
flutter emulators --create --name xuntingbao-tv --arch x86_64

# 启动模拟器
flutter emulators --launch xuntingbao-tv
```

### 3. 运行应用

#### 运行手机端（普通Android设备）
```bash
flutter run
```

#### 运行TV端（Android TV设备）
```bash
# 首先配置TV模式的构建
# 编辑android/app/build.gradle，添加TV配置

# 运行
flutter run -d &lt;tv_device_id&gt;
```

#### 调试模式
```bash
flutter run --debug
```

#### 发布模式（性能更好）
```bash
flutter run --release
```

### 4. 构建APK（用于测试）
```bash
# Debug APK
flutter build apk --debug

# Release APK
flutter build apk --release

# App Bundle（用于Google Play）
flutter build appbundle
```

APK文件位置：`build/app/outputs/flutter-apk/app-release.apk`

---

## 🧪 功能测试清单

### 基础功能测试

#### 1. 设备选择页面
- [ ] 启动应用，显示设备选择界面
- [ ] 可以选择"TV端"或"手机端"
- [ ] 点击"开始使用"可以进入对应界面

#### 2. TV端功能
- [ ] 进入TV主界面，显示资源列表
- [ ] 可以浏览文件和文件夹
- [ ] 点击视频可以播放
- [ ] 视频播放控制正常（播放、暂停、快进、后退）
- [ ] 播放进度自动保存
- [ ] 完成观看后提示

#### 3. 手机端功能
- [ ] 进入手机主界面，显示视频列表
- [ ] 可以添加视频到熏听列表
- [ ] 熏听列表显示待播放音频
- [ ] 音频播放正常
- [ ] 播放控制正常

#### 4. 数据同步
- [ ] TV端观看的视频在手机端有对应的音频
- [ ] 熏听状态实时更新

---

## 📋 常见问题

### Q1: Flutter在云服务器上无法运行GUI应用？
**A:** 
- Flutter在无GUI的云服务器上可以运行**命令行工具**
- 可以构建APK，但无法直接运行模拟器
- 解决方案：
  1. 使用命令行构建APK，在本地设备测试
  2. 使用远程桌面连接服务器
  3. 使用Android模拟器+VNC

### Q2: 没有设备怎么测试？
**A:** 
```bash
# 在Android Studio中创建模拟器
# 或使用命令行：
flutter emulators --create --name test-emulator
flutter emulators --launch test-emulator
flutter run
```

### Q3: 依赖安装失败？
**A:**
```bash
# 清理并重新安装
flutter clean
flutter pub get

# 使用国内镜像
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
flutter pub get
```

### Q4: flutter doctor警告？
**A:**
- 缺少Android SDK：安装Android Studio
- 缺少Chrome：不影响移动开发
- 缺少Xcode（Mac）：不影响Android开发

---

## 🔧 调试技巧

### 查看日志
```bash
flutter run -v
```

### 热重载
在运行时按 `r` 键快速更新界面

### 热重启
按 `R` 键完全重启应用

### 性能分析
```bash
flutter run --profile
```

### 查看Widget树
按 `t` 键显示Widget树（调试模式）

---

## 📊 项目验证检查列表

运行以下命令检查项目状态：

```bash
# 1. 检查Flutter版本
flutter --version

# 2. 运行分析检查
flutter analyze

# 3. 运行测试（如果有）
flutter test

# 4. 构建项目
flutter build apk --debug

# 5. 检查依赖树
flutter pub deps
```

---

## 📚 参考资源

- Flutter官方文档：https://docs.flutter.dev/
- Flutter中文网：https://flutter.cn/
- Dart语言文档：https://dart.dev/
- Android TV开发：https://developer.android.com/tv

---

## 💡 快速启动脚本

创建一个快速启动脚本：

```bash
#!/bin/bash
# 文件名: setup.sh
cd /workspace/xuntingbao
echo "=== 熏听宝环境设置 ==="
echo ""
echo "1. 检查Flutter..."
flutter --version
echo ""
echo "2. 检查依赖..."
flutter pub get
echo ""
echo "3. 运行Flutter Doctor..."
flutter doctor
echo ""
echo "设置完成！运行 'flutter run' 启动应用"
```

使用方法：
```bash
chmod +x setup.sh
./setup.sh
```
