# FileBoundary product design

Windows desktop, local-first. The current reference is [MainWindow.xaml](../windows/MainWindow.xaml). The [interactive prototype](index.html) uses synthetic data only; it does not access files or perform operations.

## Layout

A bilingual left navigation rail, top engine status, one focused form per page, and a shared result area. Use system-style typography, neutral surfaces, 8px spacing increments, restrained blue accent, visible keyboard focus, and text alongside status colors. Keep originals untouched; never imply that identifying an encrypted file or comparing an export proves recovery.

## Surfaces

Scan, Diagnostics, Check Export, Decrypt, Recover Key, Updates and About. The prototype represents navigation and illustrative states, not engine capabilities or acceptance evidence. Review every field and state against the native implementation before release. Changes to the native UI must update this design and prototype in the same PR.
