# FileBoundary user guide

[简体中文](USER-GUIDE.zh-CN.md) · [Project overview](../README.md)

## Install and start

Choose an available Windows x64 package from [Releases](https://github.com/turlamai/fileboundary/releases). Check the published checksum and release notes. Follow the installer instructions or extract the portable package and launch its documented executable. See [Windows QA](windows-qa.md).

## Inspect files

Use Scan to select a file or directory. The inventory is read-only; incomplete results or recognized signatures are not evidence of recovery. Diagnostics reports registered Windows filters; some additional observations require elevation.

## Compare an authorized export

Keep the original and an independently authorized export in separate locations. Check Export compares them without changing either. FAILED and UNVERIFIED are not successful recovery verdicts. See [authorized recovery](authorized-recovery.md).

## Privacy and updates

Work on systems you own and administer. Do not share real paths, documents, keys or diagnostic dumps. Keep originals and backups. Use Updates to check release availability; review any installation request and verify release provenance.

## Support

Use synthetic examples when reporting an issue. See [security](security.md), [CLI contract](cli-contract.md) and [Windows QA](windows-qa.md) for limitations.
