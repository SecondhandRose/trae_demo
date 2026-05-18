# 熏听宝 - 配置文件模板

## 使用说明

1. 复制此文件为 `config.dart`
2. 填入你的真实凭证
3. 替换代码中的占位符

---

## 1. 百度网盘配置

```dart
// lib/services/baidu_pan/baidu_auth_service.dart

class BaiduAuthService {
  // ===== 在这里填入你的百度网盘凭证 =====
  static const String _clientId = '你的App Key';  // 例如: '1234567890'
  // =====================================
  
  static const String _redirectUri = 'xuntingbao://callback';
  static const String _scope = 'netdisk';
}
```

---

## 2. 存储密钥配置

```dart
// lib/core/constants/storage_keys.dart

class AppKeys {
  // ===== 百度网盘API凭证 =====
  static const String baiduAppKey = '你的App Key';
  static const String baiduAppSecret = '你的App Secret';
  // ==========================
  
  // ===== 回调URL（需与百度开放平台一致）=====
  static const String baiduRedirectUri = 'xuntingbao://callback';
  // =====================================
}
```

---

## 3. 示例配置

如果你在百度开放平台创建了应用，会得到类似这样的凭证：

```dart
// 示例
static const String _clientId = 'kNWBxcGQHxxxxxxxxx';      // 你的App Key
static const String baiduAppSecret = 'R6nXXXXXXXXXXXXXXXXXXXXXX';  // 你的App Secret
```

---

## 4. 获取百度网盘API凭证

### 访问百度开放平台

**地址：** https://open.baidu.com/

### 注册并创建应用

1. 注册开发者账号
2. 进入控制台
3. 创建新应用
4. 选择应用类型：移动应用
5. 填写应用信息：
   - 应用名称：`熏听宝`
   - 包名：`com.xuntingbao.app`

### 获取凭证

应用审核通过后，在应用详情页获取：
- **App Key**: 用于识别应用
- **App Secret**: 应用密钥（保密！）

---

## 5. 配置回调URL

在百度开放平台的应用设置中：

1. 找到"OAuth2.0配置"
2. 添加回调地址：
   ```
   xuntingbao://callback
   ```
3. 保存配置

---

## 6. 验证配置

配置完成后，运行以下命令验证：

```bash
# 检查Flutter环境
flutter doctor

# 运行应用
flutter run

# 构建APK
flutter build apk --debug
```

如果看到错误：
- 检查App Key是否正确
- 检查网络连接
- 查看控制台错误信息

---

## 7. 常见问题

### Q: 提示"Invalid App Key"
**A:** 检查App Key是否正确，是否包含空格或特殊字符

### Q: 提示"redirect_uri mismatch"
**A:** 确保回调URL与百度开放平台配置一致

### Q: 申请需要多长时间？
**A:** 通常几分钟内审核通过

---

## 8. 安全提示

⚠️ **重要：**
- 不要将 `App Secret` 提交到GitHub
- 建议使用环境变量存储敏感信息
- 本地配置文件添加 `.gitignore`

建议创建本地配置文件（不提交到版本控制）：

```bash
# .gitignore 中已添加
# config_local.dart
```

---

## 9. 下一步

1. 申请百度网盘API凭证
2. 填入上方配置
3. 运行测试
4. 开始使用！

---

**配置完成后，你的熏听宝就可以连接真实网盘了！** 🚀
