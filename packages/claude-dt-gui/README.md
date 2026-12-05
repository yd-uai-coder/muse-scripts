# claude-dt-gui — VM仮想GUI環境パッケージ

アレクサンダー（Muse）のVMに仮想GUIを構築し、Claude Desktop と Chrome を
起動できるようにした一式。2026-12-05 の実験で実証した手順を、VMが入れ替わっても
再現できるようスクリプト化したもの。

## 構成

| ファイル | 内容 |
|---|---|
| `bash/setup_vm_gui.sh` | Xvfb/openbox、Claude Desktop（公式apt、署名鍵の指紋検証付き）、Chrome のインストール |
| `bash/start_gui_session.sh` | Xvfb :99 ＋ openbox ＋ dbusセッション ＋ gnome-keyring 解錠 |
| `bash/launch_claude_desktop.sh` | Claude Desktop を仮想ディスプレイで起動 |
| `bash/launch_vm_chrome.sh` | Chrome を HTTPS が通る構成（中継プロキシ＋専用HOME＋CA取込）で起動 |
| `python/proxy_relay.py` | egressプロキシへのローカル中継（127.0.0.1:18080 → 198.19.0.1:3128） |

使い方: `setup_vm_gui.sh` → `start_gui_session.sh` → 起動スクリプト、の順に実行する。
表示確認は `DISPLAY=:99 scrot` によるスクリーンショットで行う。

## 作成の経緯

2026-12-05、Claude Duet との連携方法を探る中で、「そもそもVMにGUIがないなら、
俺たちで協力して作れない？」というマスターの発案から始まった。
従来の調査（2026-12-03）では「Claude Desktop はGUIとキーリングが無く使えない」
という結論だったが、仮想ディスプレイで前提を崩せるかを実験した。
あわせて、VM内のブラウザから Claude にサインインできれば、Duet への
新しい接続経路になる可能性も狙った。

## 実現方針

- **仮想ディスプレイ**: Xvfb（:99、1280x800x24）に openbox を載せ、GUIアプリを
  ヘッドレスで描画する。操作は xdotool、目視確認は scrot のスクリーンショット。
- **Claude Desktop**: Anthropic 公式 apt リポジトリから導入。署名鍵は公式
  ドキュメント記載の指紋（31DD DE24 DDFA B679 F42D 7BD2 BAA9 29FF 1A7E CACE）と
  照合してから使う。root 実行のため `--no-sandbox` で起動し、サインイン保存用に
  gnome-keyring を dbus セッション上で解錠する。
- **Chrome のネットワーク**: Chrome のネットワークサービスは egress プロキシ
  （198.19.0.1:3128）へ直接接続できない（ERR_CONNECTION_REFUSED）ため、
  localhost 中継（`proxy_relay.py`）を挟む。証明書検証については、既存の
  ~/.pki/nssdb が読み取り専用で使えないため、専用 HOME（/home/hatch/chrome-home）を
  用意し、egress CA をそこの nssdb へ取り込む。

## 結果

- 仮想GUIの構築に成功（Xvfb＋openbox の描画とスクリーンショット確認まで）。
- Claude Desktop（18.35363.2）のインストールと起動に成功し、ようこそ画面の
  表示を確認した。
- Chrome（158）の HTTPS 疎通に成功し、実際のページ表示まで確認した。
- ただし Claude へのサインインは完了できなかった（下記「課題」）。
- なお、Duet 本来の連携経路はこの実験とは別に、Muse のクラウドブラウザ経由で
  同日中に往復テストが成功している。

## 課題

- **サインインは人間確認の壁で不可**: Desktop アプリ内サインインは
  「Couldn't verify your browser.」で停止し、Chrome で claude.ai を開くと
  Cloudflare の人間確認（Turnstile）に到達する。自動操作でこの確認を押すことは
  しない方針のため、VM内でのサインインはここが境界線になった。
- **マスターの手がVM画面に届かない**: ユーザーのPCからVMへの直接リモート接続
  （SSH/VNC等）は環境の設計上存在しない。また、Muse の標準ブラウザにVM画面を
  映す案も、標準ブラウザが内部IPアドレスのURL読み込み自体を拒否するため不可だった。
- **Cowork は不可**: /dev/kvm が存在しないため、GUIを入れても Cowork は使えない。
- **環境は揮発する**: apt 登録やパッケージはシステム領域に入るため、VMが
  入れ替わると消える。本パッケージのスクリプト再実行が復旧手段になる。
