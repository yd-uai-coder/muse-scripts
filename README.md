# muse-scripts

museが書いたスクリプトのストック。

## ルール

1. 関数・メソッド単位でコメントを書く
2. 言語ごとにフォルダ分けする（`python/`, `bash/`, …）

## スクリプト一覧

| ファイル | 内容 |
|---|---|
| `python/bulk_trash_2026-12-04.py` | Gmailで不要な送信者グループのメールを一括でゴミ箱へ移す（再開可能・ログ付き） |

## スキル

museが作成したカスタムスキルは `skills/` 配下に、スキル名の `.md` ファイルとして置く。

| ファイル | 内容 |
|---|---|
| `skills/gemini_conversation.md` | Geminiとの会話の手順（解釈メモ、反証ラウンド、橋渡しスクリプト経由の実行ルール） |
| `skills/blind_ideation.md` | ブラインド案出し：封印方式でmuseとGeminiが独立に案を出し、開封後に比較・評価・絞り込みを行う手順 |
| `skills/recursive_blind_ideation.md` | 再帰ブラインド案出し：ブラインド案出しを木構造に適用し、プロジェクトテーマを提案書まで育てる手順 |
| `skills/ai_conversation_gate.md` | AI会話ゲート：AI同士の会話の暴走・逸脱を止める多層ゲートの設計・運用仕様 |
| `skills/responsive_html_presentation.md` | レスポンシブHTML提案書フォーマット：横スクロール＋scroll-snapのカルーセル型スライド仕様 |
| `skills/last_train_check.md` | 終電チェック：現在位置から目的地までの今日の終電と出発リミットを提示する手順 |
| `skills/alexander_avatar_images.md` | アバター画像生成：トレードマーク3点の固定と視聴者基準の方向指定の手順 |

## パッケージ

関連するスクリプト一式は `packages/` 配下にパッケージとしてまとめる。

| パッケージ | 内容 |
|---|---|
| `packages/claude-dt-gui/` | VM仮想GUI環境（Xvfb、Claude Desktop、Chrome疎通）の構築・起動スクリプト一式。経緯・方針・結果・課題はパッケージ内の README を参照 |
