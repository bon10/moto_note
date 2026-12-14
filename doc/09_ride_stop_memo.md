# 移動ログの停車のメモ（2026-12）

2026-12-13 に実装した、移動ログの停車にメモを書く機能の、画面・操作の流れ・保存の形を記録する。
対象は停車のメモだけで、停車の判定（どこで止まったとみなすか）や経路の線、地図そのものは扱わない。それらを決めた経緯は [07_requirements_revision.md](07_requirements_revision.md) 6 章にある。

この文書の画面の図は、配置と文言を示すための模式図で、実機の画面を写したものではない。地図・経路・数字は作った例で、実際の移動ログのものではない。

## 1. できること

移動ログは、同じ場所に 5 分とどまるか、走行中に歩き出すと、その地点を停車として記録し、地図に P の印を出す。
利用者は、停車ごとに 1 行のメモ（立ち寄った店の名前、「トイレ休憩」など）を書ける。

- メモは、地図の P の印か、停車の一覧の行から書く
- 保存した移動ログでも、記録中の移動ログでも書ける。ただし記録中は、走り出したあとに限る（4 章）
- メモを空にして保存すると、メモを消す
- 店名や住所は自動では入らない。停車の座標から店名や住所を求めるには、座標を端末の外へ送るか、住所のデータをアプリに入れる必要があり、「データは端末内だけに保存する」方針（[07_requirements_revision.md](07_requirements_revision.md) 2.1）と合わせて決める必要があるため、実装していない

## 2. 画面

### 2.1 保存した移動ログの画面

<img src="images/ride_stop_memo/saved_ride.svg" alt="保存した移動ログの画面" width="300">

| 番号 | 部品 | 動き |
|---|---|---|
| 1 | 地図の P の印 | タップすると、その停車のメモを書く画面（2.2）を出す。タップした印に重なって見える停車がほかにあれば、先に停車を選ぶ一覧（2.3）を出す。印の見た目の大きさは 28 で、タップを受ける範囲は 44 |
| 2 | 「停車 N 回・計 M分」 | 停車の回数と、停車していた時間の合計。停車が 1 回も無い移動ログでは、この見出しと一覧を出さない |
| 3 | 停車の行 | 始まりと終わりの時刻・長さ・メモを出す。メモが無い停車は時刻と長さだけを出す。タップすると、その停車のメモを書く画面（2.2）を出す |

停車が 5 回より多いときは、古い順にはじめの 5 回だけを出し、「残り N 回を表示」で全部を出す。開いたあとは「たたむ」で 5 回に戻す。
一日のツーリングで停車が増えると、その下の「この日の記録」と「区間の感想」が画面の外へ遠ざかるため。5 回は仮の値で、使ってみて変える。

出発（緑）と到着（赤）の旗は、タップを受けない。旗の下に隠れた P の印があれば、旗の位置をタップするとその停車の画面が出る。到着した地点での停車は、印が到着の旗の下に隠れるため。

### 2.2 メモを書く画面

<img src="images/ride_stop_memo/memo_sheet.svg" alt="停車のメモを書く画面" width="300">

| 番号 | 部品 | 動き |
|---|---|---|
| 1 | 停車の時刻と長さ | 「14:44 〜 14:59（15分）」のように出す。まだ動き出していない停車は「14:44 〜（停車中）」 |
| 2 | 「メモ」の入力欄 | 1 行。メモがまだ無い停車では、画面が出た時点でキーボードを出す。メモがある停車では、入力欄をタップするまでキーボードを出さない |
| 3 | 「保存」ボタンと、キーボードの完了キー | どちらもメモを保存して画面を閉じる。前後の空白は除いて保存する |

入力欄を 1 行にしたのは、キーボードの完了キーで保存できるようにするため。iOS の複数行の入力欄には、キーボードを閉じるキーが無い（[08_navigation.md](08_navigation.md) 1 章）。
画面の外をタップするか、下へ引くと、保存せずに閉じる。

### 2.3 停車を選ぶ一覧（印が重なっているとき）

<img src="images/ride_stop_memo/stop_picker.svg" alt="重なった印をタップしたときに出る、停車を選ぶ一覧" width="300">

| 番号 | 部品 | 動き |
|---|---|---|
| 1 | 「近くに停車が N 回あります」 | タップした印に重なって見える停車の数 |
| 2 | 停車の行 | 古い順に並べる。タップすると一覧を閉じ、その停車のメモを書く画面（2.2）を出す |

