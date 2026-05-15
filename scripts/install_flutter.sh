#!/bin/bash

# 熏听宝 - 快速安装脚本 (Ubuntu/Debian)
# 适用于云服务器环境

set -e

# GitHub仓库地址
GITHUB_REPO="https://github.com/yourusername/xuntingbao.git"

echo "=========================================="
echo "  熏听宝 - 环境快速安装"
echo "=========================================="
echo ""
echo "GitHub仓库: $GITHUB_REPO"
echo ""

# 检查是否为root用户
if [ "$EUID" -eq 0 ]; then 
    echo "错误：请不要使用root用户运行此脚本"
    echo "请使用普通用户运行：su &lt;username&gt;"
    exit 1
fi

# 检测Linux发行版
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    echo "无法检测Linux发行版"
    exit 1
fi

echo "检测到系统：$PRETTY_NAME"
echo ""

# 系统更新
echo "1. 更新系统..."
sudo apt update &amp;&amp; sudo apt upgrade -y
echo "✓ 系统已更新"
echo ""

# 安装基础依赖
echo "2. 安装基础依赖..."
sudo apt install -y curl git unzip xz-utils zip libglu1-mesa clang cmake ninja-build pkg-config libgtk-3-dev
echo "✓ 基础依赖已安装"
echo ""

# 安装JDK
echo "3. 安装JDK 11..."
sudo apt install -y openjdk-11-jdk
java -version
echo "✓ JDK已安装"
echo ""

# 下载并安装Flutter
echo "4. 下载并安装Flutter SDK..."
cd ~
if [ ! -d "flutter" ]; then
    echo "下载Flutter 3.16.0..."
    wget -q https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.0-stable.tar.xz
    tar -xf flutter_linux_3.16.0-stable.tar.xz
    rm flutter_linux_3.16.0-stable.tar.xz
    echo "✓ Flutter已下载"
else
    echo "Flutter目录已存在，跳过下载"
fi

# 配置环境变量
echo ""
echo "5. 配置环境变量..."
if ! grep -q "flutter/bin" ~/.bashrc; then
    echo 'export PATH="$PATH:$HOME/flutter/bin"' &gt;&gt; ~/.bashrc
    echo 'export PATH="$PATH:$HOME/flutter/bin/cache/dart-sdk/bin"' &gt;&gt; ~/.bashrc
    echo 'export PUB_HOSTED_URL=https://pub.flutter-io.cn' &gt;&gt; ~/.bashrc
    echo 'export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn' &gt;&gt; ~/.bashrc
    echo "✓ 环境变量已添加到~/.bashrc"
else
    echo "环境变量已存在，跳过"
fi

# 加载环境变量
export PATH="$PATH:$HOME/flutter/bin"
export PATH="$PATH:$HOME/flutter/bin/cache/dart-sdk/bin"
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn

# 验证安装
echo ""
echo "6. 验证Flutter安装..."
flutter --version
echo "✓ Flutter安装成功"
echo ""

# 获取项目代码
echo ""
echo "7. 获取项目代码..."
PROJECT_DIR="$HOME/xuntingbao"

# 克隆或更新项目
if [ -d "$PROJECT_DIR" ]; then
    echo "项目目录已存在，正在更新..."
    cd "$PROJECT_DIR"
    git pull
else
    echo "正在从GitHub克隆项目..."
    git clone "$GITHUB_REPO" "$PROJECT_DIR"
    cd "$PROJECT_DIR"
fi

echo "✓ 项目已获取"

# 进入项目目录并安装依赖
echo ""
echo "8. 安装项目依赖..."
cd "$PROJECT_DIR"
flutter pub get
echo "✓ 依赖已安装"

echo ""
echo ""
echo "=========================================="
echo "  安装完成！"
echo "=========================================="
echo ""
echo "下一步操作："
echo "1. 运行 'source ~/.bashrc' 使环境变量生效"
echo "2. 运行 'cd $PROJECT_DIR' 进入项目目录"
echo "3. 运行 'flutter doctor' 检查Flutter环境"
echo "4. 运行 'flutter build apk --debug' 构建APK"
echo ""
echo "注意：在云服务器上无法直接运行模拟器"
echo "可以构建APK后在本地设备上测试"
echo ""
