---
name: project-knowledge
description: >
  プロジェクトの意思決定・調査・バグ解決・参照資料・学び・作業状態・journal を記録・参照・更新する。
  「意思決定を残して」「決定記録(ADR・PDR)に追加して」「PDRに残して」「調査結果を残して」「学びを残して」
  「このURLを保存して」「棚卸しして」「ナレッジ管理を始めて」「引き継ぎを残して」「日誌に書いて」「今日の出来事を記録して」
  「議事録を残して」などのフレーズや、docs/ 配下の decisions・knowledge・learnings.md・STATUS.md・journal を扱う時に使う。
  依頼が無くても、方針・技術選定を決めた直後、調査やバグ原因の特定を終えた直後、作業が途中のままセッションを終える時にも使う。
  このスキルの書式で記録しているか、記録の書式がまだないプロジェクトで使う。
  別の書式で記録しているプロジェクトと、project-template 導入済みのプロジェクトでは使わない(使い分けは本文冒頭)。
---

# project-knowledge スキル

## 使い分け

このスキルの書式で記録しているか、記録の書式がまだないプロジェクトで使う。
別の書式で記録しているプロジェクト(`docs/` などに、このスキルの書式でない決定・調査の記録が既にある)と、project-template 導入済みプロジェクト(`docs/decisions/_template.md` がある)では使わない。
既存の書式に従い、project-template 導入済みの場合はそちらの AGENTS.md と `_template.md` に従う。書式を変えるかはユーザーに確認する。

