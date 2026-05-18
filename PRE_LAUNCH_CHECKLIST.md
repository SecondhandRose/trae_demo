# 熏听宝 - 运行前需求清单

在运行项目之前，你需要准备以下内容：

---

## 🔑 第一类：必需凭证（必须提供）

### 1. 百度网盘 API 凭证

**用途：** 连接用户的百度网盘账号，读取视频和音频文件

**获取步骤：**

1. 访问 [百度开放平台](https://open.baidu.com/)
2. 注册开发者账号（个人开发者即可）
3. 创建应用：
   - 应用名称：`熏听宝`
   - 应用类型：移动应用
   - 平台：Android
4. 获取以下凭证：
   - **App Key**
   - **App Secret**

**配置位置：**

文件：[lib/services/baidu_pan/baidu_auth_service.dart](file:///workspace/xuntingbao/lib/services/baidu_pan/baidu_auth_service.dart#L7)

```dart
class BaiduAuthService {
  static const String _clientId = 'YOUR_BAIDU_APP_KEY';  // ← 替换这里
  static const String _redirectUri = 'xuntingbao://callback';  // 需要在百度开放平台配置
  static const String _scope = 'netdisk';
}
```

**申请地址：** https://open.baidu.com/

---

## 🖥️ 第二类：环境要求

### 2. Flutter 开发环境

| 组件 | 版本要求 | 说明 |
|------|----------|------|
| Flutter SDK | 3.16.0+ | 跨平台UI框架 |
| Dart SDK | 3.0+ | 开发语言（随Flutter安装） |
| Android Studio | 最新版 | 开发IDE（推荐） |
| Android SDK | API 21+ | Android平台支持 |
| Xcode | 14+ | iOS开发（可选） |

**安装指南：**
- [docs/INSTALLATION.md](file:///workspace/docs/INSTALLATION.md) - Linux/云服务器
- [docs/INSTALLATION_MAC.md](file:///workspace/docs/INSTALLATION_MAC.md) - macOS

### 3. 测试设备

**至少需要以下之一：**
- Android 手机或平板（开启开发者模式）
- Android TV 设备
- Android 模拟器（Android Studio中创建）
- iOS 模拟器（仅macOS，需要Xcode）

---

## 📱 第三类：网盘资源（可选但推荐）

### 4. 百度网盘账号

**准备内容：**
- ✅ 百度网盘账号和密码
- ✅ 要熏听的视频资源（建议格式：mp4、mkv、avi）
- ✅ 对应的音频资源（建议格式：mp3、m4a、wav）

**推荐资源结构：**
```
/百度网盘/
└── 英语启蒙/
    ├── Lesson_01_Hello.mp4
    ├── Lesson_01_Hello.mp3    # ← 对应的音频
    ├── Lesson_02_Numbers.mp4
    ├── Lesson_02_Numbers.mp3  # ← 对应的音频
    └── ...
```

### 5. WebDAV 网盘（备选方案）

**如果不想使用百度网盘，可以使用WebDAV：**

支持的网盘服务：
- 坚果云
- 群晖 NAS
- OwnCloud
- NextCloud
- 其他支持WebDAV的服务

**需要准备：**
- 服务器地址（URL）
- 用户名
- 密码

---

## ⚙️ 第四类：配置修改

### 6. 配置文件更新

项目中有几处需要你手动配置的地方：

#### 6.1 百度网盘 API 凭证

**文件：** [lib/services/baidu_pan/baidu_auth_service.dart](file:///workspace/xuntingbao/lib/services/baidu_pan/baidu_auth_service.dart)

```dart
// 第7行
static const String _clientId = 'YOUR_BAIDU_APP_KEY';  // ← 替换为你的App Key
```

#### 6.2 回调URL配置

**文件：** [lib/core/constants/storage_keys.dart](file:///workspace/xuntingbao/lib/core/constants/storage_keys.dart)

```dart
// 第29行
static const String baiduRedirectUri = 'xuntingbao://callback';  // 确保与百度开放平台一致
```

#### 6.3 GitHub仓库地址（提交前修改）

**全局替换所有文件中的 `yourusername`：**

```bash
cd /workspace
grep -rl "yourusername" --include="*.md" --include="*.sh" . | xargs sed -i 's/yourusername/你的真实GitHub用户名/g'
```

---

## 📋 运行前检查清单

复制到记事本，逐一检查：

```
【必需凭证】
☐ 百度网盘 App Key
☐ 百度网盘 App Secret
☐ 回调URL（在百度开放平台配置）

【开发环境】
☐ Flutter SDK 已安装
☐ Android Studio 已安装
☐ Android SDK 已配置
☐ 测试设备（真机或模拟器）

【网盘资源】
☐ 百度网盘账号
☐ 视频资源文件
☐ 对应音频文件（可选）

【配置更新】
☐ 已更新百度网盘 App Key
☐ 已配置回调URL
☐ 已替换GitHub用户名（如需要）
```

---

## 🎯 最简化运行方案

如果你只是想快速测试功能，可以：

### 1. 不连接真实网盘（使用模拟数据）

当前代码已内置模拟数据，可以直接运行查看UI：

```bash
cd ~/Documents/xuntingbao
flutter pub get
flutter run
```

应用会显示模拟的视频列表，你可以体验UI，但无法播放真实视频。

### 2. 连接网盘进行完整测试

1. 申请百度网盘API凭证
2. 更新代码中的App Key
3. 连接真实网盘测试

---

## 📞 百度网盘API申请详细步骤

### Step 1: 注册百度开放平台账号

1. 访问 https://open.baidu.com/
2. 点击"注册"
3. 填写个人信息（个人开发者）
4. 完成邮箱验证

### Step 2: 创建应用

1. 登录后进入控制台
2. 点击"创建应用"
3. 填写应用信息：
   - 应用名称：熏听宝
   - 应用类型：移动应用
   - 平台：Android
4. 填写应用包名：`com.xuntingbao.app`
5. 提交审核（通常几分钟内通过）

### Step 3: 获取凭证

审核通过后，在应用详情页获取：
- **App Key**
- **App Secret**

### Step 4: 配置OAuth

1. 在应用设置中，添加回调地址：
   ```
   xuntingbao://callback
   ```
2. 配置应用签名（如果需要）

### Step 5: 更新代码

将App Key填入：
```dart
// lib/services/baidu_pan/baidu_auth_service.dart
static const String _clientId = '你的App Key';
```

---

## 🚀 快速启动流程

### 方式A：使用模拟数据测试（最快）

```bash
# 1. 克隆项目
git clone https://github.com/yourusername/xuntingbao.git
cd xuntingbao

# 2. 安装依赖
flutter pub get

# 3. 运行（使用模拟数据）
flutter run
```

**限制：** 无法播放真实视频，但可以体验完整UI

---

### 方式B：完整功能测试

```bash
# 1. 申请百度网盘API凭证（1-2天）
# 2. 更新代码中的App Key
# 3. 配置回调URL
# 4. 克隆并运行
flutter run

# 5. 连接真实网盘
# 6. 测试完整功能
```

---

## ❓ 常见问题

### Q1: 百度网盘API申请需要收费吗？
**A:** 个人开发者免费，但有API调用次数限制

### Q2: 可以不使用百度网盘吗？
**A:** 可以！使用WebDAV连接其他网盘（坚果云、群晖等）

### Q3: 没有视频资源怎么办？
**A:** 可以先下载一些公开的英语学习视频测试

### Q4: Android Studio是必需的吗？
**A:** 推荐但不必须，你可以使用VS Code或其他IDE

### Q5: 可以只在电脑上测试吗？
**A:** 可以构建APK后安装到手机测试，或使用模拟器

---

## 📞 获取帮助

- **Flutter文档：** https://flutter.dev/docs
- **百度开放平台：** https://open.baidu.com/
- **项目Issues：** https://github.com/yourusername/xuntingbao/issues

---

准备好以上内容后，你就可以完整运行和测试熏听宝项目了！🎉
