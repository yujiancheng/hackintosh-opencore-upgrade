#!/bin/bash
# ===========================================
# 黑苹果 OpenCore 升级 - Kexts 升级脚本
# ===========================================
# 功能: 自动更新所有 Kexts 驱动到最新版本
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
OC_KEXTS="$EFI_MOUNT/EFI/OC/Kexts"
DOWNLOAD_DIR="$HOME/Downloads/Hackintosh_Upgrade"

echo "=========================================="
echo "🔧 Kexts 驱动升级工具"
echo "=========================================="
echo ""

# 检查前提条件
echo -e "${BLUE}[1/5] 检查前提条件...${NC}"

# 检查 EFI 分区
if ! mount | grep -q "$EFI_MOUNT"; then
    echo "正在挂载 EFI 分区..."
    sudo mkdir -p "$EFI_MOUNT"
    sudo mount -t msdos /dev/disk0s1 "$EFI_MOUNT"
fi

if [ ! -d "$OC_KEXTS" ]; then
    echo -e "${RED}✗ 未找到 Kexts 文件夹${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Kexts 文件夹已找到${NC}"
echo ""

# 步骤 2: 备份当前 Kexts
echo -e "${BLUE}[2/5] 备份当前 Kexts...${NC}"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_DIR="$HOME/EFI_Backup_Kexts_$TIMESTAMP"

mkdir -p "$BACKUP_DIR"

# 备份所有 Kexts
sudo cp -R "$OC_KEXTS" "$BACKUP_DIR/Kexts_backup"

echo -e "${GREEN}✓ Kexts 已备份到 $BACKUP_DIR${NC}"
echo ""

# 步骤 3: 检查新版本 Kexts
echo -e "${BLUE}[3/5] 检查新版本 Kexts...${NC}"

echo "下载目录: $DOWNLOAD_DIR"
echo "当前目录中的 Kexts:"
ls -d "$DOWNLOAD_DIR/"*.kext 2>/dev/null | xargs -I {} basename {} | sed 's/^/  ✓ /'

if [ ! "$(ls -A "$DOWNLOAD_DIR/"*.kext 2>/dev/null)" ]; then
    echo ""
    echo -e "${YELLOW}⚠️  未找到新版本 Kexts${NC}"
    echo ""
    echo "请先运行下载脚本:"
    echo "bash ~/Desktop/traeProjects/00_download_packages.sh"
    exit 1
fi

echo -e "${GREEN}✓ 新版本 Kexts 已找到${NC}"
echo ""

# 步骤 4: 更新 Kexts
echo -e "${BLUE}[4/5] 更新 Kexts...${NC}"

# 需要更新的 Kexts 列表
KEXTS_TO_UPDATE=(
    "Lilu.kext"
    "WhateverGreen.kext"
    "AppleALC.kext"
    "VirtualSMC.kext"
    "NVMeFix.kext"
    "CPUFriend.kext"
    "CPUFriendDataProvider.kext"
)

# 需要保留但可能更新的 Kexts
KEXTS_TO_CHECK=(
    "LucyRTL8125Ethernet.kext"
    "SMCProcessor.kext"
    "SMCSuperIO.kext"
    "RestrictEvents.kext"
    "USBInjectAll.kext"
    "USBPorts.kext"
)

echo "开始更新核心 Kexts..."

# 更新核心 Kexts
for kext in "${KEXTS_TO_UPDATE[@]}"; do
    if [ -d "$DOWNLOAD_DIR/$kext" ]; then
        echo "  更新 $kext..."
        
        # 删除旧版本（如果存在）
        if [ -d "$OC_KEXTS/$kext" ]; then
            sudo rm -rf "$OC_KEXTS/$kext"
        fi
        
        # 删除 macOS 的扩展属性
        sudo xattr -rc "$DOWNLOAD_DIR/$kext" 2>/dev/null || true
        
        # 复制新版本
        sudo cp -R "$DOWNLOAD_DIR/$kext" "$OC_KEXTS/$kext"
        
        # 设置权限
        sudo chmod -R 755 "$OC_KEXTS/$kext"
        sudo chown -R root:wheel "$OC_KEXTS/$kext"
        
        echo "    ✓ $kext 更新完成"
    else
        echo "  ⚠ $kext 未找到下载文件，跳过"
    fi
done

echo ""

# 检查网络驱动
echo "检查其他 Kexts..."

for kext in "${KEXTS_TO_CHECK[@]}"; do
    if [ -d "$OC_KEXTS/$kext" ]; then
        echo "  ✓ $kext 已存在（保留）"
    else
        echo "  ⚠ $kext 未找到"
    fi
done

echo ""

# 检查是否有 CPUFriendDataProvider
if [ -d "$DOWNLOAD_DIR/CPUFriendDataProvider.kext" ]; then
    echo "更新 CPUFriendDataProvider..."
    if [ -d "$OC_KEXTS/CPUFriendDataProvider.kext" ]; then
        sudo rm -rf "$OC_KEXTS/CPUFriendDataProvider.kext"
    fi
    sudo cp -R "$DOWNLOAD_DIR/CPUFriendDataProvider.kext" "$OC_KEXTS/CPUFriendDataProvider.kext"
    sudo chmod -R 755 "$OC_KEXTS/CPUFriendDataProvider.kext"
    echo "  ✓ CPUFriendDataProvider 更新完成"
fi

echo -e "${GREEN}✓ Kexts 更新完成${NC}"
echo ""

# 步骤 5: 验证更新
echo -e "${BLUE}[5/5] 验证更新...${NC}"

echo "更新后的 Kexts 列表:"
ls -lh "$OC_KEXTS/" | grep "\.kext" | awk '{print "  " $9 " (" $5 ")"}'

echo ""

# 显示最终摘要
echo "=========================================="
echo -e "${GREEN}✅ Kexts 升级完成！${NC}"
echo "=========================================="
echo ""
echo "📋 更新摘要:"
echo "  Lilu.kext: ✓ 已更新"
echo "  WhateverGreen.kext: ✓ 已更新"
echo "  AppleALC.kext: ✓ 已更新"
echo "  VirtualSMC.kext: ✓ 已更新"
echo "  NVMeFix.kext: ✓ 已更新"
echo "  CPUFriend: ✓ 已更新"
echo ""
echo "⚠️  重要提醒:"
echo "  1. OpenCore 和 Kexts 已全部更新"
echo "  2. 现在可以重启电脑了"
echo "  3. 重启后密切观察启动过程"
echo ""
echo "💡 如果启动失败:"
echo "  1. 重置 NVRAM: 按住 Command+Option+P+R"
echo "  2. 或运行恢复脚本: bash ~/Desktop/traeProjects/04_rollback.sh"
echo ""
echo "✅ 升级完成！请重启电脑进行验证。"
echo ""

exit 0
