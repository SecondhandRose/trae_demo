#!/bin/bash

# 熏听宝 - 项目打包脚本
# 用于将项目打包，方便传输到本地Mac

set -e

echo "=========================================="
echo "  熏听宝 - 项目打包"
echo "=========================================="
echo ""

PROJECT_DIR="/workspace/xuntingbao"
OUTPUT_DIR="/workspace"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUTPUT_FILE="$OUTPUT_DIR/xuntingbao_$TIMESTAMP.zip"

# 检查项目目录
if [ ! -d "$PROJECT_DIR" ]; then
    echo "错误：找不到项目目录 $PROJECT_DIR"
    exit 1
fi

cd "$OUTPUT_DIR

echo "正在打包项目..."
zip -r "$OUTPUT_FILE" -x "xuntingbao/" "docs/" "scripts/" "QUICKSTART.md" "MAC_QUICKSTART.md" "README.md"

echo ""
echo "✓ 打包完成！"
echo ""
echo "文件位置：$OUTPUT_FILE"
echo ""
echo "文件大小：$(du -h "$OUTPUT_FILE" | cut -f1)"
echo ""
echo "下载命令（在Mac终端运行）："
echo "scp root@&lt;your-server-ip&gt;:$OUTPUT_FILE ~/Downloads/"
echo ""
echo "或使用浏览器下载到Mac后，然后："
echo "cd ~/Downloads"
echo "unzip xuntingbao_$TIMESTAMP.zip"
echo "mv xuntingbao ~/Documents/"
echo ""
