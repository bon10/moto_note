# 移動ログの地図

移動ログの経路の下に出す地図（背景の地図）について、どこから取り、どう書き換え、端末のどこに保存して描くかをまとめる。2026-12-13 時点の実装に合わせている。

この文書が扱うのは背景の地図だけで、経路の線・停車の印・記録のしかたは扱わない。決めた経緯は [07_requirements_revision.md](07_requirements_revision.md) の 6 章（2026-12-12、2026-12-13）にある。

## 1. 画面での見え方

### 1.1 地図が出る画面

地図の部品（`RideRouteMap`）は、次の 3 つの画面で使う。背景の地図の見た目はどれも同じ。

| 画面 | 地図の高さ | 指で動かせるか |
|---|---|---|
| 記録中の移動ログ | 画面の残り全部 | 動かせる。点が増えるたびに最後の点へ寄せる |
| 保存した移動ログ | 320 | 動かせる |
| 区間の感想の入力 | 300 | 動かせる |

### 1.2 画面の構成

保存した移動ログの画面を例にした模式図。地図・経路・出典の重なり方を示すもので、色や位置は実際の画面と細かくは一致しない。

![保存した移動ログの画面の構成](images/ride_map/screen_layout.svg)

### 1.3 変更の前後

シミュレーター（iPhone SE 第 3 世代）で、同じ経路を変更の前後のスタイルで描いたもの。経路は阿蘇の周辺に引いた見本で、実際の走行ではない。

経路全体を見たとき。変更前は青い河川名が大きく繰り返し出て経路の線と紛れ、道路の番号は出ない。

![経路全体の変更前後](images/ride_map/overview_before_after.jpg)

拡大したとき（ズーム 12 前後）。河川名はズーム 13 以上で出るので、この大きさではまだ出ない。

![拡大したときの変更前後](images/ride_map/closeup_before_after.jpg)

## 2. 地図の配信元

### 2.1 使っているもの

