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

## 語彙成功率表（最終・2026-12-03）
| 語 | 結果 | 主死因 |
|---|---|---|
| flappy bird | ○ 一発通過(再現含め 2/2) | - |
| pong | ○ 一発通過 | - |
| gamma(自作語) | ○ v7 で成立 | 句で全失敗モード克服 |
| dino | ○ 2回目 | v1=天井死→砂レシピで救済 |
| falling sand | ✗ | パッチ混線·天井未達成 |
| starfield | ✗ 7敗で閉鎖 | 展開文化→wrap 発明→戻り辺脱落 |
| tetris | ✗ 1回 | 天井死(slot上限句をOverride) |
| arkanoid | ✗ 1回 | 天井死(formula句をOverride) |
| block stack demo（tetris言い換え） | △ | 単一状態は通過(113B)。可視化句を足すと天井死(v2/v3) |
| block bar（tetris言い換え・第2案） | △ | **210tok初回組立OK**(126B/22insns)。動き+列挙3行描画は天井死しない。ただし1px幅3行=3pxは視覚ゲート閾値(>32px)未満で不通。wrapはcmp/jge符号付き発明 |
| block sign（block bar拡幅・36ストア列挙） | ✗ 1回 | **天井死(2600tok)。再燃**。"same twelve offsets"×3色の反復構造が r9 カウンタループ+`cmp r9d,0..220`比較連鎖の列挙文化を召喚(`line 470 invalid operand`)。**列挙の上限測定値: 同一パターンの3回以上の再利用はループ一般化を誘発する** |
| block sign v2（ループ受入+色ビット判定） | ✗ 1回 | 比較連鎖抑制は的中(`test bl,1`句でcmp連鎖消滅)。だが**`call fill` を74回列挙し `fill:` 定義0回**で再天井(`line 409 invalid operand`)。膨張は消えず別形態（ヘルパ呼出列挙）へ反転。列挙反転の3型が揃った: store列挙→cmp列挙→call列挙。**幅>3px の描画は現行枠で閉じる。series 完結** |

## 複雑度の法則（確定）
- 単一〜少数エンティティ語は短縮処方（`keep it under N tokens, no unrolled loops, no more than 4 state slots`）で通る
- 盤面·グリッド·配列をコーパスが運ぶ語は、句·設計指令·slot上限のいずれでも通らない。2600 天井→切断→`invalid operand` / `duplicate label` の切断署名で判別
- 救済は不可能ではないが、語の呼び方を変える（例: `block stack demo`）ほど効く。同じ語への再挑戦は決定性ゆえ無意味
- 色指定は無視されることがある（dino: 白/灰/緑指定→シアン/赤/紫で描画）。視覚ゲートは輝度と動的差分で判定しており実害なし
- 分歧指示は同等の別命令に置換されることがある（v1: `jb wrap` 指示→`and eax,159` マスクで実装）。機能等価なら合格扱い
- 描画量は可視ゲート基準を下回ることがある（block stack v1: 白1px のみで `nonbg=0`）。1エンティティでも描画は幅持ち（≥4px 四方）を命じる

## silent deviation（型）
- 符号なし比較 `jb` を `cmp/jge` の符号付きペアに置換（starfield v6, block bar v1）。X が正域なら実害なし
- 計算だけして使わないデッドコードを挟む（block bar v1: `shr ecx,3`/`and edx,7`）
- 色指定は無視されることがある。白/灰/緑を命じてもシアン/赤/紫で描かれる（dino v2）
- いずれも契約が満たされる限り合格。句を足して矯正しない（矯正句が別の文化を召喚する実績あり）

## 法則の限界（block stack demo 検証, 2026-12-04）
- tetris→block stack demo への言い換えは、単一状態の動きだけなら有効（v1: 113B/24insns 組立OK、
  エッジ検出自前創作付き）。法則は「単一状態に限る」条件付きで成立
- ただし可視化のための句（`4x4 square` / `nested loop` / `same ... as before` 参照）を足すと
  同じ語でも盤面文化が再召喚され 2600 天井（v2: line 238, v3: line 3 undefined label）
- v3 の署名: 冒頭 `jnz main` だけ出て `main:` 定義が切断で消える → `line 3: undefined label` が6回ミラー
- 実務的帰結: 動きの契約と描画の契約を同時に積むと再膨張する。可視性は1行の列挙ストアで与え、
  「square」「nested loop」の語は避ける（未検証: 列挙ストア句単独での回避）

