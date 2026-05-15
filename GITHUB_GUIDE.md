# 熏听宝 - GitHub 提交指南

## 前置要求

1. ✅ 已有GitHub账号
2. ✅ 已安装Git
3. ✅ 已在GitHub创建名为 `xuntingbao` 的仓库

## 快速开始

### 第一步：配置Git

```bash
# 设置用户信息
git config --global user.name "Your Name"
git config --global user.email "you@example.com"

# 检查配置
git config --list
```

### 第二步：初始化Git仓库

```bash
cd /workspace

# 初始化Git仓库
git init

# 添加所有文件
git add .

# 首次提交
git commit -m "Initial commit: 熏听宝项目"
```

### 第三步：关联GitHub仓库

```bash
# 添加远程仓库（替换为你的GitHub用户名）
git remote add origin https://github.com/yourusername/xuntingbao.git

# 推送到GitHub
git branch -M main
git push -u origin main
```

### 如果是首次推送到GitHub

可能需要先登录GitHub账号：

```bash
# 方式1：使用Personal Access Token
# 在GitHub上生成Token（Settings → Developer settings → Personal access tokens）
# 然后在推送时使用Token作为密码

# 方式2：使用GitHub CLI（推荐）
# 安装GitHub CLI
# brew install gh  (macOS)
# sudo apt install gh (Ubuntu)

# 登录
gh auth login

# 然后推送
git push -u origin main
```

---

## 日常开发流程

### 创建新功能分支

```bash
# 创建并切换到新分支
git checkout -b feature/new-feature

# 进行开发...

# 提交更改
git add .
git commit -m "Add: 新功能描述"

# 推送到GitHub
git push -u origin feature/new-feature

# 在GitHub上创建Pull Request
```

### 更新主分支

```bash
# 切换到主分支
git checkout main

# 拉取最新代码
git pull origin main

# 合并或变基你的分支
git checkout feature/new-feature
git rebase main
```

---

## 替换脚本中的GitHub用户名

将所有脚本中的 `yourusername` 替换为你的真实GitHub用户名：

### 在项目中全局替换

```bash
# Linux/macOS 命令
cd /workspace
grep -rl "yourusername" --include="*.md" --include="*.sh" --include="*.dart" . | xargs sed -i 's/yourusername/your-real-username/g'

# 提交更改
git add .
git commit -m "Update: 更新GitHub仓库地址"
git push
```

### 主要需要替换的文件

- [README.md](file:///workspace/README.md)
- [MAC_QUICKSTART.md](file:///workspace/MAC_QUICKSTART.md)
- [QUICKSTART.md](file:///workspace/QUICKSTART.md)
- [scripts/install_flutter.sh](file:///workspace/scripts/install_flutter.sh)
- [scripts/install_flutter_mac.sh](file:///workspace/scripts/install_flutter_mac.sh)

---

## 标签和发布

### 创建版本标签

```bash
# 创建标签
git tag -a v1.0.0 -m "Version 1.0.0 - MVP Release"

# 推送到GitHub
git push origin v1.0.0
```

### 在GitHub创建Release

1. 访问仓库的 Releases 页面
2. 点击 "Draft a new release"
3. 选择标签 v1.0.0
4. 填写发布说明
5. 上传APK文件（如果已构建）

---

## 分支管理策略

```
main（主分支）
└── develop（开发分支）
    ├── feature/login
    ├── feature/video-player
    └── fix/bug-description
```

---

## 提交信息规范

使用清晰的提交信息格式：

```
<type>: <subject>

<body>

type 类型：
- Add: 新增功能
- Fix: 修复Bug
- Refactor: 重构
- Docs: 文档更新
- Style: 代码格式调整
- Test: 测试相关

示例：
Add: TV端视频播放功能
Fix: 修复音频播放崩溃问题
Docs: 更新安装文档
```

---

## 推送到GitHub后

### 用户获取项目的方式

```bash
# 方式1：使用安装脚本
chmod +x scripts/install_flutter_mac.sh  # macOS
./scripts/install_flutter_mac.sh

# 方式2：手动克隆
git clone https://github.com/yourusername/xuntingbao.git
cd xuntingbao
flutter pub get
flutter run
```

---

## 遇到问题？

### GitHub认证问题

```bash
# 如果使用HTTPS方式推送遇到认证问题，配置Personal Access Token
# GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic)
# 生成Token，权限选择 repo

# 使用Token作为密码
# 或者使用SSH方式
```

### 切换到SSH方式

```bash
# 生成SSH密钥
ssh-keygen -t ed25519 -C "you@example.com"

# 添加SSH密钥到GitHub
# Settings → SSH and GPG keys

# 更改远程仓库URL
git remote set-url origin git@github.com:yourusername/xuntingbao.git
```

---

## 项目结构确认

提交前确保文件结构正确：

```
/workspace/
├── README.md
├── MAC_QUICKSTART.md
├── QUICKSTART.md
├── docs/
├── scripts/
└── xuntingbao/ (项目主目录)
    ├── lib/
    ├── android/
    └── pubspec.yaml
```

---

完成这些步骤后，你的项目就成功提交到GitHub了！🎉
