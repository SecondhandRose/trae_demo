#!/bin/bash

# 熏听宝 - macOS快速安装脚本
# 适用于 macOS 12 (Monterey) 及更高版本
# 支持 Intel 和 Apple Silicon (M1/M2/M3) 芯片

set -e

# GitHub仓库地址
GITHUB_REPO="https://github.com/yourusername/xuntingbao.git"

echo "=========================================="
echo "  熏听宝 - macOS环境安装"
echo "=========================================="
echo ""
echo "GitHub仓库: $GITHUB_REPO"
echo ""

# 检查macOS版本
OS_VER=$(sw_vers -productVersion)
echo "检测到macOS版本：$OS_VER"

# 检查是否在macOS上
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "错误：此脚本只能在macOS上运行"
    exit 1
fi

# 检查Homebrew
echo ""
echo "1. 检查Homebrew..."
if ! command -v brew &amp;&gt; /dev/null; then
    echo "未检测到Homebrew，正在安装..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    
    # 配置Homebrew PATH
    if [[ $(uname -m) == 'arm64' ]]; then
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' &gt;&gt; ~/.zprofile
        eval "$(/opt/homebrew/bin/brew shellenv)"
    fi
    echo "✓ Homebrew安装成功"
else
    echo "✓ Homebrew已安装"
fi

# 安装依赖
echo ""
echo "2. 安装依赖工具..."
brew install --quiet git curl
echo "✓ 依赖已安装"

# 安装Flutter
echo ""
echo "3. 检查Flutter..."
if ! command -v flutter &amp;&gt; /dev/null; then
    echo "正在安装Flutter..."
    
    # 检测芯片类型
    if [[ $(uname -m) == 'arm64' ]]; then
        echo "检测到Apple Silicon芯片"
        FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_arm64_3.16.0-stable.zip"
    else
        echo "检测到Intel芯片"
        FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/macos/flutter_macos_3.16.0-stable.zip"
    fi
    
    # 下载并安装
    cd ~
    curl -fsSL "$FLUTTER_URL" -o flutter.zip
    unzip -q flutter.zip
    rm flutter.zip
    
    # 添加到PATH
    if [ -f ~/.zshrc ]; then
        if ! grep -q "flutter/bin" ~/.zshrc; then
            echo 'export PATH="$PATH:$HOME/flutter/bin"' &gt;&gt; ~/.zshrc
            echo 'export PUB_HOSTED_URL=https://pub.flutter-io.cn' &gt;&gt; ~/.zshrc
            echo 'export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn' &gt;&gt; ~/.zshrc
        fi
    fi
    
    if [ -f ~/.bash_profile ]; then
        if ! grep -q "flutter/bin" ~/.bash_profile; then
            echo 'export PATH="$PATH:$HOME/flutter/bin"' &gt;&gt; ~/.bash_profile
            echo 'export PUB_HOSTED_URL=https://pub.flutter-io.cn' &gt;&gt; ~/.bash_profile
            echo 'export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn' &gt;&gt; ~/.bash_profile
        fi
    fi
    
    export PATH="$PATH:$HOME/flutter/bin"
    export PUB_HOSTED_URL=https://pub.flutter-io.cn
    export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
    
    echo "✓ Flutter安装成功"
else
    echo "✓ Flutter已安装"
fi

# 验证Flutter
echo ""
echo "4. 验证Flutter安装..."
flutter --version
echo ""

# 安装Android Studio（可选，提示用户）
echo ""
echo "5. Android Studio提示"
echo "为了完整的开发环境，建议安装Android Studio"
echo "下载地址：https://developer.android.com/studio"
echo ""
read -p "是否现在打开下载页面？(y/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    open "https://developer.android.com/studio"
fi

# 获取项目代码
echo ""
echo "6. 获取项目代码..."
PROJECT_DIR="$HOME/Documents/xuntingbao"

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

# 安装项目依赖
echo ""
echo "7. 安装项目依赖..."
cd "$PROJECT_DIR"
flutter pub get
echo "✓ 依赖已安装"

echo ""
echo "=========================================="
echo "  安装完成！"
echo "=========================================="
echo ""
echo "下一步："
echo "1. 重新加载Shell配置："
echo "   source ~/.zshrc  (如果使用zsh)"
echo "   或"
echo "   source ~/.bash_profile  (如果使用bash)"
echo ""
echo "2. 运行Flutter环境检查："
echo "   flutter doctor"
echo ""
echo "3. 进入项目目录："
echo "   cd ~/Documents/xuntingbao"
echo ""
echo "4. 运行项目："
echo "   flutter run"
echo ""
echo "5. 如果需要Android模拟器，请先安装Android Studio"
echo ""
