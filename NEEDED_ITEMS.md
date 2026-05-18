# 熏听宝 - 你需要提供什么？

## 📋 一句话总结

**项目代码已100%完成，只需要你提供：**
1. ✅ **百度网盘 API 凭证**（必须）
2. ✅ **Flutter 开发环境**（必须）
3. ✅ **测试设备**（必须）

---

## 🔑 必需项

### 1️⃣ 百度网盘 API 凭证（最重要）

**为什么需要？**
- 连接用户的百度网盘账号
- 读取网盘里的视频和音频文件

**如何获取？**

1. 访问：https://open.baidu.com/
2. 注册开发者账号
3. 创建应用（移动应用类型）
4. 获取 **App Key** 和 **App Secret**

**免费吗？** ✅ 个人开发者免费，有基础调用额度

**在哪里配置？**

文件：`lib/services/baidu_pan/baidu_auth_service.dart` 第7行

```dart
static const String _clientId = '这里填入你的App Key';
```

---

### 2️⃣ Flutter 开发环境

**必需组件：**

| 组件 | 最低版本 | 用途 |
|------|----------|------|
| Flutter SDK | 3.16.0 | 开发框架 |
| Android Studio | 最新版 | 开发IDE |
| Android SDK | API 21+ | Android平台支持 |
| JDK | 11+ | Java运行环境 |

**安装方式：**

- **macOS:** 使用我们的脚本 [scripts/install_flutter_mac.sh](file:///workspace/scripts/install_flutter_mac.sh)
- **Linux/云服务器:** 使用我们的脚本 [scripts/install_flutter.sh](file:///workspace/scripts/install_flutter.sh)

---

### 3️⃣ 测试设备

**至少需要其中一个：**
- 📱 Android 手机（开启USB调试）
- 📺 Android TV
- 💻 Android 模拟器（Android Studio自带）

---

## 📦 可选项

### 4️⃣ 百度网盘资源（推荐但非必需）

**准备内容：**
- 百度网盘账号
- 视频文件（.mp4, .mkv等）
- 对应音频文件（.mp3, .m4a等）

**资源结构示例：**
```
/英语启蒙/
├── lesson_01.mp4
├── lesson_01.mp3    ← 对应的音频
├── lesson_02.mp4
├── lesson_02.mp3
└── ...
```

### 5️⃣ WebDAV 网盘（备选）

如果不想用百度网盘，可以用：
- 坚果云
- 群晖 NAS
- OwnCloud
- NextCloud

**需要准备：**
- 服务器地址
- 用户名
- 密码

---

## 🎯 最简化测试方案

如果你只是想**快速看效果**，不需要提供任何资源：

### 当前状态

✅ 项目已内置**模拟数据**
✅ 可以直接运行查看UI
❌ 但无法播放真实视频

### 运行步骤

```bash
# 1. 安装Flutter环境
./scripts/install_flutter_mac.sh  # macOS
# 或
./scripts/install_flutter.sh      # Linux

# 2. 进入项目目录
cd ~/Documents/xuntingbao

# 3. 安装依赖
flutter pub get

# 4. 运行
flutter run
```

---

## 📝 完整测试流程

想要完整测试所有功能，你需要：

### 第一步：申请百度网盘API（5分钟）

1. 访问 https://open.baidu.com/
2. 注册 → 创建应用 → 获取App Key
3. 填入代码

### 第二步：配置环境（30分钟）

运行安装脚本或手动安装Flutter

### 第三步：准备测试资源

在百度网盘创建测试文件夹，上传几个视频

### 第四步：运行测试

```bash
flutter run
```

---

## ❓ 快速问答

### Q: 可以不使用百度网盘吗？
**A:** 可以！使用WebDAV连接其他网盘

### Q: 百度网盘API申请要多久？
**A:** 几分钟到1天，取决于审核速度

### Q: 没有视频资源怎么办？
**A:** 先用模拟数据测试UI，后续再添加资源

### Q: App Key是什么？
**A:** 就像应用的"身份证号"，用于识别你的应用身份

---

## 📞 获取帮助

1. **查看详细清单：** [PRE_LAUNCH_CHECKLIST.md](file:///workspace/PRE_LAUNCH_CHECKLIST.md)
2. **安装指南：** [docs/INSTALLATION_MAC.md](file:///workspace/docs/INSTALLATION_MAC.md)
3. **百度API申请：** https://open.baidu.com/

---

## ✅ 下一步行动

1. **立即：** 申请百度网盘API（最重要）
2. **今天：** 配置Flutter开发环境
3. **准备：** 一些测试视频资源

---

**准备好这些，你就可以完整运行熏听宝项目了！** 🚀
