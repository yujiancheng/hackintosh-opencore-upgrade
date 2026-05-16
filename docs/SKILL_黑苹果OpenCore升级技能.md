# 黑苹果 OpenCore 升级技能 (Skill)

## 📋 概述

这是一个用于帮助用户升级黑苹果 OpenCore 引导工具和 macOS 系统的技能文档。包含完整的升级流程、排错方案和最佳实践。

**适用场景**:
- 黑苹果 OpenCore 引导工具升级
- macOS 系统版本升级
- 黑苹果故障排除
- 双系统维护

**目标用户**: 黑苹果用户、系统管理员、技术爱好者

---

## 🎯 核心能力

### 1. 系统诊断
- 自动检测引导工具类型 (OpenCore/Clover)
- 分析已安装的 Kexts 驱动
- 识别硬件配置和兼容性
- 评估升级风险

### 2. 升级执行
- 规划安全的升级路径
- 执行 OpenCore 核心升级
- 更新 Kexts 驱动
- 验证升级结果

### 3. 故障排除
- 诊断启动问题
- 修复 Wi-Fi/声卡/显卡等问题
- 提供 Windows 辅助排错方案
- 执行系统回退

### 4. 备份管理
- 创建多层备份
- 管理备份版本
- 执行快速恢复

---

## 📝 标准工作流程

### 工作流程 1: OpenCore 升级

```
用户请求: "帮我升级黑苹果"

系统响应:
1. 系统诊断 → 检查引导工具和配置
2. 风险评估 → 分析硬件兼容性和升级风险
3. 备份准备 → 创建多层备份
4. 下载软件 → 获取最新 OpenCore 和 Kexts
5. 执行升级 → 逐步升级
6. 验证测试 → 验证所有功能
7. 文档记录 → 生成升级报告
```

### 工作流程 2: macOS 升级

```
用户请求: "升级 macOS 系统"

系统响应:
1. 前置检查 → 确认 OpenCore 版本
2. 驱动检查 → 确认 Kexts 兼容性
3. 配置检查 → 检查 config.plist
4. 备份确认 → 确认备份完整
5. 执行升级 → 下载并安装 macOS
6. 观察启动 → 监控启动过程
7. 功能验证 → 测试所有硬件功能
```

### 工作流程 3: 故障排除

```
用户报告: "[问题描述]"

系统响应:
1. 收集信息 → 了解问题详情和环境
2. 诊断分析 → 识别可能原因
3. 提供方案 → 给出解决方案
4. 执行指导 → 逐步指导用户操作
5. 验证确认 → 确认问题解决
```

---

## 🔧 常用命令

### 系统诊断

```bash
# 检查引导工具
bash check_bootloader.sh

# 检查系统版本
sw_vers

# 检查 Kexts 加载状态
kextstat | grep -i "lilu\|whatever\|applealc\|virtual\|airport"

# 检查磁盘空间
df -h /

# 检查 EFI 分区
ls -la /Volumes/EFI/EFI/OC/
```

### 备份管理

```bash
# 完整备份 EFI
bash 01_backup_efi.sh

# 查看备份
ls -lh ~/Desktop/traeProjects/ | grep EFI_Backup
```

### 升级操作

```bash
# 下载软件包
bash 00_download_packages.sh

# 升级 OpenCore
bash 02_upgrade_opencore.sh

# 更新 Kexts
bash 03_upgrade_kexts.sh

# 一键升级
bash upgrade_all.sh
```

### 系统维护

```bash
# 系统验证
bash 05_verify_system.sh

# 回退操作
bash 04_rollback.sh

# 应急恢复
bash 06_emergency_recovery.sh
```

---

## ⚠️ 关键注意事项

### 升级前必须检查

1. **备份完整性**
   - 至少创建 2 层以上备份
   - 验证备份可恢复
   - 备份 config.plist

2. **配置文件检查**
   - 升级 OpenCore 后，**必须**检查 config.plist
   - 对比新版本 Sample.plist
   - 更新过时的设置

3. **驱动兼容性**
   - 确认所有 Kexts 支持目标 macOS 版本
   - Wi-Fi 用户必须检查 AirportBrcmFixup
   - 保持网线连接（以防万一）

4. **硬件兼容性**
   - 确认硬件支持目标 macOS 版本
   - 检查显卡、声卡、网卡兼容性
   - 准备相应的 Kexts

