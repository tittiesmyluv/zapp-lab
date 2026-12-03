# FACTS

| 日付 | 項目 | 実測 | 出所 |
|---|---|---|---|
| 2026-12-03 | ports-before 基準 | 407 行（`_meta/ports-before.txt`） | `port installed` 取得時 |
| 2026-12-03 | qemu 初回導入で増えた行 | 18 行（旧+新版ペア含む、`_meta/ports-added-install.txt`） | `diff` |
| 2026-12-03 | 11.1.4 upgrade 後の総installed行数 | 426 行 | `port installed \| wc -l` |
| 2026-12-03 | ports-before からの全差分行 | 27 行（`_meta/ports-added-all.txt`） | `diff` |
| 2026-12-03 | upgrade 中に上がった依存 | cairo, fribidi, harfbuzz, kerberos5（`_meta/ports-added-builddeps.txt`） | `comm -13` |
| 2026-12-03 | qemu 11.1.4 の入手方法 | ソースビルドなし、packages.macports.org の tbz2（darwin_24 x86_64） | `_meta/upgrade.log` |
| 2026-12-03 | 対応アクセラレータ | tcg, hvf の両方 | `qemu-system-x86_64 -accel help` |
| 2026-12-03 | sudo NOPASSWD 対象 | port / diskutil / tmutil / brew / python(cdp) / pmset。caffeinate は対象外 | `sudo -n -l` |
| 2026-12-03 | /opt/local サイズ | 7.2G | `du -sh`（Keychains 配下は権限で未計上） |