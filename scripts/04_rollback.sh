#!/bin/bash
# ===========================================
# 黑苹果 OpenCore 升级 - 回退脚本
# ===========================================
# 功能: 一键恢复到升级前的状态
# 支持: 完整回退 OpenCore 和 Kexts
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
EFI_OC="$EFI_MOUNT/EFI/OC"
OC_KEXTS="$EFI_OC/Kexts"

echo "=========================================="
echo "🔄 OpenCore 回退工具"
echo "=========================================="
echo ""

echo -e "${YELLOW}⚠️  警告：此操作将恢复到升级前的状态${NC}"
echo ""

# 检查是否以管理员权限运行
if [ "$EUID" -ne 0 ]; then
    echo -e "${YELLOW}⚠️  提示: 需要管理员权限${NC}"
fi

# 查找最新的备份
echo -e "${BLUE}[1/4] 查找备份文件...${NC}"

# 查找 OpenCore 备份
OC_BACKUP=$(ls -dt "$HOME"/EFI_Backup_OpenCore_* 2>/dev/null | head -n1)
KEXTS_BACKUP=$(ls -dt "$HOME"/EFI_Backup_Kexts_* 2>/dev/null | head -n1)
EFI_BACKUP=$(ls -dt "$HOME"/EFI_Backup_*/EFI 2>/dev/null | head -n1 | sed 's|/EFI$||')

echo "找到的备份:"
[ -n "$OC_BACKUP" ] && echo "  ✓ OpenCore 备份: $OC_BACKUP"
[ -n "$KEXTS_BACKUP" ] && echo "  ✓ Kexts 备份: $KEXTS_BACKUP"
[ -n "$EFI_BACKUP" ] && echo "  ✓ 完整 EFI 备份: $EFI_BACKUP"

if [ -z "$OC_BACKUP" ] && [ -z "$KEXTS_BACKUP" ] && [ -z "$EFI_BACKUP" ]; then
    echo ""
    echo -e "${RED}✗ 未找到任何备份文件${NC}"
    echo ""
    echo "请确保已运行备份脚本："
    echo "bash ~/Desktop/traeProjects/01_backup_efi.sh"
    exit 1
fi

echo ""

# 步骤 2: 挂载 EFI 分区
echo -e "${BLUE}[2/4] 挂载 EFI 分区...${NC}"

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

echo ""

# 步骤 3: 询问确认
echo -e "${BLUE}[3/4] 确认回退操作...${NC}"

echo ""
echo "=========================================="
echo -e "${YELLOW}⚠️  即将执行以下操作：${NC}"
echo "=========================================="
echo ""

if [ -n "$EFI_BACKUP" ]; then
    echo "选项 1: 完整回退（推荐）"
    echo "  从 $EFI_BACKUP 恢复整个 EFI 分区"
    echo "  将覆盖所有 OpenCore 配置和 Kexts"
    echo ""
fi

if [ -n "$OC_BACKUP" ]; then
    echo "选项 2: 仅回退 OpenCore"
    echo "  从 $OC_BACKUP 恢复 OpenCore 配置"
    echo ""
fi

if [ -n "$KEXTS_BACKUP" ]; then
    echo "选项 3: 仅回退 Kexts"
    echo "  从 $KEXTS_BACKUP 恢复 Kexts"
    echo ""
fi

echo "=========================================="
echo ""

read -p "请选择回退选项 [1/2/3/q(退出)]: " choice
echo ""

case $choice in
    1)
        if [ -z "$EFI_BACKUP" ]; then
            echo -e "${RED}✗ 未找到完整 EFI 备份${NC}"
            exit 1
        fi
        
        echo -e "${YELLOW}执行完整回退...${NC}"
        
        # 备份当前的
        sudo cp -R "$EFI_MOUNT/EFI" "$EFI_MOUNT/EFI_backup_current"
        
        # 恢复备份
        sudo rm -rf "$EFI_MOUNT/EFI"
        sudo cp -R "$EFI_BACKUP" "$EFI_MOUNT/EFI"
        
        echo -e "${GREEN}✓ 完整回退完成${NC}"
        echo "已备份当前状态到: $EFI_MOUNT/EFI_backup_current"
        ;;
        
    2)
        if [ -z "$OC_BACKUP" ]; then
            echo -e "${RED}✗ 未找到 OpenCore 备份${NC}"
            exit 1
        fi
        
        echo -e "${YELLOW}执行 OpenCore 回退...${NC}"
        
        # 备份当前的
        sudo mv "$EFI_OC" "$EFI_OC_backup_current"
        
        # 恢复备份
        sudo cp -R "$OC_BACKUP" "$EFI_OC"
        
        echo -e "${GREEN}✓ OpenCore 回退完成${NC}"
        echo "已备份当前状态到: $EFI_OC_backup_current"
        ;;
        
    3)
        if [ -z "$KEXTS_BACKUP" ]; then
            echo -e "${RED}✗ 未找到 Kexts 备份${NC}"
            exit 1
        fi
        
        echo -e "${YELLOW}执行 Kexts 回退...${NC}"
        
        # 备份当前的
        sudo mv "$OC_KEXTS" "$OC_KEXTS_backup_current"
        
        # 恢复备份
        sudo cp -R "$KEXTS_BACKUP" "$OC_KEXTS"
        
        echo -e "${GREEN}✓ Kexts 回退完成${NC}"
        echo "已备份当前状态到: $OC_KEXTS_backup_current"
        ;;
        
    q|Q)
        echo "退出回退操作"
        exit 0
        ;;
        
    *)
        echo -e "${RED}✗ 无效选项${NC}"
        exit 1
        ;;
esac

echo ""

# 步骤 4: 验证回退
echo -e "${BLUE}[4/4] 验证回退...${NC}"

if [ -d "$EFI_OC" ]; then
    echo -e "${GREEN}✓ OpenCore 配置已恢复${NC}"
    echo "恢复的文件:"
    ls -lh "$EFI_OC/" | grep -E "^d|^-" | grep -v "^total" | head -10 | awk '{print "  " $9}'
fi

if [ -d "$OC_KEXTS" ]; then
    echo ""
    echo "Kexts 已恢复:"
    ls "$OC_KEXTS/" | grep "\.kext$" | sed 's/^/  - /'
fi

echo ""
echo "=========================================="
echo -e "${GREEN}✅ 回退操作完成！${NC}"
echo "=========================================="
echo ""
echo "⚠️  重要提醒:"
echo "  1. 请立即重启电脑"
echo "  2. 观察是否能正常启动"
echo "  3. 如果仍有问题，可能需要重置 NVRAM"
echo ""
echo "重置 NVRAM 方法:"
echo "  重启电脑，开机时按住 Command+Option+P+R"
echo "  听到第二次启动声音后松开"
echo ""

exit 0
