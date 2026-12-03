# FACTS

| 日付 | 項目 | 実測 | 出所 |
|---|---|---|---|
| 2026-12-03 | ports-before 基準 | 407 行（`_meta/ports-before.txt`） | `port installed` 取得時 |
| 2026-12-03 | qemu 初回導入で増えた行 | 18 行（旧+新版ペア含む、`_meta/ports-added-install.txt`） | `diff` |
| 2026-12-03 | 11.1.4 upgrade 後の総installed行数 | 426 行 | `port installed \| wc -l` |
| 2026-12-03 | ports-before からの全差分行 | 27 行（`_meta/ports-added-all.txt`） | `diff` |
| 2026-12-03 | 本次 upgrade で版が入替 | 5ポート: kerberos5, cairo, fribidi, harfbuzz, qemu（旧版は deactivated のまま残存） | `_meta/upgrade.log`（Upgrading 行 5/5） |
| 2026-12-03 | 初回 install 時に既に版上げ済み | dbus, gnutls, libpixman, p11-kit（install 差分に旧/新ペアで出現） | `_meta/ports-added-install.txt` |
| 2026-12-03 | qemu 11.1.4 の入手方法 | ソースビルドなし、packages.macports.org の tbz2（darwin_24 x86_64） | `_meta/upgrade.log` |
| 2026-12-03 | 対応アクセラレータ | tcg, hvf の両方 | `qemu-system-x86_64 -accel help` |
| 2026-12-03 | sudo NOPASSWD 対象 | port / diskutil / tmutil / brew / python(cdp) / pmset。caffeinate は対象外 | `sudo -n -l` |
| 2026-12-03 | /opt/local サイズ | 7.2G | `du -sh`（Keychains 配下は権限で未計上） |
| 2026-12-03 | zappm 取得 | `disk/minicpm5-2b-zeroapp-v21-q8_0.zappm` 2,684,620,800 バイト。規約の NVDIMM バッキング値と完全一致。先頭マジック `ZAPP5M01` | `stat -f %z` / `xxd` / HTTP content-length |
| 2026-12-03 | 初回起動 | **HVF + NVDIMM で起動成功**（1発通過）。GRUB 2.06 → Stage 3 カーネル → `zero-app>` プロンプト。NVDIMM 上の MiniCPM5-2B を 0x140000000 (2560MiB) で認識。`guest_errors` 0 件 | `_meta/run-serial.log` / `_meta/run-hvf.log` / `tools/run-hvf.sh` |