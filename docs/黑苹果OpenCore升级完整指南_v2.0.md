# 黑苹果 OpenCore 升级完整指南 v2.0

> **基于 macOS Monterey 12.5.1 → macOS 15 Sequoia 升级实战经验
> **日期**: 2026-05-16
> **系统环境**: Intel i9 + AMD RX 6600 + OpenCore 1.0.7

---

## 📋 目录

1. [背景与目标](#背景与目标)
2. [系统诊断](#系统诊断)
3. [升级前准备](#升级前准备)
4. [升级流程](#升级流程)
5. [遇到的问题及解决方案](#遇到的问题及解决方案)
6. [Windows 辅助排错](#windows-辅助排错)
7. [经验教训与最佳实践](#经验教训与最佳实践)
8. [附录：脚本工具集](#附录脚本工具集)

---

## 一、背景与目标

### 1.1 原始系统状态

- **macOS 版本**: Monterey 12.5.1 (2022年)
- **OpenCore 版本**: ~0.8.x (2022年9月部署)
- **运行时间**: 约4年未更新
- **Kexts 版本**: 大部分为2022年旧版本

### 1.2 升级目标

1. OpenCore 0.8.x → **1.0.7** (最新稳定版)
2. 所有核心 Kexts 升级到最新版本
3. 支持最新 macOS 15 Sequoia
4. 保持系统稳定性和双系统引导

### 1.3 硬件配置

| 组件 | 型号 | 状态 |
|------|------|------|
| CPU | Intel Core i9 | ✅ 支持 |
| 显卡 | AMD Radeon RX 6600 (8GB) | ✅ Metal 支持 |
| 有线网卡 | Realtek RTL8125B (2.5Gbps) | ✅ LucyRTL8125 |
| 无线网卡 | Broadcom (推测) | ⚠️ 需 AirportBrcmFixup |
| 声卡 | Realtek ALC (推测) | ✅ AppleALC |
| 存储 | NVMe SSD 500GB | ✅ |
| 内存 | 32GB | ✅ |
| 双系统 | Windows 10 Pro x64 | ✅ |

---

## 二、系统诊断

### 2.1 引导工具检查

使用 `check_bootloader.sh` 脚本确认：
- **引导工具**: OpenCore (非 Clover)
- **EFI 分区**: disk0s1 (209.7 MB)
- **配置文件**: `/Volumes/EFI/EFI/OC/config.plist`
- **文件创建时间**: 2022年9月

### 2.2 已安装 Kexts 清单

**核心驱动 (7个 - 需更新)**:
```
✅ Lilu.kext              - 基础库（必选）
✅ WhateverGreen.kext      - AMD 显卡驱动
✅ AppleALC.kext          - 声卡驱动
✅ VirtualSMC.kext        - SMC 模拟
✅ NVMeFix.kext           - NVMe SSD 修复
✅ CPUFriend.kext         - CPU 电源管理
✅ CPUFriendDataProvider.kext - CPU 数据提供者
```

**网络与 USB (3个 - 保留)**:
```
✅ LucyRTL8125Ethernet.kext - Realtek 2.5G 网卡
✅ USBPorts.kext           - USB 端口定制
✅ USBInjectAll.kext       - USB 注入
```

**其他 (3个 - 保留)**:
```
✅ RestrictEvents.kext     - 事件限制
✅ SMCProcessor.kext       - CPU 温度监控
✅ SMCSuperIO.kext          - IO 控制器
```

### 2.3 诊断命令

```bash
# 检查引导工具
bash ~/Desktop/traeProjects/check_bootloader.sh

# 检查 Kexts 加载状态
kextstat | grep -i "lilu\|whatever\|applealc\|virtual"

# 检查系统版本
sw_vers

# 检查磁盘空间
df -h /
```

---

## 三、升级前准备

### 3.1 四层备份机制 (必须！)

```
第一层：~/Desktop/traeProjects/EFI_Backup_[timestamp]/
       └─ 完整 EFI 分区原始副本

第二层：~/Desktop/traeProjects/EFI_Backup_OpenCore_[timestamp]/
       └─ OpenCore 核心文件和配置

第三层：~/Desktop/traeProjects/EFI_Backup_Kexts_[timestamp]/
       └─ 所有内核扩展驱动

第四层：/Volumes/EFI/EFI_backup_current/
       └─ 当前状态实时备份
```

### 3.2 下载清单

**OpenCore**:
- OpenCore 1.0.7 (2026年3月发布)

**核心 Kexts (最新稳定版)**:
- Lilu v1.7.0+
- WhateverGreen v1.6.9+
- AppleALC v1.9.2+
- VirtualSMC v1.3.2+
- NVMeFix v1.1.0+
- CPUFriend v1.2.6+

**Wi-Fi 驱动 (重要！)**:
- AirportBrcmFixup v2.2.0+ (Broadcom 无线网卡必需)

**工具软件**:
- ProperTree (config.plist 编辑器)

### 3.3 关键提醒

⚠️ **重要**: 升级 OpenCore 后，**必须**：
1. ✅ 检查并更新 config.plist (对比 Sample.plist)
2. ✅ 确认所有 Kexts 支持目标 macOS 版本
3. ✅ Wi-Fi 用户必须安装 AirportBrcmFixup
4. ✅ 保持网线连接（以防 Wi-Fi 驱动不兼容）

---

## 四、升级流程

### 4.1 推荐升级路径

**方案 A：完全重新配置 (最稳妥)** - 适用于跨多个大版本升级
```
1. 备份当前 EFI
2. 下载 OpenCore 完整包
3. 使用新的 Sample.plist 作为模板
4. 重新配置所有参数
5. 逐步测试
```

**方案 B：渐进式升级 (推荐)** - 适用于同代升级
```
1. 备份当前 EFI
2. 替换 OpenCore 二进制文件 (保持 config.plist 不变)
3. 更新 Kexts
4. 验证启动
5. 升级 macOS
```

### 4.2 详细步骤

#### 阶段 1：备份 (必须)

```bash
# 创建备份目录
mkdir -p ~/Desktop/traeProjects
cd ~/Desktop/traeProjects

# 运行备份脚本
bash 01_backup_efi.sh
```

#### 阶段 2：下载软件包

```bash
bash 00_download_packages.sh
```

#### 阶段 3：升级 OpenCore

```bash
bash 02_upgrade_opencore.sh
```

**升级内容**:
- OpenCore.efi (主引导文件)
- BOOTx64.efi (启动文件)
- Drivers/*.efi (启动驱动)
- **config.plist (保留，但需检查！)**

#### 阶段 4：更新 Kexts

```bash
bash 03_upgrade_kexts.sh
```

**更新内容**:
- Lilu.kext
- WhateverGreen.kext
- AppleALC.kext
- VirtualSMC.kext
- NVMeFix.kext
- CPUFriend.kext
- **AirportBrcmFixup.kext (新增！)**

#### 阶段 5：检查 config.plist

**必须使用 ProperTree 检查**:

```bash
# 下载 ProperTree
open https://github.com/corpnewt/ProperTree

# 使用 ProperTree 打开 config.plist
open -a ProperTree /Volumes/EFI/EFI/OC/config.plist

# 对比 OpenCore 包中的 Sample.plist
# 检查以下关键项：
# - NVRAM 设置
# - UEFI 协议设置
# - 启动参数
# - Kexts 加载顺序
```

#### 阶段 6：重启验证

```bash
# 重启电脑
sudo reboot

# 重置 NVRAM (重要！)
# 启动时按住 Command + Option + P + R
# 直到听到第二次启动声后松开
```

#### 阶段 7：系统验证

```bash
bash 05_verify_system.sh
```

**验证项目**:
- ✅ OpenCore 版本
- ✅ Kexts 加载状态
- ✅ 显卡加速
- ✅ 声卡工作
- ✅ 有线网络
- ✅ Wi-Fi (如果使用)
- ✅ USB 端口

---

## 五、遇到的问题及解决方案

### 问题 1：升级后无法启动

**现象**: 安装 macOS 15 后直接无法进入系统

**原因**:
- config.plist 未针对 macOS 15 更新
- OpenCore 二进制文件更新了，但配置未同步

**解决方案**:

1. **从备份恢复**:
   ```bash
   bash 04_rollback.sh
   ```

2. **使用 Windows 辅助排错**:
   - 重启进入 Windows
   - 挂载 EFI 分区
   - 检查 config.plist 配置
   - 使用 PlistEdit Pro (Windows 版) 修改

3. **重新检查配置**:
   - 使用 ProperTree 对比 Sample.plist
   - 更新缺失的设置
   - 特别注意 NVRAM 和 UEFI 设置

**预防措施**:
- ✅ 升级 OpenCore 后，**必须**检查 config.plist
- ✅ 不要只替换二进制文件就升级 macOS
- ✅ 保持网线连接

### 问题 2：Wi-Fi 显示感叹号

**现象**: Wi-Fi 图标显示感叹号，无法使用

**原因**:
- 缺少 AirportBrcmFixup.kext 驱动
- 或者驱动版本过旧不兼容 macOS 15

**解决方案**:

1. **安装 AirportBrcmFixup**:
   ```bash
   # 在 Windows 下操作：
   # 1. 挂载 EFI 分区
   # 2. 下载 AirportBrcmFixup.kext
   # 3. 复制到 /Volumes/EFI/EFI/OC/Kexts/
   ```

2. **重置 NVRAM**:
   ```bash
   # 重启时按住 Command + Option + P + R
   # 直到听到第二次启动声
   ```

3. **验证驱动加载**:
   ```bash
   kextstat | grep -i airport
   ```

### 问题 3：Kexts 权限问题

**现象**: Kexts 加载失败，提示权限错误

**解决方案**:
```bash
# 设置正确权限
sudo chmod -R 755 /Volumes/EFI/EFI/OC/Kexts/*.kext
sudo chown -R root:wheel /Volumes/EFI/EFI/OC/Kexts/*.kext
```

### 问题 4：EFI 分区挂载失败

**现象**: 无法挂载 EFI 分区进行操作

**解决方案**:
```bash
# 方法 1：使用 diskutil
sudo diskutil mount disk0s1

# 方法 2：使用 Windows
# 在 Windows 下直接访问 EFI 分区
```

---

## 六、Windows 辅助排错

### 6.1 为什么使用 Windows

黑苹果排错时，Windows 是非常强大的辅助工具：

**优势**:
- ✅ 无需 sudo 权限即可访问 EFI 分区
- ✅ 可以直接修改配置文件
- ✅ 可以使用熟悉的工具操作文件
- ✅ 即使 macOS 无法启动也能操作

### 6.2 Windows 下操作步骤

#### 挂载 EFI 分区

Windows 可以直接识别 EFI 分区：

1. 打开"此电脑"或文件资源管理器
2. 应该能看到 EFI 分区 (通常是 200-300MB)
3. 如果没有，右键点击"此电脑" → "管理" → "磁盘管理"
4. 找到 EFI 分区，右键 → "更改驱动器号和路径" → "添加"

#### 修改配置文件

**使用工具**:
- **PlistEdit Pro** (Windows 版) - 推荐
- **ProperTree** (通过虚拟机运行)
- **文本编辑器** (如 VS Code) - 注意备份

**推荐流程**:
1. 备份当前的 config.plist
2. 用 PlistEdit Pro 打开
3. 对比 OpenCore 包中的 Sample.plist
4. 更新缺失或过时的设置
5. 保存并重启

#### 常见需要检查的配置

**NVRAM 设置**:
```xml
<key>NVRAM</key>
<dict>
    <key>Add</key>
    <dict>
        <key>7C436110-AB2A-4BBB-A880-FE41995C9F82</key>
        <dict>
            <key>boot-args</key>
            <string>-v keepsyms=1</string>
            <!-- 其他启动参数 -->
        </dict>
    </dict>
</dict>
```

**UEFI 协议**:
```xml
<key>UEFI</key>
<dict>
    <key>ProtocolOverrides</key>
    <dict>
        <!-- 确保这些设置与新版本 OpenCore 兼容 -->
    </dict>
</dict>
```

### 6.3 Windows 下备份 EFI

```powershell
# 以管理员身份运行 PowerShell

# 找到 EFI 分区
$efiDrive = Get-Volume | Where-Object { $_.FileSystemLabel -eq "EFI" }

# 挂载 EFI
$efiDrive | Set-Partition -NewDriveLetter Z

# 复制备份
Copy-Item -Path "Z:\EFI" -Destination "$env:USERPROFILE\Desktop\EFI_Backup_Windows" -Recurse

# 卸载
$efiDrive | Set-Partition -NewDriveLetter $null
```

---

## 七、经验教训与最佳实践

### 7.1 关键教训 (血泪经验)

#### ❌ 不要只替换二进制文件

**错误做法**:
```
升级 OpenCore → 直接升级 macOS
```

**问题**: config.plist 可能包含过时的设置，不兼容新系统

**正确做法**:
```
升级 OpenCore → 检查并更新 config.plist → 验证启动 → 升级 macOS
```

#### ❌ 不要忽略 Wi-Fi 驱动

**错误做法**:
```
假设 Wi-Fi 驱动会自动工作
```

**正确做法**:
```
1. 升级前确认 AirportBrcmFixup 已安装
2. 升级 macOS 时保持网线连接
3. 升级后立即测试 Wi-Fi
```

#### ❌ 不要跳过备份

**必须执行**:
```
✅ 完整 EFI 备份
✅ OpenCore 独立备份
✅ Kexts 备份
✅ 当前状态备份
```

### 7.2 推荐工作流程

#### 标准升级流程

```
┌─────────────────────────────────────────────────────────┐
│                    升级前准备阶段                         │
├─────────────────────────────────────────────────────────┤
│ 1. ✅ 系统诊断 (check_bootloader.sh)                    │
│ 2. ✅ 完整备份 (01_backup_efi.sh)                       │
│ 3. ✅ 下载软件包 (00_download_packages.sh)              │
│ 4. ✅ 准备工具 (ProperTree, PlistEdit Pro)              │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│                    升级执行阶段                           │
├─────────────────────────────────────────────────────────┤
│ 1. ✅ 升级 OpenCore (02_upgrade_opencore.sh)            │
│ 2. ✅ 更新 Kexts (03_upgrade_kexts.sh)                  │
│ 3. ✅ 检查 config.plist (使用 ProperTree)               │
│ 4. ✅ 重置 NVRAM                                        │
│ 5. ✅ 重启验证                                           │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│                    macOS 升级阶段                         │
├─────────────────────────────────────────────────────────┤
│ 1. ✅ 保持网线连接                                       │
│ 2. ✅ 下载 macOS 安装包                                  │
│ 3. ✅ 执行 macOS 升级                                    │
│ 4. ✅ 观察启动过程                                       │
│ 5. ✅ 验证所有功能                                       │
└─────────────────────────────────────────────────────────┘
                          ↓
┌─────────────────────────────────────────────────────────┐
│                    验证与排错阶段                         │
├─────────────────────────────────────────────────────────┤
│ 1. ✅ 运行验证脚本 (05_verify_system.sh)                │
│ 2. ✅ 测试所有硬件功能                                   │
│ 3. ✅ 如有问题，使用 Windows 辅助排错                     │
│ 4. ✅ 如需回退，运行 (04_rollback.sh)                    │
└─────────────────────────────────────────────────────────┘
```

### 7.3 升级决策树

```
                    开始升级
                       │
                       ▼
         ┌─────────────────────────┐
         │  备份完成了吗？          │
         └─────────────────────────┘
                   │ 是
                   ▼
         ┌─────────────────────────┐
         │  config.plist 检查了吗？ │
         └─────────────────────────┘
                   │ 是
                   ▼
         ┌─────────────────────────┐
         │  所有 Kexts 更新了吗？   │
         └─────────────────────────┘
                   │ 是
                   ▼
         ┌─────────────────────────┐
         │  Wi-Fi 驱动准备好了吗？   │
         └─────────────────────────┘
                   │ 是
                   ▼
         ┌─────────────────────────┐
         │  网线已连接了吗？        │
         └─────────────────────────┘
                   │ 是
                   ▼
              安全升级！
```

### 7.4 快速检查清单

**升级前**:
- [ ] 完整备份 EFI
- [ ] 下载所有最新软件包
- [ ] 检查 AirportBrcmFixup 是否存在
- [ ] 准备 ProperTree
- [ ] 准备 Windows 排错环境

**升级 OpenCore 后**:
- [ ] 检查 config.plist
- [ ] 验证 NVRAM 设置
- [ ] 验证 UEFI 协议设置
- [ ] 重置 NVRAM
- [ ] 重启验证

**升级 macOS 前**:
- [ ] 保持网线连接
- [ ] 确认 Wi-Fi 驱动已安装
- [ ] 再次检查 config.plist
- [ ] 确认备份最新

**升级 macOS 后**:
- [ ] 观察启动过程
- [ ] 运行验证脚本
- [ ] 测试所有硬件
- [ ] 如有问题，使用 Windows 辅助

---

## 八、附录：脚本工具集

### 8.1 脚本清单

| 脚本 | 功能 | 必需 |
|------|------|------|
| `00_download_packages.sh` | 下载所有软件包 | ✅ |
| `01_backup_efi.sh` | 完整备份 EFI | ✅ |
| `02_upgrade_opencore.sh` | 升级 OpenCore | ✅ |
| `03_upgrade_kexts.sh` | 更新 Kexts | ✅ |
| `04_rollback.sh` | 一键回退 | ✅ |
| `05_verify_system.sh` | 系统验证 | ✅ |
| `06_emergency_recovery.sh` | 应急恢复 | ✅ |
| `check_bootloader.sh` | 引导工具检查 | ✅ |
| `fix_wifi.sh` | Wi-Fi 修复 | ⚠️ |
| `download_wifi_drivers.sh` | Wi-Fi 驱动下载 | ⚠️ |

### 8.2 常用命令

```bash
# 检查引导工具
bash check_bootloader.sh

# 系统验证
bash 05_verify_system.sh

# 回退
bash 04_rollback.sh

# 查看 Kexts 状态
kextstat | grep -i "lilu\|whatever\|apple\|airport"

# 查看系统版本
sw_vers

# 查看磁盘空间
df -h /

# 查看 OpenCore 版本
ls -lh /Volumes/EFI/EFI/OC/OpenCore.efi
```

### 8.3 重要文件路径

```
EFI 分区:        /Volumes/EFI/
OpenCore 配置:   /Volumes/EFI/EFI/OC/
配置文件:        /Volumes/EFI/EFI/OC/config.plist
Kexts 目录:      /Volumes/EFI/EFI/OC/Kexts/
Drivers 目录:    /Volumes/EFI/EFI/OC/Drivers/
ACPI 目录:      /Volumes/EFI/EFI/OC/ACPI/

备份目录:        ~/Desktop/traeProjects/
工作目录:       ~/Desktop/traeProjects/
```

---

## 九、参考资料

### 9.1 官方资源

- [OpenCore Official Documentation](https://dortania.github.io/OpenCore-Install-Guide/)
- [Acidanthera GitHub](https://github.com/acidanthera)
- [WhateverGreen GitHub](https://github.com/acidanthera/WhateverGreen)
- [AppleALC GitHub](https://github.com/acidanthera/AppleALC)
- [AirportBrcmFixup GitHub](https://github.com/acidanthera/AirportBrcmFixup)

### 9.2 工具软件

- [ProperTree](https://github.com/corpnewt/ProperTree) - plist 编辑器
- [PlistEdit Pro](https://www.fatcatsoftware.com/plisteditpro/) - macOS plist 编辑器
- [MaciASL](https://github.com/acidanthera/MaciASL) - ACPI 编辑器

### 9.3 相关文档

- [黑苹果升级问题处理总结.md](./黑苹果升级问题处理总结.md)
- [黑苹果系统诊断报告.md](./黑苹果系统诊断报告.md)
- [应急恢复指南.md](./应急恢复指南.md)

---

## 版本历史

| 版本 | 日期 | 作者 | 说明 |
|------|------|------|------|
| 1.0 | 2026-05-16 | AI Assistant | 初始版本 |
| 2.0 | 2026-05-16 | AI Assistant | 基于实战经验全面重写，增加 Windows 辅助排错、经验教训等章节 |

---

**文档更新时间**: 2026-05-16  
**适用版本**: OpenCore 1.0.7+ / macOS 12-15  
**测试环境**: Intel i9 + AMD RX 6600 + Realtek RTL8125B
