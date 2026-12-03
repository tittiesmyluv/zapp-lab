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
| 2026-12-03 | 起動引数（確定版） | `-machine q35,accel=hvf,nvdimm=on` / `-cpu host` / `-smp 4` / `-m 3G,slots=2,maxmem=8G` / `-object memory-backend-file,size=2684620800,...,share=on` / `-device nvdimm,memdev=nv0` / `-cdrom` ISO `-boot d` / `-vga std` / `-display cocoa`。HVF は NVDIMM を**拒否しなかった** | `tools/run-hvf.sh`（proc args 実測） |
| 2026-12-03 | 実効 RAM / CPU | ヘッダ実測 `2560 MiB`、AVX2 cores 1/1 → `-smp 4` 後 **4/4**（`threads 4` コマンドで反映確認） | `_meta/shots/threads4-after.png` |
| 2026-12-03 | プリセット1 | **成功**: `1`→ハード #PF (RIP=0x10010016, CR2=0x102FF000) を Ring 0 が捕捉→赤HUD→MiniCPM5-2B が uasm 397B/84insns 生成→Patch 1/6 で Ocean Waves 描画 (`try 1/6, 5.6 tok/s`)。prefill 1068tok/26.9s | `_meta/shots/p1-*.png` / run-serial |
| 2026-12-03 | プリセット3 | **成功**: ハード #UD (RIP=0x101010BB line 119) → PATCH 1642B/103insns → Cyan Matrix 雨。**Ocean は ESC でなく自然終端** `[app] exited cleanly (1622 frames)` を確認 | `_meta/shots/p3-matrix.png` |
| 2026-12-03 | プリセット5 | **成功**: #PF (line 2, CR2=0x10182F000) → PATCH 3044B/**230 insns** → Canary Crossing 実ゲーム稼働 (`repairs=1, 808 frames, 8 colors`)。実行時アセンブリ合成の裏取り成立 | `_meta/shots/p5-run.png` |
| 2026-12-03 | AI 推論性能(ゲスト内実測) | prefill 約36-46 tok/s (4 cores)、decode 約5.6-8.9 tok/s。パッチは全て **try 1/6（1回成功）** | `_meta/run-serial.log` |
| 2026-12-03 | guest_errors | セッション通算 **0 バイト**（トリプルフォルト等なし） | `_meta/qemu-debug.log` |
| 2026-12-03 | 修復成功率 | 資料値 約1/4、本機実測 **3/3**（n=3、いずれも try 1/6 で一発）。n=3 につき断定不可。試行を重ね外れが出たら更新 | `docs/FACTS.md` 同日3行 / `_meta/run-serial.log` |