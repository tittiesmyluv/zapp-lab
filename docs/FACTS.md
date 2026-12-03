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
| 2026-12-03 | 修復成功率 | 資料値 約1/4、本機実測 3/3 → **追試×3を追加し累計 6/6（全て try 1/6）**。n=6 でも外れなし。ホストウォーム時は prefill 1068 tok が 14.9s→**0.27s** に短縮（キャッシュ効く）、decode 安定 9-10 tok/s | `_meta/run-serial.log` |
| 2026-12-03 | selftest | **6/6 PASSED**: #PF未映射WRITE(CR2=0xDEADBEEF)/RO页保護/#UD/#DE/APICタイマ割込先行/Ring3 mouse_box 合成実行 | `_meta/run-serial.log` / `_meta/shots/selftest.png` |
| 2026-12-03 | 自由文プロンプト | **存在を確認**。`box`(打鍵ミス由来)・`bbox`・`starfield` いずれも `=== TASK ===` として受理され uasm 生成開始。help に載らない生成経路が実在。Apollo 提訴「helpに自由文経路が無い」は反証 | serial box/starfield 各 TASK ブロック |
| 2026-12-03 | 自由文 `bbox` 実測 | 2600 tok 生成(decode 8.3 tok/s)→組立 line 242 `invalid operand`→PATCH 1/6 成功(5175B, 240 insns)→**frame 0 TIMEOUT(無限ループ)**→PATCH 2-6 全適用(5163B)も同TIMEOUT→**6/6 枯渇で graceful fail**, カーネル生存。単独 `bbox` は特殊コマンドではなく生成プロンプトとして処理された | serial 第2TASK ブロック |
| 2026-12-03 | 自由文 `starfield` 実測 | 864 tok 生成→組立Error line 49/51/57 を PATCH 順次修復→Ring3到達(501B/114insns)→実行時 #PF(line 23/21/19, CR2=0x1010003C) を3回修復→**6/6 枯渇で graceful fail**, カーネル生存。小物モデルは失敗率上がる | serial 第3TASK ブロック |
| 2026-12-03 | Ocean 終端の揺れ | 第1反復は **47180 frames 稼働して自然終了せず ESC で停止**(HUD指示通り)。第2/3反復は 4653/2376 frames で自然終了。終端条件がランダムseed的に揺れる | serial exited cleanly 各行 |
| 2026-12-03 | PATCH封筒の生文字列 | シリアルに原文が残る。**`box`型障害**＝生成時 `PATCH <start> <end>` ヘッダ欠落（裸で `jnz q6`+END+\`\`\`)、及び反復時に5トクンの退化 ` instruction`+END+\`\`\` を6連発→FORMAT ERROR×6。**`bbox`型障害**＝封筒は正しく `PATCH 242 242`+`jz k1` で毎回適用成功、しかし置換先が悪く frame 0 TIMEOUT を突破できず（意味的失敗）。**starfield**＝`PATCH 51 51..63 63` の4ブロック1応答も受理され、空本体 `PATCH 18 18`/END は行削除として適用 → 後续 undefined label。終端 \`\`\` フェンスは毎回付くが解析器は許容 | `_meta/raw-patches.txt` (L433-486/L738-799/L941-1010 抜粋) |
| 2026-12-03 | **NVDIMM永続性： なし** | 2起動間の SHA256 完全一致(`work-sha-run1==run2`= 26aa8cdf...)。ゲストは NVDIMM を**読むだけで書かない**。模型・コードは毎ブートで再構成。「Zero OS/Disk」表示は比喩でなく技術的に正確だった | `_meta/work-sha-run{1,2}.txt` / diff: 一致 |
| 2026-12-03 | 対照実験: 自由文 `ocean` | 受理→**715 tok 生成(prefill わずか123 tok)**→**初回組立即成功 390B/87insns**→実行時 #PF line 92 CR2=0x81020 ERR=0x7 が**6回同一**。パッチ `PATCH 98 98`/`cmp r8d,119`(17 tok)を毎回適用するも Applied サイズ不変(1401B)で挙動改善なし→6/6 枯渇, kernel alive。タスク文が明確でも「同一箇所に効かない実行時修復」の固定点あり | serial L209以前 / `_meta/shots/asm-label.png` |
| 2026-12-03 | ラベル検証: `asm` 手入力 | `main: mov eax, 1`+END → **assembled 5B/1insn 成功**。ラベル定義自体は可能。実行は #UD(line 1)で沙箱捕獲、kernel alive。→ "undefined label" の原因は**前方参照**(単パス・アセンブラ疑い, 確定には追加検証要)が最有力 | serial `[uasm] assembled custom_asm` 行 |
| 2026-12-03 | 処置実験: 仕様付き `pong` | 1行仕様("2 paddles, 1 ball... 20 lines. no labels")でも **2600 tok 膨張**（generation prefill は143 tok と短く、**膨張は出力側**）。"20 lines"/"no labels" 指示は無視された。line 238 invalid operand→PATCH修復後、**line 3 undefined label が6回連続**（3行目 `jnz main` の前方参照を、モデルは `jmp init` という更なる前方参照で置換し続けた）→6/6 枯渇, kernel alive。**box型の封筒崩壊(`` instruction``退化)は本3試行では再現せず** | serial L211以降 / `_meta/shots/exp-pong-end.png` |
| 2026-12-03 | 前方参照の直接検証（asm手入力2本） | **`jmp fwd`→後で `fwd:` 定義は組立成功 15B/3insns**（実行は #UD line 3, kernel alive）。**`back:` →`jmp back` も組立成功 10B/2insns**（実行は無限ループ→TIMEOUT 3000ms, APIC preempt, kernel alive）。→ **単一パス説は反証。アセンブラは双方向参照を解決する**。前回FACTS行の「前方参照が最有力」は本行で訂正 | serial `[uasm] assembled custom_asm: 15 bytes` / `10 bytes` 行 |
| 2026-12-03 | `pong` 未定義ラベルの真因 | ソース241行中 `jnz main` はあるが **`main:` 定義が不存在**。"no labels" 指示に従い定義を省略しながら参照だけ残した——**プロンプト起因の自業自縊**。アセンブラ異常ではない | `_meta/serial-exp3.log` / `_meta/pong-src.txt` |
| 2026-12-03 | **2600トークン生成上限＆zero-sweep打ち切り機構** | 自由文プログラムは model が定型の巨大ゼロ埋めstore掃除（`mov dword [rbp+0..932],0`, 約234命令）で開始し、**生成は必ず2600 tok で上限到達（`pong`/`bounce` 両方ピッタリ2600）**。スイープ終了前に切断され、後段のラベル定義とループ本体が存在しないまま組立へ。典型的死亡列： line1 `mov rbp,0x10100000` / line2 `cmp dword [rbp],0` / line3 `jnz ready`(又は `main`) → line3 undefined label。**プロンプト表現（"no labels" 有無, 仕様付き/先頭label指示）では無益**。対策方向： 変数の数を絞ってスイープを短くさせる等、2600 tok 内にラベル定義を収める工夫が必要（未検証） | serial L47-286(bounce) / `_meta/shots/exp-bounce-end.png` |
| 2026-12-03 | sendkey 小文字のみ有効 | QEMU `sendkey` は小文字キー名（`e n d` 等）のみ確実。大文字1字（`E`）や `space`/`colon` は送信失敗または無視。`bracket_left`/`bracket_right` は有効。疑似入力で文字落ちしたら小文字分割+`spc`/`shift-semicolon` 表記に統一 | 本日の sendkey 操作一連（runner ログ） |
| 2026-12-03 | zero掃除を消す3実験： 全滅 | `tiny`(fb already zeroed, do not clear)→**無視**, zf234+2600tok切れ, `jnz ready` undefined 6/6（ESCで4/6中断）。`bounce 32x32 clear only 64 bytes`→**無視**, zf233+2600tok切れ, 同死。`bounce2 begin with exactly this prologue: mov ecx,240 / fill: mov dword [rbp],0 / ... jnz fill`→**手本も写さず**, zf233+2600tok, filldef=0 loopdef=0, 同死。3種の抑制指示すべて無効 → **zero sweep はプロンプト制御不能の焼込みテンプレ**, 出力バジェットを約234 tok 恒常消費（未検証の「2640以上必要」説は不要に。上限は2600固定） | `_meta/serial-zerofix.log` / `_meta/bounce2-src.txt` / `_meta/shots/exp-bounce-end.png` |
| 2026-12-03 | 2600tok上限到達時の即時ESC運用確立 | 生成ログ `Generated 2600 tok` を検知したら 6/6 待たず ESC。`tiny` 実戦で patch 4/6 で停止成功。あわせて同一PATCH 2回出現時 ESC を前回規則から運用確認（patch3/6段階で作動） | serial 操作一連 |
| 2026-12-03 | prefillキャッシュの非確定性 | 同一プリフィルの patch 再計算が **66751ms ↔ 333ms** と大きく揺れる（キャッシュ命中が不定）。decode tok/s 以外の速度指標は当てにならない | serial 各 Patch 行 |