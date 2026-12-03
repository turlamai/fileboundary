# FileBoundary

Windows 原生文件诊断与授权文件恢复研究工具。本地优先，提供原生桌面界面及面向 Agent 的 CLI。

[发布页](https://github.com/turlamai/fileboundary/releases) · [Windows CI](https://github.com/turlamai/fileboundary/actions/workflows/windows-core.yml) · Windows 10/11 x64

[English](README.md) · **简体中文**

## 快速开始

[中文使用指南](docs/USER-GUIDE.zh-CN.md) · [English user guide](docs/USER-GUIDE.md)

仅在自己拥有并管理的系统上使用。保留原始文件。识别文件签名或比对导出文件不代表恢复成功。

## 核心功能

- 只读文件清点与分类。
- Windows 过滤驱动诊断，明确报告不完整结果及权限限制。
- 授权导出文件比对与证据报告。
- 授权恢复研究面板，遵循现有安全模型及格式限制。
- 版本化 JSON CLI 与本地 Windows GUI。
- 版本检查及签名更新基础设施，实际发布状态见相关文档。

## 安装

在[发布页](https://github.com/turlamai/fileboundary/releases)查看可用 Windows x64 产物。主要安装方式规划为 MSI，便携包与源码包以实际发布为准。参阅 [Windows QA](docs/windows-qa.zh-CN.md) 与 [安装发布策略](docs/decisions/ADR-0010-windows-msi-install-face.md)。

## 产品设计

[设计规范](design/DESIGN.md) · [原型源码](design/index.html) · [官网源码](site/index.html)

浏览器原型仅使用合成数据，不运行原生引擎。

## 架构

Racket 引擎由 CLI 与 Rivet / WinUI 3 桌面宿主共享。参阅[架构](docs/architecture.md)、[CLI 契约](docs/cli-contract.md)及 [GUI 开发](docs/gui-development.md)。

## 文档

[安全](docs/security.md) · [授权恢复](docs/authorized-recovery.md) · [测试](docs/testing.md) · [开发](docs/development.md) · [架构决策](docs/decisions/) · [历史发布与工程记录](docs/product-history.zh-CN.md)

## 开发

遵循 [AGENTS.md](AGENTS.md)。通过 PR 与 CI 提交变更；Windows 实机交互验收是独立发布门禁。

## 许可证

专有、仅限内部使用，未授予许可证。产品官网不授予再分发权利。
