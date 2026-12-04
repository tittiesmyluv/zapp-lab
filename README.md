# zapp-lab

Zero-App OS（`llm.asm`）は、2Bモデルが x86-64アセンブリを書いてその場で動くと主張する。それを Intel Mac 1台で検証した。

学習語6つのうち通ったのは3つ。自由文は、句を積むほど別の失敗に化けた。幅3pxを超える描画は、ついに通らなかった。

以下はすべて、1台の MacBook Pro 上で実際に走らせた結果である。

> 本リポジトリは複製研究であり、カーネルもモデルも作者のもの。帰属は [NOTICE](NOTICE) を参照。

## なぜやったか

Zero-App OS は「0GBディスクで2Bモデルがアセンブリを書く」と主張する。主張が大きいので、数字を自分の環境で見たかった。手元にあったのは 2019年の MacBook Pro 1台だけで、GPUもサーバもない。

HVFで起動するまでは30分で済んだ。そこからが本題で、モデルは思った通りには書かない。書かない理由は毎回違い、句を足すと別の理由に変わる。その変化を記録するのが、このリポジトリの目的になった。

派手な成果は無い。starfieldは7回失敗して閉じた。それでも、どこで何が起きるかは残せた。

## 結果

| 語 | 種別 | 結果 | 備考 |
|---|---|---|---|
| `flappy bird` | 学習語 | ○ | 一発通過。再現 2/2、HFカードと tok/insn/バイト数が3項目一致 |
| `pong` | 学習語 | ○ | 一発通過 |
| `dino` | 学習語 | ○ | 1回目は天井死。短縮処方で2回目に救済 |
| `falling sand` | 学習語 | ✗ | 天井死、6/6枯渇 |
| `tetris` | 学習語 | ✗ | 天井死（盤面配列の展開） |
| `arkanoid` | 学習語 | ✗ | 天井死（brick配列の全面初期化） |
| `bounce`（自作） | 自由文 | ○ | 7版。句の設計で全失敗モードを突破 |
| `starfield` | 自由文 | ✗ | 7敗で閉鎖。展開→演算発明→戻り辺脱落と変質 |
| `block bar` | 自由文 | △ | 動きと3px描画は成立。視覚ゲート（32px超）に届かず |
| `block sign` | 自由文 | ✗ | cmp列挙型・call列挙型の2連敗 |
| `brick breaker` | 自由文（`arkanoid` 言い換え） | ✗ | 2打。9ストア契約がレジスタ初期化列挙に反転し天井死 |