### 升级中注意事项

1. **不要断电**
   - 升级过程中保持电源连接
   - 不要强制重启

2. **保持网络连接**
   - 使用网线连接（推荐）
   - Wi-Fi 可能不兼容

3. **观察启动过程**
   - 首次启动可能需要更长时间
   - 注意任何错误信息

### 升级后验证清单

- [ ] OpenCore 版本正确
- [ ] Kexts 全部加载
- [ ] 显卡加速正常
- [ ] 声卡工作正常
- [ ] 有线网络正常
- [ ] Wi-Fi 工作正常（如使用）
- [ ] USB 端口正常
- [ ] 睡眠/唤醒正常

---

## 🛠️ 排错指南

### 问题 1: 升级后无法启动

**症状**: 启动时黑屏、禁止符号、卡在启动画面

**排查步骤**:
1. 重置 NVRAM: Command + Option + P + R
2. 检查 config.plist 配置
3. 回退到备份版本
4. 使用 Windows 检查配置

**解决方案**:
```bash
# 重置 NVRAM
# 重启时按住 Command + Option + P + R
# 直到听到第二次启动声

# 回退操作
bash 04_rollback.sh
```

### 问题 2: Wi-Fi 不工作

**症状**: Wi-Fi 图标显示感叹号

**排查步骤**:
1. 检查 AirportBrcmFixup 是否安装
2. 检查 Kexts 权限
3. 重置 NVRAM
4. 检查系统日志

**解决方案**:
```bash
# 检查 Kexts
ls -la /Volumes/EFI/EFI/OC/Kexts/ | grep -i airport

# 如果没有，安装 AirportBrcmFixup
# 复制到 Kexts 目录后重启
```

### 问题 3: 声卡不工作

**症状**: 没有声音、输出设备缺失

**排查步骤**:
1. 检查 AppleALC 是否加载
2. 检查 layout-id 配置
3. 检查 Lilu 是否加载

**解决方案**:
```bash
# 检查 Kexts
kextstat | grep -i "applealc\|lilu"

# 使用 ProperTree 检查 config.plist 中的 layout-id
```

### 问题 4: 显卡加速不正常

**症状**: 显示卡顿、不支持 Metal

**排查步骤**:
1. 检查 WhateverGreen 是否加载
2. 检查启动参数
3. 检查 AGDP 设置

**解决方案**:
```bash
# 检查 WhateverGreen
kextstat | grep -i "whatevergreen"

# 检查启动参数
nvram boot-args
```

---

## 💡 Windows 辅助排错

### 为什么使用 Windows

Windows 是黑苹果排错的有力工具：
- 无需 macOS 即可操作 EFI 分区
- 可以直接修改配置文件
- 即使 macOS 无法启动也能操作
- 操作界面更友好

### Windows 下操作步骤

#### 1. 访问 EFI 分区

```
1. 打开文件资源管理器
2. 应该能看到 EFI 分区（通常 200-300MB）
3. 如果没有：
   - 右键 "此电脑" → "管理"
   - 点击 "磁盘管理"
   - 找到 EFI 分区
   - 右键 → "更改驱动器号和路径" → "添加"
```

#### 2. 修改 config.plist

**推荐工具**:
- PlistEdit Pro (Windows 版)
- ProperTree (虚拟机中运行)
- Notepad++ (仅用于查看)

**操作步骤**:
1. 备份当前的 config.plist
2. 用 PlistEdit Pro 打开
3. 对比 OpenCore 包中的 Sample.plist
4. 更新缺失或过时的设置
5. 保存并重启

#### 3. 备份和恢复

```powershell
# PowerShell (管理员)

# 挂载 EFI
$efiDrive = Get-Volume | Where-Object { $_.FileSystemLabel -eq "EFI" }
$efiDrive | Set-Partition -NewDriveLetter Z

# 备份
Copy-Item -Path "Z:\EFI" -Destination "$env:USERPROFILE\Desktop\EFI_Backup" -Recurse

# 恢复
Copy-Item -Path "$env:USERPROFILE\Desktop\EFI_Backup\EFI" -Destination "Z:\" -Recurse -Force

# 卸载
$efiDrive | Set-Partition -NewDriveLetter $null
```

---

## 📂 文件结构

### 必需文件