経路全体が収まる倍率では、近い停車の印が重なり、上の 1 つしか押せない（2026-12-12 の実走では、2 回の停車が約 1.5km しか離れていなかった）。
画面の上で、タップした印との距離が印の大きさ（28）より近い停車を、重なっているとみなす。地図を拡大して印が離れれば、一覧を挟まずにメモを書く画面が出る。

### 2.4 記録中の画面

<img src="images/ride_stop_memo/recording.svg" alt="記録中の画面" width="300">

| 番号 | 部品 | 動き |
|---|---|---|
| 1 | これまでの停車の P の印 | 走り出したあとは、保存した移動ログの画面と同じようにタップできる。走り出す前（出発準備中）は、タップしても何も出ない |
| 2 | 今いる地点の旗 | 停車中は、今の停車の P の印がこの旗の下に隠れる |
| 3 | 「メモ」ボタン | 停車中にだけ、「停車中」の表示の横に出す。今の停車のメモを書く画面（2.2）を出す。今の停車の印が旗の下に隠れて見えないため、ボタンを別に置いた |

## 3. 操作の流れ

印か行をタップしてから、メモを書く画面が出るまでの分かれ方。

```mermaid
flowchart TD
    tapMark["地図の P の印をタップ"] --> waiting{"記録中で、<br>まだ走り出していない？"}
    waiting -- "はい" --> nothing(["何も出さない"])
    waiting -- "いいえ" --> overlap{"画面の上で、タップした印から<br>28 より近い停車がほかにある？"}
    overlap -- "ある" --> picker["停車を選ぶ一覧<br>「近くに停車が N 回あります」"]
    overlap -- "ない" --> sheet
    picker -- "行をタップ" --> sheet["メモを書く画面"]
    picker -- "外をタップ・下へ引く" --> closed(["閉じる（何も変えない）"])
    tapRow["停車の一覧の行をタップ"] --> sheet
    tapButton["記録中の「メモ」ボタンをタップ"] --> sheet
    sheet -- "「保存」・完了キー" --> saved(["メモを保存して閉じる"])
    sheet -- "外をタップ・下へ引く" --> closed
```

保存してから、画面のメモが変わるまでの流れ。メモを書く画面は保存の結果を画面へ渡さず、データベースの変更を見張っている読み出しが、地図と一覧を描き直す。

```mermaid
sequenceDiagram
    actor user as 利用者
    participant sheet as メモを書く画面<br>(ride_stop_sheet.dart)
    participant repo as RideLogRepository
    participant db as ride_stops<br>(SQLite)
    participant screen as 移動ログの画面<br>(RideDetailScreen)

    screen->>repo: watchStops(移動ログの id)
    repo-->>screen: 停車の一覧（始まりの古い順）
    user->>screen: P の印か、停車の行をタップ
    screen->>sheet: openRideStops(停車)
    user->>sheet: メモを入力して「保存」
    sheet->>repo: saveStopMemo(停車の id, メモ)
    repo->>db: UPDATE ride_stops SET memo = 前後の空白を除いたメモ WHERE id = 停車の id
    sheet-->>user: 画面を閉じる
    db-->>repo: 行が変わった
    repo-->>screen: 新しい停車の一覧
    screen-->>user: 一覧の行にメモを出す
```

## 4. 記録中にメモを書けるとき

記録中の移動ログの状態の移り変わり。

```mermaid
stateDiagram-v2
    state "出発準備中" as waiting
    state "走行中" as moving
    state "停車中" as stopped
    state "保存した移動ログ" as saved

    [*] --> waiting: 記録を始める
    waiting --> moving: 走り出したと判定する
    waiting --> [*]: 走り出さないまま終える
    moving --> stopped: 5 分とどまる、または歩き出す
    stopped --> moving: 走り出したと判定する
    moving --> saved: 記録を終える
    stopped --> saved: 記録を終える
```

状態ごとの、メモを書ける停車。

| 状態 | メモを書ける停車 | 書く場所 |
|---|---|---|
| 出発準備中 | 無い | — |
| 走行中 | これまでの停車 | 地図の P の印 |
| 停車中 | これまでの停車と、今の停車 | 地図の P の印。今の停車は「メモ」ボタン |
| 保存した移動ログ | すべての停車 | 地図の P の印と、停車の一覧の行 |

出発準備中から走行中へ移るとき、走り出しより前の位置と停車を消す。走り出さないまま「記録を終える」を押すと、移動ログを残さない。

