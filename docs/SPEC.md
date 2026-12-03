# uasm spec テンプレート

## 必須句
1. `The framebuffer is already cleared, do not clear it.`
   sandbox_reset_160 が開始時にゼロ化する。掃除は無駄
2. `After ready:` 移動を run-once ブロックの外へ拘束する
3. `every label you jump to must be defined` 未定義ラベルは組立エラー
4. 色は実リテラル `0x00FFFFFF`。`7` はほぼ黒でゲートを通らない
5. 座標計算は同一行の水平方向に単純化する
6. （ STARFIELD 用追加 ）繰り返し要素は `repeat using one loop counter, do not unroll`。直線展開は 2600 tok 天井に触れる
   ※ 2026-12-03 追記: **この句は starfield では無効だった**（init/演算とも星単位展開が分布デフォルト）。
   無状態設計・短縮指示でもoverride される。starfield は現状プロンプト参照で不通と考えること

## ABI（sandbox_run_frame160）
- r15 = 0x20400000 (160x120 XRGB8888)
- r14 = 640 (行ストライド)
- r12d = ticks_ms
- r13d = input_bits (bit0 L / 1 R / 2 U / 3 D / 4 Action)
- 戻り eax=0 継続、eax=1 終了
- Arena 0x10100000。[rbp] run-once フラグ、[rbp+4]=X、[rbp+8]=Y

## 禁止
- `.` と `>` は打鍵ドライバで落ちる。`if X greater than 159` と書く
- 括弧外の `rax*4`。倍は imul か shl
- 直線展開のゼロ掃除

## バッファ境界
- fb160 は 0x20400000 から19ページ (77,824 B)。76,800 B を超えた数ページは書けるが越えると #PF

## 実績（γ-v7, 2026-12-03）
- spec 明示により自走アニメ成立: 204B/49insns、初回OK、fault 0、7分以上連続 wrap 移動
- 句なし時の失敗モード: 入力ガード封入(v1静止)、未定義ラベル(v2)、FB境界越え #PF(v3)、
  黒色で visual gate 落ち(v4)、call ヘルパ結合漏れの silent fail(v6)

## 句の限界（starfield 4連敗+v5 で測定）
- init のゼロdumpは句で消えない。`do not store any zero words` も無効
- `do not unroll` は描画側にのみ効く。init には刺さらない
- 無状態化（演算で位置を導出）も分布に上書きされる
- **ただしスロットを20以下に落とすと天井死は消える（実証: 2600→158 tok、初回組立OK）**
- 残る死因: wrap 等の演算をモデルが自前発明して #PF。
  対策句案（未検証）: 「use the exact wrap formula written above, invent no other arithmetic」

## 天井死の判定
- 症状行が `undefined label` や `invalid operand` で、かつ 2600 tok 到達なら
  内容の誤りではなく天井死。パッチは6回とも同一を再生するので即 ESC

## アドレス計算
- Yは負にしない。wrapは符号なし比較（jb）で行う
- 32bitの imul は上位32bitをゼロ埋めするため、負値が巨大な符号なし添字になる
- 症状が CR2 の桁違い（例 0x4203ED3E0）なら、負インデックスの疑い
- 戻り辺つき wrap ループ（`jmp wrap` 形）は backward 辺を落とされる事故が起きた
  （starfield v6: 1回引きのみ出力、ticks 未還元のまま PF）
- 代替案（未検証）: wrap を分岐でなく mask で畳む（`and edx,63` 等、Y を必ず範囲内に）