プロジェクトのナレッジ(意思決定・調査・参照資料・学び)の記録・整理ルール。
[project-template](https://github.com/horatjp/project-template) と同じ方式の単体利用版。

## 書き込みルーティング

「後で書く」はしない。会話中・出来事の直後に都度書き込む。
ただしレビュー・調査など読み取りだけを求められた依頼では、勝手に書き込まず記録の作成を提案する。
書く前に既存ファイルをファイル名と `description` で走査し(全文は開かない)、
主題が同じものがあれば新規作成せず更新する(編集前に候補の本文を必ず読む。
ただし decisions の決定内容の変更は、更新ではなく下記運用ルールに従い新規記録で置き換える)。
置き場が無ければその時に作る。
認証情報(パスワード・API キー・トークン)の値は記録に書かない。場所だけ書く。

| 何が起きたか | 書き先 | 内容 |
|---|---|---|
| 方針・技術選定・設計・制約を決めた | `docs/decisions/YYYY-MM-DD-topic.md` | 決定記録 =「なぜ」。**「採用しない」と決めた場合も、その決定を1件の記録として残す** |
| 技術を調査した / バグを解決した / 一次資料・URLを参照した | `docs/knowledge/topic-subtopic.md` | 1件1ファイル。調査の結論は書くが、**採用の決定は decisions へ分け、両者を相互にリンクする** |
| AI自身の作業のしかたで失敗した | `docs/learnings.md` | 下記ゲートを通過したもののみ |
| 作業が途中のままセッションを終える / 次回への引き継ぎがある | `docs/STATUS.md` | **上書き型の1枚**。常に最新の現在地だけを保つ |
| 出来事・やり取り・打ち合わせ・経過があった(コミットにならない出来事) | `docs/journal/YYYY-MM-DD.md` | **追記専用**の時系列ログ。下記「journal」 |

learnings のゲート(3条件すべて「はい」のときのみ追記):
①根本原因を特定できた ②同じパターンが再発し得る ③次回の行動を「する/しない」で明記できる

## journal(出来事の時系列)

「いつ何が起きたか」を残す。コードが中心でコミット履歴(git log)で時系列が足りるプロジェクトでは作らない。
生活・家族・事業・運営のように、コミットにならない出来事が多いプロジェクトで使う(`docs/journal/` が無ければ、
必要になった時に作る)。書き方は project-template のワークスペース層の journal と同じ:

- 1日1ファイル `docs/journal/YYYY-MM-DD.md`。その場で書く。**追記専用**(過去のエントリはリンク補完・明白な誤字のみ直してよい)
- 書くのは**起きた事実**(誰が・何を・どうなった)。推測・評価は事実と分けて書く
- 後の作業が前提にする判断は、その場で `docs/decisions/` に決定記録を起こし、journal には1行とリンクだけ残す。
  宿題・open な事項は `docs/STATUS.md` へ(journal にも記録として残す)。調べたことは `docs/knowledge/` へ
- 受け取った資料は `docs/knowledge/files/` に置き、journal からリンクする
- 読むときは直近の1〜2件だけでよい(全部は読まない)

```markdown
# YYYY-MM-DD

## 出来事

- (箇条書き)

## 打ち合わせ・やり取り: <件名>

- 日時・相手:
- 内容:
- 決まったこと: (前提になるものは decisions へ記録してリンク)
- 宿題: (STATUS にも転記)
```

仕様書・アーキテクチャ概要・セットアップ手順・Runbook など「現在の姿」を書く生きた
ドキュメントは**このスキルの対象外**。通常のドキュメントとして docs/ 配下に置き、
基盤ごと整えたい場合は後述の project-template 導入を提案する。

## frontmatter(decisions / knowledge のみ。learnings・STATUS・journal には付けない)

```yaml
---
type: decision          # decisions/ は decision。knowledge/ は research(調査・バグ解決) | reference(一次資料・URL・外部仕様)
title: <一言>
description: <一行要約。ファイルを開かずに関連判断できる粒度で>
status: <draft|stable>   # decisions は draft(承認待ち) で起こし、承認で stable(現行)。knowledge の既定は stable。deprecated は無効
superseded_by:          # deprecated のとき必須。置き換えたファイル名
stale_after:            # 任意(YYYY-MM-DD)。reference は特に推奨(外部情報は腐る)
tags: []
generated:
  by: agent:<tool-name>@<role>   # 例: agent:claude-code@coder。人間は human:<id>。role 未指定なら @general
  at: YYYY-MM-DD
verified: []            # 空=未検証。書式: [{by: agent:<tool>@reviewer | human:<id>, at: YYYY-MM-DD}]
---
```

本文の目安 — decision: 背景(一般論でなく実際に起きている問題。前提事実の出所。本文だけで分かる要点)/
決定と理由(適用範囲。必要なら決めないことと委譲先)/ 検討した代替案 / 影響範囲 /
再検討の条件(例外・暫定措置は有効期限か解除条件も)。進捗・タスク・決定の理由に関係しない実装詳細は書かない。
research: 調査背景 / 比較・評価 / 結論。バグ解決: 症状 / 原因 / 修正 / 再発防止のシグナル。
reference: URL / なぜ保存したか / 要点の抜き書き。
learnings: `## YYYY-MM-DD: <一言>` + **Signal**(起きそうな状況)/ **Root Cause** / **Prevention**。
`docs/learnings.md` を新規作成するときは、ゲート3条件とこの書式を冒頭のHTMLコメントとして書き込む。
STATUS: 見出しは project-template と同じ「現在の目標 / 進行中 / 次の一手 / 保留・未解決 /
最終更新(日付・更新者)」。**追記せずファイル全体を上書きする**
(過去の状態は残さない — 履歴は git が持つ)。決めたこと・分かったことは STATUS に書かず
decisions / knowledge へ書き、STATUS からは要点とファイル名の参照だけにする。
大きさの目安は100行以下(超えそうなら decisions / knowledge へ移し、参照だけ残す)。
引き継いだ作業が完了したら「次の一手」を「なし」へ更新し、古い引き継ぎを残さない。

## 運用ルール

- **承認**: 決定はまず `status: draft` で起こし、ユーザーの承認が確認できたら同じファイルで `stable` にする
  (重要度によらない。AI の判断だけでは stable にしない)。
  決める内容に未決事項が残る間は draft のまま。暫定採用は採る内容・適用条件・再検討の条件を明記して承認を得る
- **既存の決定の編集**: 誤字・補足(決定は不変)はそのまま直す。決定内容の変更は新しい記録を起こし、
  それが承認され適用が始まった時点で旧を `status: deprecated` + `superseded_by` にする(それまでは旧が現行)。
  迷うときだけユーザーに確認する
- **verified**: 実際に中身を確かめた主体だけが付ける。書いた文脈そのものは不可。
  別セッション・別の AI・人間は可(別ベンダー推奨)。架空の検証者を書かない。
  本文の内容を変更したら既存の `verified` を削除する(誤字修正は除く)
- **読むとき**: `stable` の決定はユーザー承認済みとして根拠にしてよい。`draft` の決定と、`verified` が空の knowledge は参考扱いとし、
  重要な判断の根拠にする前に検証する。`deprecated`・`stale_after` 超過は判断根拠にしない(超過を見つけたら
  更新か deprecated 化をユーザーに提案する)。
  2026-11-10 より前に作った `stable` の決定は、本文に承認の出所が無ければ承認済みとして扱わず、ユーザーに確認を提案する(`status` は勝手に書き換えない)。
  不備(リンク切れ・欠けたフィールド)があっても読み取りを止めず、修正提案として報告する
- 暫定の運用・期間限定の決まりは、decisions・knowledge・learnings のどれでも有効期限か解除条件を書く。
  終わったら消さずに「旧記録」と明記し、現在形の指示のまま残さない。decisions は既存の手順に従う
  (新しい決定で置き換え、旧を `status: deprecated`)。後継がなく解除するだけなら、解除を決めた新しい決定記録を `superseded_by` に指定する
- 既存の決定が関わる領域を変更するときは、着手前に関連する decisions を確認する
- `docs/STATUS.md` があるプロジェクトで作業を始めるときは、まず STATUS を読んで現在地を把握する
- 作業の区切りでは、言われなくても STATUS と決定・調査をその場で書く(書き込みを許された範囲に限る)。
  ユーザーに `/clear`・`/compact` を頼まない。
- 日付は環境の現在日付を確認して書く。記憶から推測しない
- そのプロジェクトのコード・構成に依存しない汎用的な知見は、プロジェクト内に書かず
  保存先をユーザーに確認する

## 棚卸し
<!-- 棚卸しの手順は ~/projects/project-template/.agents/skills/tanaoroshi/SKILL.md と同じに保つ -->

1. **決定・ナレッジの鮮度点検** — `docs/decisions/`・`docs/knowledge/` (`_template.md` は除く)を走査する。
   `stale_after` 超過は現状と照合して更新か `status: deprecated` 化を提案する。
   `deprecated` に `superseded_by` が無ければ後継の明記、動きの無い `draft` は承認後の `stable` 化か破棄を提案する。
   今の運用・手順・予定を書いた記録は、期限に関係なく実物(コード・設定・実際の運用)と照合する。変わりやすいものから見る。
   できれば別ベンダーのモデルに読ませて候補だけ出し、消すかはユーザーが決める。「記憶も棚卸しして」と言われたら、AI ツールの記憶フォルダも対象にする。
   別ベンダーのモデルに読むだけで1ファイルずつ読ませ、実物と照合する。結果はリポジトリに入れず一時フォルダに置き、直す案と消す候補を見せる。
2. **learnings の昇格** — `docs/learnings.md` を読み、繰り返し効いている学びの昇格先を提案する。
   機械的に強制できるものは hooks、パス限定のものは `docs/rules/`、多段階の手順はスキル、それ以外の恒常ルールは AGENTS.md。
   承認後、元のエントリは `→ 昇格: <昇格先>(YYYY-MM-DD)` の1行に畳む(経緯は git と昇格先に残る)。
3. **上限チェック** — AGENTS.md と `docs/learnings.md`(各100行)の行数を確認する。
   上限に近いか超えていたら「この行を消したらAIがミスするか?」で棚卸しを提案し、削除候補と移し先を示す。
   `docs/STATUS.md`(目安100行以下)も確認し、上限に近いか超えていたら決定は decisions、調査は knowledge へ移して参照を残す案を出す。
   knowledge の1ファイルが30KBを超えたら、目次か分割を提案する。
4. **現在地の整理** — `docs/STATUS.md` から、済んでいるのに残っている項目・動きの無い「次の一手」を洗い出し、消し込み・見直しを提案する。
5. **実行** — 根拠付きの提案をまとめ、ユーザーが承認した分だけ実行する。

## 報告

読み書きをサイレントで行わない。書き込みは個別に報告し、読み込みはまとめて1行で報告する。

## project-template への移行

記録だけでなくプロジェクト基盤ごと整えたい場合(AGENTS.md・変更スペック・hooks 等)は
project-template の導入を提案する。記録の形式(frontmatter・置き場・STATUS の見出し)は
project-template と同一なので、既存の `docs/` は変換せずそのまま使える。ユーザーの承認後:

移行の前に、既存の `stable` の決定の承認の出所を確かめる(確かめ方は上の「読むとき」と同じ)。確かめられない決定が残るうちは移行しない(ユーザーが確かめるか、`draft` に戻すと決めてから進める)。

1. `gh repo clone horatjp/project-template <tmp> -- --depth 1` で取得し、`templates/repo/` のうち、
   まだ無いファイルを全部コピーする。
   既存の `docs/decisions/`・`docs/knowledge/`・`docs/learnings.md`・`docs/STATUS.md`・`docs/journal/` は上書きしない
   (`docs/journal/` は project-template のリポジトリ層には無い。移行後もそのまま使い続けてよい)
2. 既存の `AGENTS.md`・`CLAUDE.md`・`.claude/settings.json`・`.codex/hooks.json`・`.gitignore` は上書きしない。
   足す中身(hooks の項目・除外の行)の統合案を見せ、承認を得てから統合する。
   統合のあと、使う環境(Claude Code・Codex)ごとに、未承認の proposal の隣に `design.md` を書こうとして止められることと、認証情報の検査が動くことを、実際の Claude Code・Codex で確かめる(`scripts/hooks-selftest.sh` は台本だけの確認で、設定に登録されているかは分からない)。確かめられない環境や検査は未確認と書く。
3. `docs/PROJECT.md` と `docs/requirements.md` を、既存の記録から埋める。推測で埋めず、
   不足はユーザーに聞く
4. 移行後は、このスキルではなくプロジェクトの `AGENTS.md` と `_template.md` に従う