```
~/Desktop/traeProjects/
├── 00_download_packages.sh     # 下载软件包
├── 01_backup_efi.sh            # 备份 EFI
├── 02_upgrade_opencore.sh      # 升级 OpenCore
├── 03_upgrade_kexts.sh         # 更新 Kexts
├── 04_rollback.sh              # 回退脚本
├── 05_verify_system.sh         # 系统验证
├── 06_emergency_recovery.sh    # 应急恢复
├── check_bootloader.sh         # 引导工具检查
└── upgrade_all.sh              # 一键升级
```

### 可选文件

```
~/Desktop/traeProjects/
├── fix_wifi.sh                 # Wi-Fi 修复
├── download_wifi_drivers.sh    # Wi-Fi 驱动下载
└── backup_simple.sh            # 简易备份
```

### 文档文件

```
~/Desktop/traeProjects/
├── 黑苹果OpenCore升级完整指南_v2.0.md
├── 黑苹果升级问题处理总结.md
├── 黑苹果系统诊断报告.md
└── 应急恢复指南.md
```

---

## 📊 决策指南

### 是否升级 OpenCore?

**升级条件**:
- 当前版本 < 0.9.0
- 需要支持新版 macOS
- 有兼容性问题需要解决
- 安全漏洞需要修复

**不升级条件**:
- 系统稳定运行
- 不需要新功能
- 即将更换硬件

### 是否升级 macOS?

**升级条件**:
- 需要新功能
- 安全更新重要
- 硬件支持
- OpenCore 版本 >= 1.0.0

**不升级条件**:
- 系统稳定
- 软件兼容性好
- 不需要新功能
- 硬件可能不兼容

### 升级路径选择

**完全重新配置** (方案 A):
- 跨多个大版本升级
- 从 Clover 迁移到 OpenCore
- 硬件有重大变化
- 当前配置混乱

**渐进式升级** (方案 B):
- 同代升级（如 0.8.x → 1.0.7）
- 配置稳定
- 硬件无变化
- 风险最小

---

## 🔄 常见场景

### 场景 1: 首次升级 OpenCore

```
用户: 第一次升级黑苹果
系统:
1. 诊断当前配置
2. 强调备份重要性
3. 建议完全重新配置
4. 详细指导每一步
5. 提供回退方案
```

### 场景 2: 常规升级 macOS

```
用户: 想升级到新版 macOS
系统:
1. 检查 OpenCore 版本
2. 检查 Kexts 兼容性
3. 确认备份
4. 指导升级步骤
5. 观察和验证
```

### 场景 3: 修复问题

```
用户: 升级后出现 XX 问题
系统:
1. 收集问题信息
2. 诊断可能原因
3. 提供解决方案
4. 指导执行
5. 验证结果
```

### 场景 4: 回退操作

```
用户: 升级失败想回退
系统:
1. 确认备份存在
2. 解释回退影响
3. 执行回退
4. 验证恢复
5. 分析失败原因
```

---

## 📞 支持资源

### 官方文档
- [OpenCore Install Guide](https://dortania.github.io/OpenCore-Install-Guide/)
- [OpenCore Post-Install Guide](https://dortania.github.io/OpenCore-Post-Install/)
- [Acidanthera GitHub](https://github.com/acidanthera)

### 工具软件
- ProperTree: plist 编辑器
- PlistEdit Pro: macOS plist 编辑器
- MaciASL: ACPI 编辑器

### 社区资源
- tonymacx86.com
- reddit.com/r/hackintosh
- insanelymac.com

---

## 📝 版本管理

| 版本 | 日期 | 更新内容 |
|------|------|---------|
| 1.0 | 2026-05-16 | 初始版本，基于实战经验创建 |

---

## ⚡ 快速参考

### 升级前检查清单
- [ ] 完整备份 EFI
- [ ] 检查 AirportBrcmFixup
- [ ] 确认 config.plist
- [ ] 准备回退方案

### 升级后验证清单
- [ ] OpenCore 版本
- [ ] Kexts 加载
- [ ] 所有硬件功能
- [ ] 系统稳定性

### 常用命令速查
```bash
# 备份
bash 01_backup_efi.sh

# 升级
bash upgrade_all.sh

# 验证
bash 05_verify_system.sh

# 回退
bash 04_rollback.sh

# 诊断
bash check_bootloader.sh
```

---

**创建日期**: 2026-05-16  
**适用版本**: OpenCore 1.0.7+ / macOS 12-15  
**最后更新**: 2026-05-16
