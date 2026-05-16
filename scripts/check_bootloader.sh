#!/bin/bash
# 检查黑苹果引导工具脚本
# 执行方法: bash check_bootloader.sh

echo "=========================================="
echo "黑苹果引导工具检查脚本"
echo "=========================================="
echo ""

# 检查 EFI 分区挂载状态
echo "1. 检查 EFI 分区..."
EFI_MOUNT="/Volumes/EFI"
if [ -d "$EFI_MOUNT" ]; then
    echo "   ✓ EFI 分区已挂载"
else
    echo "   → 尝试挂载 EFI 分区..."
    sudo mkdir -p "$EFI_MOUNT"
    sudo mount -t msdos /dev/disk0s1 "$EFI_MOUNT"
    if [ $? -eq 0 ]; then
        echo "   ✓ EFI 分区挂载成功"
    else
        echo "   ✗ EFI 分区挂载失败"
        echo "   请手动执行: sudo mount -t msdos /dev/disk0s1 /Volumes/EFI"
        exit 1
    fi
fi

echo ""
echo "2. 检查 EFI 文件夹结构..."
echo "   EFI 目录内容:"
ls -la "$EFI_MOUNT/EFI/" 2>/dev/null | head -20

echo ""
echo "3. 检查引导工具..."

# 检查 OpenCore
if [ -d "$EFI_MOUNT/EFI/OC" ]; then
    echo ""
    echo "=========================================="
    echo "🎉 检测到: OpenCore"
    echo "=========================================="
    
    if [ -f "$EFI_MOUNT/EFI/OC/config.plist" ]; then
        echo "   ✓ config.plist 存在"
    fi
    
    # 检查 OpenCore 版本
    if [ -f "$EFI_MOUNT/EFI/BOOT/BOOTx64.efi" ] || [ -f "$EFI_MOUNT/EFI/OC/OpenCore.efi" ]; then
        echo "   ✓ OpenCore EFI 文件存在"
    fi
    
    # 列出驱动
    if [ -d "$EFI_MOUNT/EFI/OC/Drivers" ]; then
        echo ""
        echo "   Drivers 文件夹内容:"
        ls "$EFI_MOUNT/EFI/OC/Drivers/" | sed 's/^/      /'
    fi
    
    # 列出 Kexts
    if [ -d "$EFI_MOUNT/EFI/OC/Kexts" ]; then
        echo ""
        echo "   Kexts 文件夹内容:"
        ls "$EFI_MOUNT/EFI/OC/Kexts/" | sed 's/^/      /'
    fi
    
    echo ""
    echo "   OpenCore 目录结构:"
    find "$EFI_MOUNT/EFI/OC" -maxdepth 1 -type d | sed 's/^/      /'
    
# 检查 Clover
elif [ -d "$EFI_MOUNT/EFI/CLOVER" ]; then
    echo ""
    echo "=========================================="
    echo "🎉 检测到: Clover"
    echo "=========================================="
    
    if [ -f "$EFI_MOUNT/EFI/CLOVER/config.plist" ]; then
        echo "   ✓ config.plist 存在"
    fi
    
    # 列出 Kexts
    if [ -d "$EFI_MOUNT/EFI/CLOVER/kexts" ]; then
        echo ""
        echo "   Kexts 文件夹内容:"
        ls "$EFI_MOUNT/EFI/CLOVER/kexts/" | sed 's/^/      /'
    fi
    
else
    echo ""
    echo "=========================================="
    echo "⚠️  未检测到标准引导工具"
    echo "=========================================="
    echo "   请检查 EFI 目录内容"
fi

echo ""
echo "4. 检查配置文件详情..."
if [ -f "$EFI_MOUNT/EFI/OC/config.plist" ]; then
    echo "   OpenCore config.plist 位置: $EFI_MOUNT/EFI/OC/config.plist"
    echo "   (需要使用 ProperTree 或 OpenCore Configurator 打开查看)"
elif [ -f "$EFI_MOUNT/EFI/CLOVER/config.plist" ]; then
    echo "   Clover config.plist 位置: $EFI_MOUNT/EFI/CLOVER/config.plist"
fi

echo ""
echo "=========================================="
echo "检查完成！"
echo "=========================================="
