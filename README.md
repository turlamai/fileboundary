# FileBoundary

Windows-native file diagnostics and authorized file-recovery research. Local-first, with a native desktop interface and an agent-friendly CLI.

[Releases](https://github.com/turlamai/fileboundary/releases) · [Windows CI](https://github.com/turlamai/fileboundary/actions/workflows/windows-core.yml) · Windows 10/11 x64

**English** · [简体中文](README.zh-CN.md)

## Start here

[User guide](docs/USER-GUIDE.md) · [中文使用指南](docs/USER-GUIDE.zh-CN.md)

Use only on systems you own and administer. Preserve original files. A recognized file signature or export comparison is not proof of recovery.

## Features

- Read-only file inventory and classification.
- Windows filter-driver diagnostics, with explicit incomplete and permission-limited results.
- Authorized export comparison and evidence reporting.
- Research panels for authorized recovery, subject to the existing security model and format limitations.
- Versioned JSON CLI and a local Windows GUI.
- Release checking and signed update infrastructure; see the documented release status.

## Install

Check [Releases](https://github.com/turlamai/fileboundary/releases) for available Windows x64 assets. The intended primary installer is MSI; portable packages and source distributions depend on the release. See [Windows QA](docs/windows-qa.md) and [release policy](docs/decisions/ADR-0010-windows-msi-install-face.md).

## Product design

[Design specification](design/DESIGN.md) · [Prototype source](design/index.html) · [Website source](site/index.html)

The browser prototype uses synthetic data and never runs the native engine.

## Architecture

A Racket engine shared by the CLI and the Rivet / WinUI 3 desktop host. See [architecture](docs/architecture.md), [CLI contract](docs/cli-contract.md) and [GUI development](docs/gui-development.md).

## Documentation

[Security](docs/security.md) · [Authorized recovery](docs/authorized-recovery.md) · [Testing](docs/testing.md) · [Development](docs/development.md) · [Decisions](docs/decisions/) · [Historical release and engineering notes](docs/product-history.md)

## Development

Read [AGENTS.md](AGENTS.md). Changes go through PRs and CI; interactive Windows acceptance is a separate release gate.

## License

Proprietary, internal use only. No license is granted. The product website does not grant redistribution rights.
