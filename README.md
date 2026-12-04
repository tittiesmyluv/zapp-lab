# zapp-lab — Zero-App OS 上の LLM 自律コード生成の実証研究

Zero-App OS（x86-64 自作砂-box OS）の Ring 3 に、LLM が打鍵した自然文 spec から
x86-64 アセンブリを生成させて動かし、**どんな語が通り、どんな語が落ち、
落ち方はどこで判別できるか**を独立検証するラボ。

- 事実（生データ）: `docs/FACTS.md`
- spec 書式・ABI・語彙成功率表: `docs/SPEC.md`
- 操作手順: `.clinerules/`

## 環境

- macOS 15.8.3 / Intel x86_64（i5-8257U, HVF 有効）
- パッケージ管理は MacPorts のみ。QEMU は `/opt/local/bin/qemu-system-x86_64`
- アクセラレータは `-accel hvf` 第一候補、拒否時のみ `-accel tcg -cpu max`
- ゲスト RAM 3GB + NVDIMM バッキング 2,684,620,800B
- ディスプレイ `-display cocoa` 1024x768x32

## 再現手順

全操作は `tools/_probe.sh` サブコマンドで行う。

```
bash tools/_probe.sh start          # ログ退避→FIFO→QEMU(HVF)起動
bash tools/_probe.sh type '<spec>'  # 直接入力を serial へ打鍵（AI が uasm 生成）
bash tools/_probe.sh k UP           # sendkey（UP/DOWN/LEFT/…, dot 注意）
bash tools/_probe.sh sd _meta/shots/x.ppm   # screendump
bash tools/_probe.sh stop           # monitor quit
bash tools/ppm2png.sh               # shots/*.ppm → png/ へ一括変換
python3 tools/pixdiff.py a.ppm b.ppm        # 2枚の画面差分 px 数（動作確認）
python3 tools/_extract_runs.py _meta/serial-xxx.log  # 生成ログから実行記録抽出
```

生成の成否は serial log の署名で判別する（`docs/SPEC.md` 失敗分類節）。
 PATCH は**決定的ミラー**（同じ壊れた行を 6 回再生する）ため、
 同一 spec の同語再挑戦は無意味。対抗手段は語の言い換え。

## 主な成果物

- 語彙成功率表（flappy/pong/gamma/dino…tetris/arkanoid/starfield）: `docs/SPEC.md`
- 決定的生成的失敗モードの分類と実例コミット: 次節
- スクリーンショット: `_meta/shots/png/*.png`（元 PPM は同 zip）

## 失敗の分類（質ごと）

| 類型 | 署名 | 実例 | コミット |
|---|---|---|---|
| 天井死 | 出力が 2600 tok で切断→`invalid operand`/`undefined label` 等の断切 | starfield 連敗, tetris, arkanoid, block sign 系列（store列挙→**比較連鎖列挙**→**call列挙**と反復処理が形を変えて再燃） | `65d64e6` `e2b71be` `939988c` |
| 演算発明 | wrap 等をモデルが自前発明（符号付き比較・戻り辺脱落）→ #PF | starfield v5/v6（CR2=0x4203ED3E0） | `e2b71be` `55c92e8` |
| 入力ガード封入 | 全描画/移動が入力ビットガード内に閉じ idle 化 | falling sand 初版, γ初期 | `faffce1` |
| silent deviation | fault 0 のまま期待と異なる動作（結合漏れ/1px描画/色無視/jb→and置換） | γ-v6, block stack v1, dino | `77bd644` `392b9fd` `939988c` |
| 視覚ゲート不通 | 組立 OK・稼働するが描画面積がゲート下限未満 | block stack v1(nonbg=0), block bar(nonbg=3) | `392b9fd` |

落ちた記録（starfield 7 敗の経過は `55c92e8` 前後の FACTS 各行）は
成功 以上に再現性検証の価値があるため全行程を残す。

## 制限事項

- `_meta/` 配下の log・ppm は実験の都度上書きされうる。恒久記録は本 doc 群とコミット履歴
- `~/dev-env`、`~/pwn-dev` は別リポジトリ（触らない）
- 詳細な実験規約は `AGENTS.md` と `.clinerules/` を参照
