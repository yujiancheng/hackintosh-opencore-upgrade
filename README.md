# 🖥️ 黑苹果 OpenCore 升级完整指南

> **基于实战经验的黑苹果升级解决方案**
> **作者**: yujiancheng
> **日期**: 2026-05-16
> **测试环境**: Intel i9 + AMD RX 6600 + macOS 12 → 15

---

## 🌟 特点

- ✅ 完整的升级流程
- ✅ 基于实战经验
- ✅ Windows 辅助排错
- ✅ 多层备份策略
- ✅ 详细的问题处理
- ✅ 可复用技能包

---

## 📦 快速开始

### 1. 阅读完整指南
```bash
open ./docs/黑苹果OpenCore升级完整指南_v2.0.md
```

### 2. 使用脚本工具
```bash
# 备份 EFI
bash ./scripts/01_backup_efi.sh

# 升级 OpenCore
bash ./scripts/upgrade_all.sh

# 验证系统
bash ./scripts/05_verify_system.sh
```

---

## 📂 目录结构

```
hackintosh-opencore-upgrade/
├── 📄 docs/
│   ├── 黑苹果OpenCore升级完整指南_v2.0.md
│   ├── SKILL_黑苹果OpenCore升级技能.md
│   ├── 黑苹果升级问题处理总结.md
│   ├── 黑苹果升级计划.md
│   └── 黑苹果系统诊断报告.md
├── 🎯 scripts/
│   ├── 00_download_packages.sh
│   ├── 01_backup_efi.sh
│   ├── 02_upgrade_opencore.sh
│   ├── 03_upgrade_kexts.sh
│   ├── 04_rollback.sh
│   ├── 05_verify_system.sh
│   └── check_bootloader.sh
└── 📖 README.md (本文件)
```

---

## 🎯 适用场景

- 黑苹果 OpenCore 引导工具升级
- macOS 系统版本升级
- 黑苹果故障排除
- 双系统维护

---

## ⚠️ 重要提醒

### 升级前必须检查
1. ✅ **完整备份** - 必须！
2. ✅ **检查 config.plist** - 升级 OpenCore 后必须检查
3. ✅ **安装 AirportBrcmFixup** - Wi-Fi 用户必需
4. ✅ **保持网线连接** - 以防 Wi-Fi 驱动不兼容

### 升级后验证
- [ ] OpenCore 版本正确
- [ ] Kexts 全部加载
- [ ] 显卡加速正常
- [ ] 声卡工作正常
- [ ] 有线网络正常
- [ ] Wi-Fi 工作正常（如使用）
- [ ] USB 端口正常
- [ ] 睡眠/唤醒正常

---

## 💡 关键经验

### ❌ 不要做
1. **不要只替换二进制文件** - 升级 OpenCore 后必须检查 config.plist
2. **不要忽略 Wi-Fi 驱动** - 必须安装 AirportBrcmFixup
3. **不要跳过备份** - 至少 2 层备份
4. **不要忽略 Windows 的作用** - 即使 macOS 无法启动也能修复

### ✅ 正确做法
1. **使用 Windows 辅助排错** - 非常强大的工具
2. **渐进式升级** - 先验证再升级 macOS
3. **保持冷静** - 有备份就不怕失败

---

## 📊 硬件兼容性

| 组件 | 推荐型号 | 状态 |
|------|---------|------|
| 处理器 | Intel/AMD | ✅ |
| 显卡 | AMD RX 6600+ | ✅ |
| 网卡 | Broadcom/Intel/Realtek | ✅ |
| 声卡 | Realtek/ALC | ✅ |
| 存储 | NVMe SSD | ✅ |

---

## 🔧 常用命令

### 系统诊断
```bash
bash ./scripts/check_bootloader.sh
sw_vers
df -h /
kextstat | grep -i "lilu\|whatever\|applealc\|virtual"
```

### 升级操作
```bash
bash ./scripts/01_backup_efi.sh
bash ./scripts/00_download_packages.sh
bash ./scripts/upgrade_all.sh
bash ./scripts/05_verify_system.sh
```

### 故障排除
```bash
bash ./scripts/04_rollback.sh
bash ./scripts/06_emergency_recovery.sh
```

---

## 🌐 相关资源

### 官方文档
- [OpenCore Install Guide](https://dortania.github.io/OpenCore-Install-Guide/)
- [Acidanthera GitHub](https://github.com/acidanthera)

### 工具软件
- ProperTree - plist 编辑器
- PlistEdit Pro - macOS plist 编辑器
- MaciASL - ACPI 编辑器

### 社区论坛
- tonymacx86.com
- reddit.com/r/hackintosh
- insanelymac.com

---

## 📝 版本历史

| 版本 | 日期 | 更新内容 |
|------|------|---------|
| 1.0 | 2026-05-16 | 初始版本，基于实战经验创建 |

---

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

---

## 📄 许可证

本项目仅供学习交流使用。

---

**如果这个项目对您有帮助，请给个 Star ⭐ 支持一下！**
# hackintosh-opencore-upgrade