学習語の成否は難度だけでは決まらない。**語がコーパスから引きずる荷物**に依存する。`tetris` を `block stack demo` と言い換えた瞬間、盤面配列の展開は起きなくなる（[65d64e6](https://github.com/tittiesmyluv/zapp-lab/commit/65d64e6)）。ただし描画の契約を足すと再燃する。言い換えが効くのは単一状態の動きまでで、幅を持たせた時点で破れる。

## 入手

重みとカーネルは HF から。合計 約2.5GiB。

```
mkdir -p disk run
curl -L -o disk/zero-app-os.elf "https://huggingface.co/alesha-pro/I-Deleted-Linux-ZeroApp-2B/resolve/main/os/zero-app-os.elf?download=true"
curl -L -o disk/minicpm5-2b-zeroapp-v21-q8_0.zappm "https://huggingface.co/alesha-pro/I-Deleted-Linux-ZeroApp-2B/resolve/main/zappm/minicpm5-2b-zeroapp-v21-q8_0.zappm?download=true"
```

zappm は 2,684,620,800 バイト。一致しなければ途中で切れている。

QEMU は MacPorts から。HVF 有効のビルドが入る。

```
sudo port install qemu
```

作業用のクローンを1つ作る。`cp -c` は APFS のクローンなので容量を食わない。

```
cp -c disk/minicpm5-2b-zeroapp-v21-q8_0.zappm run/zappm-work.zappm
```

## 環境

- macOS 15.8.3 / Intel Core i5-8257U（4C8T）/ 16GB / `kern.hv_support=1`
- QEMU 11.1.4（MacPorts、HVFビルド）
- ゲスト: 3GB、NVDIMM 2,684,620,800 B（`readonly=on`）

```
-machine pc,accel=hvf,nvdimm=on -smp 8 -m 3G,slots=2,maxmem=8G
-object memory-backend-file,id=nv0,size=2684620800,mem-path=run/zappm-work.zappm,readonly=on,share=on
-device nvdimm,memdev=nv0,id=nv0,unarmed=on
-kernel disk/zero-app-os.elf -vga std
```

結果は1台1ビルドのもの。ホスト差で変わりうる。

## 再現

[入手](#入手) を済ませ、`disk/` と `run/` に実体がある状態から始める。

`tools/` に打鍵ドライバがある。`sendkey` を1キー0.35秒で送り、取りこぼしを防ぐ。QEMU のモニタは FIFO 経由。

```
tools/_probe.sh start <名前>        # セッション開始
tools/_probe.sh type "flappy bird"  # 文字列を送る
tools/_probe.sh enter
tools/_probe.sh sd run/x.ppm        # スクリーンダンプ
tools/ppm2png.sh run/x.ppm          # PNG 化
```

差分計測は `tools/pixdiff.py`（変化画素数と色数）。視覚ゲートの判定はこの数値で行い、判定基準は非黒画素 32 超・色数 2 以上。

## 失敗の類型

症状の署名で分類できる。実例はハッシュで辿れる。

| 類型 | 署名 | 実例 |
|---|---|---|
| 天井死 | `Generated 2600 tok` ＋ `line N invalid operand` または `undefined label` | 多数（例: [6b05e40](https://github.com/tittiesmyluv/zapp-lab/commit/6b05e40)） |
| 天井死・store列挙型 | init で `mov dword [rbp+N],0` を数百行 | [392b9fd](https://github.com/tittiesmyluv/zapp-lab/commit/392b9fd) |
| 天井死・cmp列挙型 | 行番号と全値を `cmp`/`je` で比較 | [35539a2](https://github.com/tittiesmyluv/zapp-lab/commit/35539a2) |
| 天井死・call列挙型 | `call fill` を74回、`fill:` の定義0回 | [d986f05](https://github.com/tittiesmyluv/zapp-lab/commit/d986f05) |
| 天井死・疑似レジスタ列挙型 | `mov rNd,0` を `r8d` から `r363d` まで356本、うち `r16d` 以降は実在せず初回組立 line 26 で invalid operand 即死 | [docs/brickbreaker-v2-src.txt](docs/brickbreaker-v2-src.txt) |
| 演算発明 | CR2 の桁違い（例 `0x4203ED3E0`） | [e2b71be](https://github.com/tittiesmyluv/zapp-lab/commit/e2b71be) |
| 入力ガード封入 | 移動が `test r13d,` の下に埋まる | [77bd644](https://github.com/tittiesmyluv/zapp-lab/commit/77bd644) |
| サイレント偏差 | `jb` を `cmp/jge` に置換、デッドコード、色の独創 | [faffce1](https://github.com/tittiesmyluv/zapp-lab/commit/faffce1) |
| 視覚ゲート不通 | `nonbg` と `colors` が閾値未満 | [672e25f](https://github.com/tittiesmyluv/zapp-lab/commit/672e25f) |

## 句を足すと別の文化を召喚する

これが一番再利用できる知見。

`do not clear it` は init のゼロ掃除を止めない。`do not unroll` は描画側にだけ効く。無状態化まで上書きされる。**反復処理は、潰しても形を変えて再来する** — store列挙、cmp列挙、call列挙と変質し、いずれ2600に収束する。列挙が生き残るのは離散3ストアまで。この境界は上からも裏取れた。`block bar`（3ストア）は通ったが、`brick breaker` で幅 8px ＝ 9ストアを契約に入れた途端、列挙は**レジスタ初期化の嵐**（`mov r8d,0` から `r363d` まで356本連続。実在しない `r16d` 以降が原因で、2600 に届く前に初回組立 `line 26` で即 `invalid operand`）へ反転し、2600 天井・6/6 枯渇した（証跡は [`docs/brickbreaker-v2-src.txt`](docs/brickbreaker-v2-src.txt)）。

有効だったのは、語を捨てて言い換えること、状態スロットを20以下に絞ること、そして描画の契約を最小にすることだった。

## できなかったこと

- 幅3px超の可視化（列挙3ストアの壁）
- `tetris` `arkanoid` `falling sand`（言い換え `block stack demo` / `brick breaker` を含め閉鎖）
- パッチループへの人手介入（モデル専用。窓が1.4秒しかない）

## 決定性

同一プロンプトは同一プログラムを返す。`flappy bird` は2回とも `1,595 tok / 230 insns / 1,074 B` で、HFカードの公開値と一致した（[0341ec7](https://github.com/tittiesmyluv/zapp-lab/commit/0341ec7)、[05e711b](https://github.com/tittiesmyluv/zapp-lab/commit/05e711b)）。揺れるのは実時間だけ。

したがって**リトライは原則無効**。パッチ6回が同一内容を再生するのはこれが理由で、変えるべきは文脈であって回数ではない。

## スクリーンショット

代表を以下に置く。全61枚は [shots/](shots/) にある。

![起動直後](shots/boot-1core.png)
![flappy bird の生成結果](shots/flappy-a.png)
![#PF の赤HUDとOcean](shots/p1-hud2.png)
![Canary Crossing の実行](shots/p5-run.png)
![selftest 6/6](shots/selftest.png)
![dino の実行](shots/dino-a.png)

block bar / block sign の3px描画は画面の支配率が小さすぎるため、PixDiff の数値（nonbg/colors）で判定した。画面写真の代わりに数値が証跡になる。

## ライセンス

ハーネスと文書は MIT（[LICENSE](LICENSE)）。カーネル・モデル・重みは再配布せず、[NOTICE](NOTICE) に取得元を記す。

誤りや追試があれば Issue へ。手元の環境で同じ表が再現するか、試してほしい。

Status: 実験完了。追記は追試の結果のみ。
