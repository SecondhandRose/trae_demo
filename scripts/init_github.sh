#!/bin/bash

# 熏听宝 - GitHub初始化脚本
# 帮助用户快速配置和提交到GitHub

set -e

echo "=========================================="
echo "  熏听宝 - GitHub 初始化"
echo "=========================================="
echo ""

# 检查是否已初始化Git
if [ -d ".git" ]; then
    echo "⚠️  Git仓库已存在"
    echo ""
    read -p "是否继续？(y/n): " -n 1 -r
    echo ""
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 0
    fi
fi

# 获取GitHub用户名
read -p "请输入你的GitHub用户名: " GITHUB_USERNAME
if [ -z "$GITHUB_USERNAME" ]; then
    echo "错误：GitHub用户名不能为空"
    exit 1
fi

# 获取Git配置信息
read -p "请输入Git提交者姓名: " GIT_NAME
read -p "请输入Git提交者邮箱: " GIT_EMAIL

echo ""
echo "正在配置..."
echo ""

# 配置Git
git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

# 全局替换用户名
echo "正在替换项目中的GitHub用户名..."
grep -rl "yourusername" --include="*.md" --include="*.sh" . | xargs sed -i "s/yourusername/$GITHUB_USERNAME/g"

# 初始化Git仓库
if [ ! -d ".git" ]; then
    git init
fi

# 添加文件
git add .

# 提交
git commit -m "Initial commit: 熏听宝项目"

# 创建main分支
git branch -M main

# 添加远程仓库
git remote add origin "https://github.com/$GITHUB_USERNAME/xuntingbao.git"

echo ""
echo "=========================================="
echo "  初始化完成！"
echo "=========================================="
echo ""
echo "下一步："
echo ""
echo "1. 在GitHub上创建名为 'xuntingbao' 的仓库"
echo "2. 然后运行以下命令推送到GitHub："
echo ""
echo "   git push -u origin main"
echo ""
echo "或者，如果你使用GitHub CLI："
echo ""
echo "   gh repo create xuntingbao --source=. --public --push"
echo ""
echo "详细指南请查看：GITHUB_GUIDE.md"
echo ""
