# moto_note

バイクの整備記録アプリ（Flutter）。開発の手順は [DEVELOPMENT.md](DEVELOPMENT.md)、仕様は [doc/](doc/) にある。

## 文書

- `doc/` は仕様・要件を定義する場所。確認作業の記録（「確かめたこと」）・未確認の一覧・進み具合・推測は書かない。それらは PR の検証項目と利用者への報告に書く
- 文書の種類ごとの「書くもの・書かないもの」の定義は [.claude/rules/doc.md](.claude/rules/doc.md)。`doc/` を作る・直すときは `doc-maintain` スキルの手順に従う
- 実装を変えたら、同じ作業の中で `doc/`・`README.md`・`DEVELOPMENT.md` の古くなる記述も直す
