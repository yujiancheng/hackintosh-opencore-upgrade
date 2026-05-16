#!/bin/bash
# ===========================================
# 黑苹果 OpenCore 升级 - 系统验证脚本
# ===========================================
# 功能: 验证升级后的系统状态和功能
# ===========================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo "=========================================="
echo "🔍 系统验证工具"
echo "=========================================="
echo ""

# 步骤 1: 检查 OpenCore 版本
echo -e "${BLUE}[1/7] 检查 OpenCore 版本...${NC}"

EFI_MOUNT="/Volumes/EFI"
OC_DIR="$EFI_MOUNT/EFI/OC"

if [ -f "$OC_DIR/OpenCore.efi" ]; then
    echo -e "${GREEN}✓ OpenCore.efi 已安装${NC}"
    
    # 获取文件日期
    FILE_DATE=$(stat -f "%Sm" -t "%Y-%m-%d %H:%M:%S" "$OC_DIR/OpenCore.efi" 2>/dev/null || stat -c "%y" "$OC_DIR/OpenCore.efi" 2>/dev/null)
    echo "  安装日期: $FILE_DATE"
    
    FILE_SIZE=$(ls -lh "$OC_DIR/OpenCore.efi" | awk '{print $5}')
    echo "  文件大小: $FILE_SIZE"
else
    echo -e "${RED}✗ OpenCore.efi 未找到${NC}"
fi

echo ""

# 步骤 2: 检查 Kexts 状态
echo -e "${BLUE}[2/7] 检查 Kexts 状态...${NC}"

KEXTS_DIR="$OC_DIR/Kexts"

if [ -d "$KEXTS_DIR" ]; then
    echo -e "${GREEN}✓ Kexts 文件夹存在${NC}"
    echo ""
    echo "已安装的 Kexts:"
    ls "$KEXTS_DIR/" | grep "\.kext$" | while read kext; do
        SIZE=$(ls -lh "$KEXTS_DIR/$kext" 2>/dev/null | awk '{print $5}')
        echo "  ✓ $kext ($SIZE)"
    done
else
    echo -e "${RED}✗ Kexts 文件夹未找到${NC}"
fi

echo ""

# 步骤 3: 检查内核扩展加载状态
echo -e "${BLUE}[3/7] 检查内核扩展...${NC}"

echo "正在检查已加载的内核扩展..."

# 检查关键 Kexts 是否已加载
KEXTS_TO_CHECK=("Lilu" "WhateverGreen" "AppleALC" "SMC" "CPUFriend")

for kext in "${KEXTS_TO_CHECK[@]}"; do
    if kextstat | grep -q "$kext"; then
        echo -e "  ${GREEN}✓${NC} $kext - 已加载"
    else
        echo -e "  ${YELLOW}⚠${NC} $kext - 未加载（可能需要重启）"
    fi
done

echo ""

# 步骤 4: 检查系统信息
echo -e "${BLUE}[4/7] 检查系统信息...${NC}"

echo "macOS 版本:"
sw_vers | grep -E "ProductName|ProductVersion|BuildVersion" | sed 's/^/  /'

echo ""
echo "内核信息:"
uname -r | sed 's/^/  Kernel: /'

echo ""

# 步骤 5: 检查硬件支持
echo -e "${BLUE}[5/7] 检查硬件支持...${NC}"

echo "显卡:"
if system_profiler SPDisplaysDataType | grep -q "AMD"; then
    GPU=$(system_profiler SPDisplaysDataType | grep "Chipset Model" | head -1 | awk -F': ' '{print $2}')
    echo -e "  ${GREEN}✓${NC} AMD 显卡: $GPU"
else
    echo -e "  ${YELLOW}⚠${NC} 未检测到 AMD 显卡"
fi

echo ""
echo "音频:"
if system_profiler SPAudioDataType | grep -q "Output Devices"; then
    echo -e "  ${GREEN}✓${NC} 音频设备已检测"
    system_profiler SPAudioDataType | grep "Output Device" | head -1 | sed 's/^/    /'
else
    echo -e "  ${YELLOW}⚠${NC} 音频设备可能有问题"
fi

echo ""
echo "网络:"
if ifconfig en0 2>/dev/null | grep -q "status: active"; then
    echo -e "  ${GREEN}✓${NC} 网络已连接"
    ifconfig en0 | grep "inet " | awk '{print "    IP: " $2}'
else
    echo -e "  ${YELLOW}⚠${NC} 网络未连接"
fi

echo ""

# 步骤 6: 检查启动参数
echo -e "${BLUE}[6/7] 检查启动参数...${NC}"

echo "NVRAM 启动参数:"
nvram -x -p | grep "boot-args" | sed 's/^/  /'

echo ""
echo "SIP 状态:"
if csrutil status | grep -q "enabled"; then
    echo -e "  ${GREEN}✓${NC} SIP 已启用"
else
    echo -e "  ${YELLOW}⚠${NC} SIP 已禁用"
fi

echo ""

# 步骤 7: 生成报告
echo -e "${BLUE}[7/7] 生成验证报告...${NC}"

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
REPORT_FILE="$HOME/Hackintosh_Upgrade_Report_$TIMESTAMP.txt"

cat > "$REPORT_FILE" << 'EOF'
========================================
黑苹果升级验证报告
========================================

系统信息:
EOF

echo "系统版本: $(sw_vers -productVersion) $(sw_vers -buildVersion)" >> "$REPORT_FILE"
echo "内核版本: $(uname -r)" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "OpenCore 信息:" >> "$REPORT_FILE"
ls -lh "$OC_DIR/OpenCore.efi" 2>/dev/null | awk '{print "  " $9 ": " $5 " (" $6 " " $7 " " $8 ")"}' >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "已安装的 Kexts:" >> "$REPORT_FILE"
ls "$KEXTS_DIR/" 2>/dev/null | grep "\.kext$" | sed 's/^/  - /' >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "硬件状态:" >> "$REPORT_FILE"
system_profiler SPDisplaysDataType | grep "Chipset Model" | head -1 | awk -F': ' '{print "  显卡: " $2}' >> "$REPORT_FILE"
system_profiler SPAudioDataType | grep "Output Device" | head -1 | sed 's/^/  音频: /' >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"

echo "========================================" >> "$REPORT_FILE"

echo -e "${GREEN}✓ 报告已生成: $REPORT_FILE${NC}"
echo ""

echo "=========================================="
echo -e "${GREEN}✅ 系统验证完成！${NC}"
echo "=========================================="
echo ""

# 最终建议
echo "💡 建议:"
echo "  1. 如果所有检查都通过，系统应该正常工作"
echo "  2. 如果有警告项，请密切关注系统表现"
echo "  3. 建议重启一次以确保所有更改生效"
echo "  4. 验证 Windows 双系统是否正常"
echo ""

read -p "是否需要查看完整报告？(y/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    cat "$REPORT_FILE"
fi

echo ""
echo "✅ 验证完成！"

exit 0
