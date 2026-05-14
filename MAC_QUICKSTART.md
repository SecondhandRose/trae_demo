# 熏听宝 - macOS用户快速开始

## 📋 前提条件

你的Mac：
- ✅ macOS 12 (Monterey) 或更高
- ✅ Intel 或 Apple Silicon (M1/M2/M3)
- ✅ 至少8GB内存
- ✅ 至少10GB可用空间

---

## 🚀 4步快速开始（推荐）

### 第一步：获取项目文件到你的Mac

由于你在云服务器上有项目文件，你需要先把它们复制到Mac本地。

**方式A：使用SFTP/SSH（推荐）**

```bash
# 在Mac终端运行
scp -r root@&lt;your-server-ip&gt;:/workspace/xuntingbao ~/Documents/

# 进入项目目录
cd ~/Documents/xuntingbao
```

**方式B：手动打包下载**

```bash
# 在云服务器上打包
cd /workspace
zip -r xuntingbao.zip xuntingbao/

# 然后用浏览器下载
```

**方式C：Git（如果项目已托管）**

```bash
git clone &lt;repository-url&gt; ~/Documents/xuntingbao
cd ~/Documents/xuntingbao
```

---

### 第二步：运行macOS安装脚本

```bash
cd ~/Documents/xuntingbao

# 赋予脚本执行权限
chmod +x scripts/install_flutter_mac.sh

# 运行自动安装
./scripts/install_flutter_mac.sh

# 重新加载Shell配置
source ~/.zshrc

# 验证Flutter安装
flutter --version
```

---

### 第三步：安装Android Studio

1. **下载Android Studio**
   - 访问：https://developer.android.com/studio
   - 下载macOS版本并安装

2. **完成设置**
   - 打开Android Studio
   - 按照向导完成首次设置
   - 安装Android SDK（API 21或更高）
   - 安装SDK Command-line Tools

3. **接受许可协议**
   ```bash
   flutter doctor --android-licenses
   ```

---

### 第四步：运行项目！

```bash
cd ~/Documents/xuntingbao

# 安装依赖
flutter pub get

# 检查可用设备
flutter devices

# 运行应用
flutter run
```

---

## 📱 创建测试设备

### 创建Android模拟器

1. 打开Android Studio
2. 点击 "Device Manager"
3. 点击 "Create Device"
4. 选择设备类型（推荐：Pixel 5）
5. 选择系统镜像（API 33+）
6. 点击完成
7. 启动模拟器

### 或使用iOS模拟器（需要Xcode）

```bash
# 安装Xcode命令行工具
xcode-select --install

# 打开iOS模拟器
open -a Simulator
```

---

## 🛠️ 手动安装（如果脚本有问题）

### 1. 安装Homebrew

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

### 2. 安装Flutter

```bash
# 方式A：Homebrew安装（最简单）
brew install --cask flutter

# 方式B：手动下载
# 访问 https://docs.flutter.dev/get-started/install/macos
# 下载对应芯片的版本并解压
```

### 3. 配置环境变量

```bash
echo 'export PATH="$PATH:$HOME/flutter/bin"' &gt;&gt; ~/.zshrc
echo 'export PUB_HOSTED_URL=https://pub.flutter-io.cn' &gt;&gt; ~/.zshrc
echo 'export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn' &gt;&gt; ~/.zshrc
source ~/.zshrc
```

### 4. 安装Android Studio

下载并安装：https://developer.android.com/studio

---

## ✅ 验证环境

运行完整检查：

```bash
cd ~/Documents/xuntingbao

# 1. 检查Flutter
flutter --version

# 2. 运行诊断
flutter doctor

# 3. 检查项目
flutter analyze

# 4. 尝试构建
flutter build apk --debug
```

---

## 🎨 使用Xcode（可选，iOS开发）

如果你想开发iOS版本：

```bash
# 1. 从Mac App Store安装Xcode
# 2. 打开Xcode，接受许可
# 3. 安装iOS模拟器

# 运行iOS应用
flutter run -d &lt;your-ios-device-id&gt;
```

---

## 📋 快速命令备忘

| 功能 | 命令 |
|------|------|
| 查看Flutter版本 | `flutter --version` |
| 检查环境 | `flutter doctor` |
| 查看设备 | `flutter devices` |
| 安装依赖 | `flutter pub get` |
| 运行应用 | `flutter run` |
| 构建APK | `flutter build apk --debug` |
| 清理缓存 | `flutter clean` |

---

## ❓ 遇到问题？

### 问题1：找不到flutter命令

```bash
# 重新加载配置
source ~/.zshrc

# 或检查PATH
echo $PATH
```

### 问题2：下载速度慢

```bash
# 使用国内镜像（已配置）
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
flutter pub get
```

### 问题3：Android SDK找不到

```bash
# 在Android Studio中确认SDK路径
# 然后告诉Flutter：
flutter config --android-sdk /Users/&lt;your-name&gt;/Library/Android/sdk
```

### 问题4：模拟器启动慢

```bash
# 在Android Studio中：
# AVD Manager → 编辑模拟器
# Graphics: 选择 "Hardware - GLES 2.0"
```

---

## 📚 更多帮助

- 详细安装文档：[docs/INSTALLATION_MAC.md](file:///workspace/docs/INSTALLATION_MAC.md)
- 产品需求文档：[docs/product_requirements.md](file:///workspace/docs/product_requirements.md)
- 技术架构文档：[docs/technical_architecture.md](file:///workspace/docs/technical_architecture.md)
- Flutter中文文档：https://flutter.cn/docs

---

## 🎯 预期结果

安装成功后你应该能够：

1. ✅ 运行 `flutter --version` 看到版本信息
2. ✅ 运行 `flutter devices` 显示可用设备
3. ✅ 运行 `flutter run` 启动应用
4. ✅ 在模拟器或真机上看到"熏听宝"应用界面

---

**祝你安装顺利！有问题随时查看详细文档。** 🚀