- 記録中でも書けるようにしたのは、立ち寄った先でその場で書けるようにするため。メモの保存は停車の行の `memo` だけを書き換え、位置を受けて停車を作る・閉じる処理は `memo` に触れないため、記録の途中で書いても互いに上書きしない
- 走り出す前に書けないようにしたのは、走り出したと判定したときに、それより前の停車を行ごと消すため。書けるようにすると、書いたメモが利用者の知らないうちに消える

## 5. データ

移動ログのテーブルと、停車のメモの位置。

```mermaid
erDiagram
    bikes ||--o{ ride_logs : "バイクを消すと移動ログも消える"
    ride_logs ||--o{ ride_points : "経路の位置"
    ride_logs ||--o{ ride_stops : "停車"
    ride_logs ||--o{ ride_segment_comments : "区間の感想"

    ride_logs {
        TEXT id PK
        TEXT bike_id FK
        TEXT status
        INTEGER started_at
        INTEGER departed_at "走り出したと判定した日時。判定するまでは NULL"
        INTEGER ended_at
        REAL distance_meters
    }
    ride_stops {
        INTEGER id PK
        TEXT ride_log_id FK
        INTEGER started_at "停車の始まり"
        INTEGER ended_at "動き出した日時。停車中は NULL"
        REAL latitude
        REAL longitude
        TEXT memo "停車のメモ。付けていなければ空文字（スキーマ 7 で追加）"
    }
    ride_points {
        INTEGER id PK
        TEXT ride_log_id FK
        INTEGER recorded_at
        REAL latitude
        REAL longitude
    }
    ride_segment_comments {
        TEXT id PK
        TEXT ride_log_id FK
        INTEGER start_at
        INTEGER end_at
        TEXT body
    }
```

図の列は、関係と停車のメモを説明するのに要るものだけを挙げた。全部の列は `lib/core/database/app_database.dart` にある。

### 5.1 メモを停車と同じテーブルに置いた理由

感想は記録本体と別のテーブルに分ける方針（[07_requirements_revision.md](07_requirements_revision.md) 2.3）があり、区間の感想は `ride_segment_comments` に分けてある。停車のメモは分けず、`ride_stops` の列にした。

- 分ける目的は、バイクを譲渡するときに感想だけを除いて履歴を渡すこと。移動ログは位置を含むため、譲渡では移動ログごと渡さない（同 3.2）。メモだけを除いて停車を渡す場面が無い
- 停車 1 回につきメモは 1 つで、停車を消せばメモも要らなくなる

### 5.2 スキーマの移行

`memo` はスキーマ 7 で足した。アプリを更新した端末では、開いたときの元のスキーマによって次のように移行する。

| 元のスキーマ | `ride_stops` の状態 | 移行 |
|---|---|---|
| 4 以前 | テーブルが無い | 今の定義（`memo` を含む）でテーブルを作る。列を足す処理は通らない |
| 5・6 | `memo` の無いテーブルがある | `memo` の列を足す。すでにある停車は、メモが空文字になる |
| 7 | `memo` がある | 何もしない |

## 6. 実装の場所

| ファイル | 役割 |
|---|---|
| `lib/core/database/app_database.dart` | `ride_stops` の `memo` の列と、スキーマ 7 への移行 |
| `lib/models/ride_log.dart` | `RideStop` の `memo` |
| `lib/features/ride_log/providers/ride_log_provider.dart` | `saveStopMemo`（メモの保存）と `watchStops`（停車の読み出し） |
| `lib/features/ride_log/widgets/ride_stop_sheet.dart` | メモを書く画面、停車を選ぶ一覧、停車の行、時刻と長さの書式 |
| `lib/features/ride_log/widgets/ride_route_map.dart` | P の印のタップと、重なって見える停車の判定。出発・到着の旗がタップを受けないこと |
| `lib/features/ride_log/screens/ride_detail_screen.dart` | 保存した移動ログの停車の一覧と、記録中の「メモ」ボタン |

## 7. テスト

| ファイル | 確認していること |
|---|---|
| `test/app_database_migration_test.dart` | 5.2 の移行：スキーマ 6 のデータベースを開くと `memo` の列が足され、すでにある停車がメモ空で残ること |
| `test/ride_log_test.dart` の「停車のメモ」 | メモは前後の空白を除いて保存し、空にすると消えること。停車の時刻と長さの書式。一覧の行と P の印からメモを書いて保存できること。5 回より多いときは 5 回だけを出すこと。記録中は走り出したあとだけ書けること |
| `test/ride_route_map_test.dart` の「停車の印のタップ」 | 離れた印は 1 件、重なって見える印は全件を古い順に渡すこと |
