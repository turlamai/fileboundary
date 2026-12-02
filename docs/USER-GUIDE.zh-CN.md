# FileBoundary 使用指南

[English](USER-GUIDE.md) · [项目介绍](../README.zh-CN.md)

## 安装与启动

从[发布页](https://github.com/turlamai/fileboundary/releases)选择实际提供的 Windows x64 安装包，核对发布说明与校验值。按安装器提示操作，或解压便携包后启动文档指定的程序。参阅 [Windows QA](windows-qa.zh-CN.md)。

## 检查文件

在扫描页面选择文件或目录，只读清点。不完整结果或文件签名识别不代表恢复成功。诊断页面查看 Windows 过滤驱动信息，部分额外信息需要提升权限。

## 比对授权导出文件

将原始文件与独立授权导出文件分别保存。在验证导出文件页面进行只读比对。FAILED 或 UNVERIFIED 均不代表恢复成功。参阅[授权恢复](authorized-recovery.md)。

## 隐私与更新

仅操作自己拥有并管理的系统，不分享真实路径、文档、密钥或诊断转储。保留原件及备份。在检查更新页面查看版本信息，安装前确认来源。

## 问题反馈

使用合成示例报告问题。具体限制参阅[安全](security.md)、[CLI 契约](cli-contract.md)及 [Windows QA](windows-qa.zh-CN.md)。
