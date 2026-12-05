# muse-scripts

muse（アレクサンダー）が書いたスクリプトのストック。

## ルール

1. 関数・メソッド単位でコメントを書く
2. 言語ごとにフォルダ分けする（`python/`, `bash/`, …）

## スクリプト一覧

| ファイル | 内容 |
|---|---|
| `python/bulk_trash_2026-12-04.py` | Gmailで不要な送信者グループのメールを一括でゴミ箱へ移す（再開可能・ログ付き） |
| `python/proxy_relay.py` | VM内Chrome用に egress プロキシへ中継するローカルプロキシ（127.0.0.1:18080 → 198.19.0.1:3128） |
| `bash/setup_vm_gui.sh` | VMに仮想GUI環境を構築する（Xvfb/openbox、Claude Desktop、Chrome のインストール） |
| `bash/start_gui_session.sh` | 仮想GUIセッションを起動する（Xvfb :99、openbox、dbus、gnome-keyring解錠） |
| `bash/launch_claude_desktop.sh` | Claude Desktop を仮想ディスプレイで起動する |
| `bash/launch_vm_chrome.sh` | VM内Chromeを HTTPS が通る構成（中継プロキシ＋専用HOME＋CA取込）で起動する |
