#!/bin/bash
# ===========================================
# 黑苹果 OpenCore 升级 - EFI 备份脚本
# ===========================================
# 功能: 自动备份整个 EFI 分区
# 备份位置: ~/EFI_Backup_YYYYMMDD_HHMMSS/
# ===========================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 时间戳
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_DIR="$HOME/EFI_Backup_$TIMESTAMP"

echo "=========================================="
echo "🔒 EFI 分区备份工具"
echo "=========================================="
echo ""

# 检查是否以管理员权限运行
if [ "$EUID" -ne 0 ]; then
    echo -e "${YELLOW}⚠️  提示: 需要管理员权限来挂载 EFI 分区${NC}"
    echo "请输入密码（不会显示）："
fi

echo ""

# 步骤 1: 挂载 EFI 分区
echo -e "${BLUE}[1/4] 挂载 EFI 分区...${NC}"

EFI_MOUNT="/Volumes/EFI"

if [ -d "$EFI_MOUNT" ] && mount | grep -q "$EFI_MOUNT"; then
    echo "✓ EFI 分区已经挂载"
else
    echo "正在挂载 EFI 分区..."
    sudo mkdir -p "$EFI_MOUNT"
    sudo mount -t msdos /dev/disk0s1 "$EFI_MOUNT"
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ EFI 分区挂载成功${NC}"
    else
        echo -e "${RED}✗ EFI 分区挂载失败${NC}"
        echo "请手动挂载: sudo mount -t msdos /dev/disk0s1 /Volumes/EFI"
        exit 1
    fi
fi

echo ""

# 步骤 2: 创建备份目录
echo -e "${BLUE}[2/4] 创建备份目录...${NC}"
echo "备份位置: $BACKUP_DIR"

mkdir -p "$BACKUP_DIR"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ 备份目录创建成功${NC}"
else
    echo -e "${RED}✗ 备份目录创建失败${NC}"
    exit 1
fi

echo ""

# 步骤 3: 备份 EFI 文件
echo -e "${BLUE}[3/4] 备份 EFI 文件...${NC}"
echo "这可能需要几分钟，请耐心等待..."

# 复制整个 EFI 文件夹
sudo cp -R "$EFI_MOUNT/EFI" "$BACKUP_DIR/"

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ EFI 文件备份成功${NC}"
else
    echo -e "${RED}✗ EFI 文件备份失败${NC}"
    exit 1
fi

echo ""

# 步骤 4: 验证备份
echo -e "${BLUE}[4/4] 验证备份完整性...${NC}"

BACKUP_EFI="$BACKUP_DIR/EFI"

if [ -d "$BACKUP_EFI/OC" ] || [ -d "$BACKUP_EFI/CLOVER" ]; then
    echo -e "${GREEN}✓ 备份验证成功${NC}"
    
    # 显示备份内容
    echo ""
    echo "备份内容:"
    ls -lh "$BACKUP_EFI/"
    echo ""
    
    # 显示 OpenCore 或 Clover 详情
    if [ -d "$BACKUP_EFI/OC" ]; then
        echo "OpenCore 版本详情:"
        ls -lh "$BACKUP_EFI/OC/" | grep -E "OpenCore|config"
    elif [ -d "$BACKUP_EFI/CLOVER" ]; then
        echo "Clover 版本详情:"
        ls -lh "$BACKUP_EFI/CLOVER/" | head -10
    fi
else
    echo -e "${RED}✗ 备份验证失败，文件夹结构不正确${NC}"
    exit 1
fi

echo ""
echo "=========================================="
echo -e "${GREEN}✅ 备份完成！${NC}"
echo "=========================================="
echo ""
echo "📦 备份位置: $BACKUP_DIR"
echo ""
echo "💡 如果升级出现问题，可以使用以下命令恢复:"
echo "   sudo rm -rf /Volumes/EFI/EFI"
echo "   sudo cp -R \"$BACKUP_DIR/EFI\" /Volumes/EFI/"
echo ""
echo "⚠️  建议将备份复制到外部硬盘以防万一！"
echo ""

# 询问是否复制到外部硬盘
echo ""
read -p "是否将备份复制到外部硬盘？(y/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo "请在 Finder 中手动复制以下文件夹到外部硬盘:"
    echo "$BACKUP_DIR"
    echo ""
    echo "完成后，按任意键继续..."
    read -n 1 -s
fi

echo ""
echo -e "${GREEN}✅ 所有备份操作完成！${NC}"
echo "现在可以开始升级了。"
echo ""

exit 0