- **配信元**：OpenFreeMap。登録・API キー無しで、表示回数の上限なく無料で使え、商用利用もできる（[openfreemap.org](https://openfreemap.org/)、2026-12-12 に確認）。運営は寄付によるもので、稼働の保証は無い
- **スタイル**：Liberty（`https://tiles.openfreemap.org/styles/liberty`）を読み込み、本アプリで書き換えて使う（3 章）
- **地図のデータ**：OpenStreetMap を OpenMapTiles の形にしたベクトルタイル。配信されるタイルの最大ズームは 14（`https://tiles.openfreemap.org/planet`、2026-12-13 に確認）
- **出典**：地図の真下に「© OpenMapTiles Data from OpenStreetMap」を出す

### 2.2 比べた候補（2026-12-13）

利用者の好みは openstreetmap.org の「地図のレイヤー」にある「MapTiler OMT」で、交通情報としては「交通マップ」だった。各事業者の公式ページを 2026-12-13 に取得して確かめた条件は次のとおり。

| | OpenFreeMap（採用） | MapTiler OMT | 交通マップ（Thunderforest） |
|---|---|---|---|
| 登録・API キー | 不要 | 必要 | 必要 |
| 無料の範囲 | 上限なし | 月 10 万リクエスト（本アプリの描き方ではタイル 1 枚で 1） | 月 15 万タイル（ベクトルタイルは 1 枚を 10 枚と数える） |
| 無料の範囲を超えたとき | — | 翌月まで地図が止まる | 事業者から連絡が来る。急には止めないと書かれている |
| 有料の料金 | — | 月 30 ドル（50 万リクエスト。超過は千リクエスト 0.15 ドル） | 月 125 ドル（150 万タイル）から |
| 商用利用 | できる | 無料プランは非商用と開発用に限る | 規約ではできる。無料プランは事業者の裁量で提供 |
| 出典の文 | © OpenMapTiles Data from OpenStreetMap | © MapTiler © OpenStreetMap contributors（無料プランはロゴも） | Maps © Thunderforest, Data © OpenStreetMap contributors |
| 端末への保存 | 未確認 | 利用者ごとの一時的な保存はできる。まとめ取りはできない | できる。まとめ取りは上位のプランだけ |
| キーの守り方 | — | ネイティブアプリは User-Agent で制限するよう案内 | キーを制限する仕組みの記載は見つからなかった |

出どころ：[MapTiler の料金](https://www.maptiler.com/cloud/pricing/)、[MapTiler Cloud の規約](https://www.maptiler.com/terms/cloud/)、[MapTiler のキーの説明](https://docs.maptiler.com/cloud/api/authentication-key/)、[Thunderforest の料金](https://www.thunderforest.com/pricing/)、[Thunderforest の規約](https://www.thunderforest.com/terms/)。

OpenFreeMap のまま見た目を書き換えることにした理由は 3 つある。

1. **キーの置き場所が無い**：本アプリはサーバーを持たないので、API キーはアプリに埋め込むことになる。抜き取られて無料の範囲を使い切られると、地図が止まる。
2. **無料のまま公開できるかが分からない**：MapTiler の無料プランは非商用と開発用に限られ、公開するアプリで使ってよいかを規約から読み取れなかった。
3. **MapTiler OMT のスタイルをそのまま使えない**：スタイルは公開されておらず（キー無しで取得すると 403）、OpenFreeMap のタイルに当てることはできない。同じ OpenMapTiles のデータを使っているので、Liberty を書き換えて近い見た目にはできる。

確かめていないこと：MapTiler と Thunderforest のスタイルを、本アプリの地図を描く部品で正しく描けるか（キーが無いため試していない）。MapTiler の一般規約（Cloud の規約とは別のページ）。

## 3. スタイルの書き換え

`lib/features/ride_log/map_style.dart` の `rewriteRideMapStyle` が、読み込んだ Liberty を次のように書き換える。

| 対象 | 書き換え | 理由 |
|---|---|---|
| スタイルの `id` | `rideMapStyleId`（`motonote-liberty-1`）を入れる | 4.3 を参照 |
| 地形の陰影の画像 | 読み込まない | ズーム 6 以下で全世界を見るときだけ使うもので、移動ログの地図ではほとんど出ない |
| 地名・道路名・河川名 | 日本語の名前を出す。無ければローマ字、それも無ければ現地の名前 | Liberty は「Tokyo 東京」のようにローマ字と現地の文字を並べる |
| 河川名 | ズーム 13 以上で出す（Liberty は 10 以上）。字を小さく、色を濃くする | 経路全体を見たとき、青い河川名が大きく繰り返し出て、経路の青い線と紛れた |
| 道路の番号 | 記号の画像を外し、番号を文字で出す | Liberty の指定のままでは、本アプリの地図を描く部品で番号が出なかった。原因は確かめていない |
| 道路の色 | 道路の種類ごとに分ける（下の表） | Liberty は高速道路以外がどれも同じ黄色で、道路の種類の見分けがつかなかった |
| 森・水・地面の色 | openstreetmap.org の標準の地図に寄せる | 道路の色とあわせて、利用者の好みの見た目に近づける |

道路の色。道路の種類は、地図のデータ（OpenMapTiles）が持つ `class` の値。日本の国道・県道がどの種類になるかは OpenStreetMap への登録のしかたによるもので、本アプリでは確かめていない。

| 道路の種類（class） | 道路の色 | 縁の色 |
|---|---|---|
| motorway（高速道路） | `#e892a2` | `#dc2a67` |
| trunk（幹線道路） | `#f9b29c` | `#c84e2f` |
| primary（主要な道路） | `#fcd6a4` | `#a06b00` |
| secondary（その次の道路） | `#f7fabf` | `#707d05` |
| tertiary | `#ffffff` | `#8f8f8f` |
| 出入口の道（motorway 以外の `_link`） | `#fcd6a4` | `#a06b00` |
| それ以外（minor・service など） | Liberty のまま | Liberty のまま |

書き換えの内容を変えたら、`rideMapStyleId` の末尾の番号を上げる（4.3）。

## 4. 読み込みから描くまで

### 4.1 関わる部品

```mermaid
flowchart LR
  subgraph app["本アプリ"]
    screen["地図が出る画面<br>（記録中・保存した移動ログ・感想）"]
    map["RideRouteMap<br>ride_route_map.dart"]
    mapStyle["loadRideMapStyle / rewriteRideMapStyle<br>map_style.dart"]
  end
  subgraph lib["地図を描く部品"]
    fm["flutter_map"]
    vmt["vector_map_tiles<br>（VectorTileLayer）"]
  end
  subgraph device["端末の中"]
    support[("Library/Application Support/map_style/<br>スタイル・タイルの案内・記号")]
    caches[("Library/Caches/.vector_map/<br>タイルと、描いた地図の絵")]
  end
  ofm(["OpenFreeMap<br>tiles.openfreemap.org"])

  screen --> map
  map --> mapStyle
  map --> fm --> vmt
  mapStyle -- "読み込む" --> ofm
  mapStyle -- "保存する／読めないときに使う" --> support
  vmt -- "タイルを取る" --> ofm
  vmt -- "一時保存する" --> caches
```

### 4.2 流れ

地図の部品を初めて作るときの流れ。スタイルは 1 回読み込んだら、アプリが動いている間は使い回す。

```mermaid
sequenceDiagram
  participant M as RideRouteMap
  participant S as map_style.dart
  participant O as OpenFreeMap
  participant A as Application Support/map_style
  participant V as vector_map_tiles
  participant C as Caches/.vector_map

  M->>S: loadRideMapStyle()
  S->>O: スタイル（liberty）を取る
  alt 10 秒以内に読めた
    O-->>S: スタイルの JSON
    S->>A: liberty.json に保存
  else 読めない（電波が無い・止まっている）
    S->>A: 前に保存した liberty.json を読む
  end
  S->>S: rewriteRideMapStyle（id を入れ、3 章の書き換えをする）
  S->>O: タイルの案内・記号の画像を取る（読めなければ保存したもの）
  S-->>M: Style（描き方・タイルの取り先・記号）
  M->>V: VectorTileLayer を置く
  loop 見えている範囲のタイルごと
    V->>C: スタイルの id で、保存した絵とタイルを探す
    alt 保存したものがある
      C-->>V: 保存したもの
    else 無い
      V->>O: タイルを取る
      V->>C: 保存する
    end
  end
  V-->>M: 地図を描く
  Note over M: 経路の線と印は、地図が出ても出なくても上に重ねて描く
```

### 4.3 スタイルの `id` を入れる理由

vector_map_tiles（9.0.0-beta.13）は、描いた地図の絵を端末の一時フォルダに保存し、その区別にスタイルの `id` とバージョンを使う。OpenFreeMap のスタイルには `id` が無く、スタイルを読む部品（vector_tile_renderer）はそのとき `default` という `id` を付ける。そのため、どのスタイルも同じものとして扱われ、スタイルや書き換えの内容を変えても、変える前に保存された絵が出続けた。

```mermaid
flowchart TD
  a["書き換えの内容を変える"] --> b{"rideMapStyleId の<br>番号を上げたか"}
  b -- "上げた" --> c["新しい id で絵を探す<br>→ 保存したものが無い"]
  c --> d["タイルから描き直す<br>→ 新しい見た目で出る"]
  b -- "上げていない" --> e["同じ id で絵を探す<br>→ 前の絵が見つかる"]
  e --> f["前の見た目のまま出る"]
```

### 4.4 電波が無いとき・配信元が止まっているとき

```mermaid
flowchart TD
  s["地図の部品を作る"] --> q1{"スタイルを<br>読み込めたか"}
  q1 -- "読めた" --> ok["スタイルあり"]
  q1 -- "読めない" --> q2{"前に保存した<br>スタイルがあるか"}
  q2 -- "ある" --> ok
  q2 -- "無い" --> none["地図は出さず、経路の線と印だけを描く<br>次に地図を開いたときに読み込み直す"]
  ok --> q3{"見えている範囲のタイルが<br>取れるか、保存してあるか"}
  q3 -- "はい" --> draw["地図と経路を描く"]
  q3 -- "いいえ" --> blank["その範囲は地図が空のまま、経路を描く"]
```

端末に保存するものは 2 種類ある。どちらも消えても次に電波があるときに読み込み直すだけで、データの受け渡しやバックアップの対象ではない。

| 保存するもの | 場所（iOS） | 保存する部品 | 消える条件 |
|---|---|---|---|
| スタイル・タイルの案内・記号の画像 | `Library/Application Support/map_style/` | 本アプリ（`map_style.dart`） | 読み込めるたびに上書きする。自動では消さない |
| タイルと、描いた地図の絵 | `Library/Caches/.vector_map/` | vector_map_tiles | 30 日・50MB まで（vector_map_tiles の既定）。iOS が空き容量のために消すこともある |

## 5. 確かめたことと、まだのこと

- **確かめた**（2026-12-13、シミュレーター）：実際の 138.8km の移動ログを `RideRouteMap` に直接渡して描き、経路全体では河川名が出ず、道路の番号が出て、経路の線が川と紛れないこと。拡大すると河川名・道路名・地名が日本語で出ること。スタイルの `id` を変えると、前に保存した絵ではなく新しい見た目で描かれること
- **まだ**：保存した移動ログの画面を開いての確認（使ったシミュレーターでタップが届かなかった）。実機での見え方と重さ
- **残っていること**：道路の番号は文字だけで、枠は付かない

## 6. 関係するファイル

| ファイル | 役割 |
|---|---|
| `lib/features/ride_log/map_style.dart` | スタイルの読み込み・書き換え・端末への保存、出典の文 |
| `lib/features/ride_log/widgets/ride_route_map.dart` | 地図の部品。地図・経路・印・出典を並べる |
| `test/map_style_test.dart` | 書き換えのテスト |
| `test/ride_route_map_test.dart` | 地図の部品のテスト |
