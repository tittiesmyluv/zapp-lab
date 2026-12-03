# zapp-lab

Zero-App OS を macOS 上で動かし、起動・失敗モード・復旧を切り分けるためのラボ。
常用環境ではなく観測装置として扱う。

## Source of truth
- 事実: `docs/FACTS.md`
- 手順: `.clinerules/`

## 非交渉
- HVF 優先。拒否されたら TCG。リトライで粘らない
- 外付けボリュームに書かない
- `_meta/ports-before.txt` の件数（407）を壊さない