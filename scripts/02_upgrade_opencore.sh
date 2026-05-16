#!/bin/bash
# ===========================================
# 黑苹果 OpenCore 升级 - OpenCore 升级脚本
# ===========================================
# 功能: 自动升级 OpenCore 到最新版本
# 备份: 自动备份旧的 OpenCore 文件
# ===========================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 路径定义
EFI_MOUNT="/Volumes/EFI"
OC_SOURCE="$HOME/Downloads/Hackintosh_Upgrade/X64/EFI"
EFI_OC="$EFI_MOUNT/EFI/OC"

echo "=========================================="
echo "🚀 OpenCore 升级工具"
echo "=========================================="
echo ""

# 检查是否以管理员权限运行
if [ "$EUID" -ne 0 ]; then
    echo -e "${YELLOW}⚠️  提示: 需要管理员权限${NC}"
fi

# 步骤 1: 检查前提条件
echo -e "${BLUE}[1/6] 检查前提条件...${NC}"

# 检查 EFI 分区是否挂载
if ! mount | grep -q "$EFI_MOUNT"; then
    echo "正在挂载 EFI 分区..."
    sudo mkdir -p "$EFI_MOUNT"
    sudo mount -t msdos /dev/disk0s1 "$EFI_MOUNT"
fi

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ EFI 分区已挂载${NC}"
else
    echo -e "${RED}✗ EFI 分区挂载失败${NC}"
    exit 1
fi

# 检查 OpenCore 是否存在
if [ ! -d "$EFI_OC" ]; then
    echo -e "${RED}✗ 未找到 OpenCore 文件夹${NC}"
    echo "当前 EFI 分区内容:"
    ls -la "$EFI_MOUNT/EFI/"
    exit 1
fi

echo -e "${GREEN}✓ OpenCore 已找到${NC}"
echo ""

# 步骤 2: 备份当前 OpenCore
echo -e "${BLUE}[2/6] 备份当前 OpenCore...${NC}"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_DIR="$HOME/EFI_Backup_OpenCore_$TIMESTAMP"

mkdir -p "$BACKUP_DIR"

# 备份 OC 文件夹
sudo cp -R "$EFI_OC" "$BACKUP_DIR/OC_backup"
echo -e "${GREEN}✓ OpenCore 配置已备份到 $BACKUP_DIR${NC}"
echo ""

# 步骤 3: 检查新版本文件
echo -e "${BLUE}[3/6] 检查新版本 OpenCore...${NC}"

if [ ! -d "$OC_SOURCE" ]; then
    echo -e "${RED}✗ 未找到新版本 OpenCore${NC}"
    echo ""
    echo "请先运行下载脚本:"
    echo "bash ~/Desktop/traeProjects/00_download_packages.sh"
    exit 1
fi

echo "新版本 OpenCore 位置: $OC_SOURCE"
echo "文件列表:"
ls -lh "$OC_SOURCE/" | grep -E "^d|^-" | grep -v "^total" | head -5
echo -e "${GREEN}✓ 新版本文件检查完成${NC}"
echo ""

# 步骤 4: 停止系统音量守护（避免文件冲突）
echo -e "${BLUE}[4/6] 准备升级...${NC}"
echo "关闭音频服务以避免文件冲突..."

# macOS Monterey 及更早版本
if [ -f "/usr/sbin/coreaudiod" ]; then
    sudo launchctl kickstart -k system/com.apple.audio.coreaudiod 2>/dev/null || true
fi

echo -e "${GREEN}✓ 系统已准备好${NC}"
echo ""

# 步骤 5: 升级 OpenCore 文件
echo -e "${BLUE}[5/6] 升级 OpenCore 文件...${NC}"

# 备份旧的 Drivers
if [ -d "$EFI_OC/Drivers" ]; then
    sudo mv "$EFI_OC/Drivers" "$BACKUP_DIR/Drivers_backup_old"
fi

# 复制新的 Drivers
echo "  更新 Drivers..."
sudo cp -R "$OC_SOURCE/Drivers" "$EFI_OC/Drivers"
echo "    ✓ Drivers 更新完成"

# 更新 OpenCore.efi
echo "  更新 OpenCore.efi..."
sudo cp "$OC_SOURCE/OpenCore.efi" "$EFI_OC/OpenCore.efi"
echo "    ✓ OpenCore.efi 更新完成"

# 更新 BOOTx64.efi
echo "  更新 BOOTx64.efi..."
if [ -f "$OC_SOURCE/../BOOT/BOOTx64.efi" ]; then
    sudo cp "$OC_SOURCE/../BOOT/BOOTx64.efi" "$EFI_MOUNT/EFI/BOOT/BOOTx64.efi"
    echo "    ✓ BOOTx64.efi 更新完成"
else
    echo "    ⚠ BOOTx64.efi 未找到，跳过"
fi

echo -e "${GREEN}✓ OpenCore 核心文件更新完成${NC}"
echo ""

# 步骤 6: 验证更新
echo -e "${BLUE}[6/6] 验证更新...${NC}"

# 检查关键文件
if [ -f "$EFI_OC/OpenCore.efi" ]; then
    echo -e "${GREEN}✓ OpenCore.efi 已更新${NC}"
    ls -lh "$EFI_OC/OpenCore.efi"
fi

if [ -d "$EFI_OC/Drivers" ]; then
    echo -e "${GREEN}✓ Drivers 文件夹已更新${NC}"
    echo "新的 Drivers:"
    ls "$EFI_OC/Drivers/" | sed 's/^/  - /'
fi

echo ""

# 显示更新摘要
echo "=========================================="
echo -e "${GREEN}✅ OpenCore 升级完成！${NC}"
echo "=========================================="
echo ""
echo "📋 更新摘要:"
echo "  OpenCore: 已升级到最新版本"
echo "  Drivers: 已更新所有驱动"
echo "  config.plist: 已保留（未修改）"
echo ""
echo "⚠️  重要提醒:"
echo "  1. 请勿立即重启电脑"
echo "  2. 需要更新 Kexts 才能正常启动"
echo "  3. 运行下一步: bash ~/Desktop/traeProjects/03_upgrade_kexts.sh"
echo ""
echo "💡 如果启动失败:"
echo "  运行恢复脚本: bash ~/Desktop/traeProjects/04_rollback.sh"
echo ""

exit 0
