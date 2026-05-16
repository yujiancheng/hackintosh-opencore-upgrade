#!/bin/bash
# ===========================================
# 黑苹果 OpenCore 升级 - 软件包下载脚本
# ===========================================
# 功能: 自动下载所有最新版本的 OpenCore 和 Kexts
# 下载位置: ~/Downloads/Hackintosh_Upgrade/
# ===========================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 下载目录
DOWNLOAD_DIR="$HOME/Downloads/Hackintosh_Upgrade"

echo "=========================================="
echo "📥 软件包下载工具"
echo "=========================================="
echo ""

# 创建下载目录
echo -e "${BLUE}[1/5] 创建下载目录...${NC}"
mkdir -p "$DOWNLOAD_DIR"
cd "$DOWNLOAD_DIR"
echo "下载目录: $DOWNLOAD_DIR"
echo ""

# 步骤 1: 下载 OpenCore
echo -e "${BLUE}[2/5] 下载 OpenCore 1.0.7...${NC}"
if [ -f "OpenCore-1.0.7-RELEASE.zip" ]; then
    echo "✓ OpenCore 已经下载"
else
    echo "正在下载 OpenCore..."
    curl -L -o "OpenCore-1.0.7-RELEASE.zip" \
        "https://github.com/acidanthera/OpenCorePkg/releases/download/1.0.7/OpenCore-1.0.7-RELEASE.zip" \
        --progress-bar
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ OpenCore 下载成功${NC}"
    else
        echo -e "${RED}✗ OpenCore 下载失败${NC}"
        exit 1
    fi
fi
echo ""

# 步骤 2: 下载 Kexts
echo -e "${BLUE}[3/5] 下载 Kexts 驱动...${NC}"

# Lilu.kext
echo "  下载 Lilu.kext..."
if [ -f "Lilu-v1.7.0-RELEASE.zip" ] || [ -d "Lilu.kext" ]; then
    echo "    ✓ Lilu 已存在"
else
    curl -L -o "Lilu-v1.7.0-RELEASE.zip" \
        "https://github.com/acidanthera/Lilu/releases/download/v1.7.0/Lilu-v1.7.0-RELEASE.zip" \
        --progress-bar
    echo "    ✓ Lilu 下载成功"
fi

# WhateverGreen.kext
echo "  下载 WhateverGreen.kext..."
if [ -f "WhateverGreen-v1.6.5-RELEASE.zip" ] || [ -d "WhateverGreen.kext" ]; then
    echo "    ✓ WhateverGreen 已存在"
else
    curl -L -o "WhateverGreen-v1.6.5-RELEASE.zip" \
        "https://github.com/acidanthera/WhateverGreen/releases/download/v1.6.5/WhateverGreen-v1.6.5-RELEASE.zip" \
        --progress-bar
    echo "    ✓ WhateverGreen 下载成功"
fi

# AppleALC.kext
echo "  下载 AppleALC.kext..."
if [ -f "AppleALC-v1.9.0-RELEASE.zip" ] || [ -d "AppleALC.kext" ]; then
    echo "    ✓ AppleALC 已存在"
else
    curl -L -o "AppleALC-v1.9.0-RELEASE.zip" \
        "https://github.com/acidanthera/AppleALC/releases/download/v1.9.0/AppleALC-v1.9.0-RELEASE.zip" \
        --progress-bar
    echo "    ✓ AppleALC 下载成功"
fi

# VirtualSMC.kext
echo "  下载 VirtualSMC.kext..."
if [ -f "VirtualSMC-v1.3.2-RELEASE.zip" ] || [ -d "VirtualSMC.kext" ]; then
    echo "    ✓ VirtualSMC 已存在"
else
    curl -L -o "VirtualSMC-v1.3.2-RELEASE.zip" \
        "https://github.com/acidanthera/VirtualSMC/releases/download/v1.3.2/VirtualSMC-v1.3.2-RELEASE.zip" \
        --progress-bar
    echo "    ✓ VirtualSMC 下载成功"
fi

# NVMeFix.kext
echo "  下载 NVMeFix.kext..."
if [ -f "NVMeFix-v1.1.0-RELEASE.zip" ] || [ -d "NVMeFix.kext" ]; then
    echo "    ✓ NVMeFix 已存在"
else
    curl -L -o "NVMeFix-v1.1.0-RELEASE.zip" \
        "https://github.com/acidanthera/NVMeFix/releases/download/v1.1.0/NVMeFix-v1.1.0-RELEASE.zip" \
        --progress-bar
    echo "    ✓ NVMeFix 下载成功"
fi

# CPUFriend
echo "  下载 CPUFriend..."
if [ -f "CPUFriend-v1.2.6-RELEASE.zip" ] || [ -d "CPUFriend.kext" ]; then
    echo "    ✓ CPUFriend 已存在"
else
    curl -L -o "CPUFriend-v1.2.6-RELEASE.zip" \
        "https://github.com/acidanthera/CPUFriend/releases/download/v1.2.6/CPUFriend-v1.2.6-RELEASE.zip" \
        --progress-bar
    echo "    ✓ CPUFriend 下载成功"
fi

echo -e "${GREEN}✓ 所有 Kexts 下载完成${NC}"
echo ""

# 步骤 3: 下载工具软件
echo -e "${BLUE}[4/5] 下载工具软件...${NC}"

# ProperTree
echo "  下载 ProperTree..."
if [ -d "ProperTree" ]; then
    echo "    ✓ ProperTree 已存在"
else
    curl -L -o "ProperTree.zip" \
        "https://github.com/corpnewt/ProperTree/archive/refs/heads/master.zip" \
        --progress-bar
    unzip -q ProperTree.zip
    mv ProperTree-master ProperTree
    echo "    ✓ ProperTree 下载成功"
fi

echo -e "${GREEN}✓ 工具软件下载完成${NC}"
echo ""

# 步骤 4: 解压所有文件
echo -e "${BLUE}[5/5] 解压所有文件...${NC}"

# 解压 OpenCore
if [ -d "X64" ]; then
    echo "  ✓ OpenCore 已解压"
else
    unzip -q OpenCore-1.0.7-RELEASE.zip
    echo "  ✓ OpenCore 解压成功"
fi

# 解压 Kexts
for zip_file in *.zip; do
    if [ -f "$zip_file" ]; then
        echo "  解压 $zip_file..."
        unzip -q -o "$zip_file" 2>/dev/null || true
    fi
done

echo -e "${GREEN}✓ 所有文件解压完成${NC}"
echo ""

# 显示下载内容
echo "=========================================="
echo "📦 下载完成！"
echo "=========================================="
echo ""
echo "下载位置: $DOWNLOAD_DIR"
echo ""
echo "已下载文件:"
ls -lh "$DOWNLOAD_DIR/" | grep -E "^d|^-" | grep -v "^total"
echo ""

# 显示 Kexts 列表
echo "Kexts 列表:"
ls -d "$DOWNLOAD_DIR/"*.kext 2>/dev/null | xargs -I {} basename {} | sed 's/^/  ✓ /'
echo ""

echo "=========================================="
echo -e "${GREEN}✅ 软件包准备完成！${NC}"
echo "=========================================="
echo ""
echo "下一步:"
echo "1. 运行备份脚本: bash ~/Desktop/traeProjects/01_backup_efi.sh"
echo "2. 运行升级脚本: bash ~/Desktop/traeProjects/02_upgrade_opencore.sh"
echo ""

exit 0
