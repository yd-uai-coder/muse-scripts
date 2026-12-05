# claude-dt-gui — VM仮想GUI環境パッケージ

museのVMに仮想GUIを構築し、Claude Desktop と Chrome を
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
俺たちで協力して作れない？」というユーザーの発案から始まった。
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
- **ユーザーの手がVM画面に届かない**: ユーザーのPCからVMへの直接リモート接続
  （SSH/VNC等）は環境の設計上存在しない。また、Muse の標準ブラウザにVM画面を
  映す案も、標準ブラウザが内部IPアドレスのURL読み込み自体を拒否するため不可だった。
- **Cowork は不可**: /dev/kvm が存在しないため、GUIを入れても Cowork は使えない。
- **環境は揮発する**: apt 登録やパッケージはシステム領域に入るため、VMが
  入れ替わると消える。本パッケージのスクリプト再実行が復旧手段になる。

## 案A実験（2026-12-05 午後）— ログインURLを外に出し、結果だけ戻す

Claude 本体からの提案で、サインイン確認をVMの外の信頼できるブラウザで済ませ、
結果だけをVMのアプリに戻す方法（デバイスコードフロー的な迂回）を実験した。

- **手順1（URLの横取り）: 成功**。xdg-open の受け先として「渡されたURLを
  ファイルに記録するだけ」のスクリプトをデフォルトブラウザに登録した状態で、
  Desktop アプリの「Continue with Google」を押すと、アプリがシステムブラウザに
  渡そうとしたログインURL（hop_nonce 付き）をそのまま捕捉できた。
- **手順2（外部ブラウザで認証）: 成功**。捕捉したURLを Muse のクラウド
  ブラウザで開き、ユーザー本人が Google 認証（スマホ承認）を完了。
  完了ページ「Claude アプリでサインインを完了する」に到達した。
- **手順3（戻りURLの返送）: 不可で実験終了**。アプリは戻りURLに含まれる
  一時コード（code）と hop_nonce の照合でサインインする設計だが、その code は
  完了ページのスクリプトが claude:// 遷移として発射する内部にしか存在せず、
  URL文字列として取り出せる経路がなかった。試した範囲: クラウドブラウザ
  （遷移が無言で飲み込まれる）、スマホのChrome PCモード（ハンドラを外す・
  アプリ停止・アンインストールでもエラーURLは表示されない）、ユーザーの
  デスクトップ（ローカルのアプリに渡ってしまい、nonce 不一致で破棄される）。
- 副産物: xdg-open 経由の claude:// 配送は root 環境ではアプリが
  `--no-sandbox` なしで起動して失敗する。配送には起動中インスタンスへの
  引数渡しが必要だが、上記により未検証のまま。

結論: 案Aは最後の1ホップ（code の受け渡し）が、消費者向けブラウザが
カスタムスキームURLを外部に露出させない設計のため成立しなかった。
VM内サインインの残る本命は、初回だけ通常環境でログインしたプロファイルの
保全（案C相当）か、アプリ側に手動コード入力などの代替経路が用意されること。

## 方法1の追加実験（2026-12-05 午後、Claude の第2次提案）

ユーザーの判断で「一時コードが muse を経由すること」を限定的に許容し、
code の抽出と配送をやり直した。結果、輸送は全て成立したが最終段で停止した。

- **code の抽出: 成功**。ユーザーが自分のPCの Chrome で捕捉URLを開き、
  DevTools の Console を開いた状態で「Claude を開く」を押すと、Console に
  `Launched external handler for 'claude://login/google-auth?code=…&hop_nonce=…'`
  とURL全文が表示され、コピーできた（ローカルの Desktop アプリは事前に
  完全終了しておく。Preserve log は、完了ページが遷移しないため実質不要だった）。
- **VMへの配送: 成功**。起動中インスタンスへ
  `claude-desktop --no-sandbox --disable-gpu --disable-dev-shm-usage '<抽出したURL>'`
  を実行すると、アプリ側ログに `second-instance: the main window is made`
  が記録され、待機画面が反応した（前回の無反応は code 欠落が原因だった）。
  xdg-open は `--no-sandbox` なし起動になるため root では使えない。
- **最終段（code の交換）: 失敗**。アプリはコールバックを受け付けたが、
  サインインは完了せず「We couldn't verify your browser.」を表示した。
  code とセッションの交換処理自体が、VMのネットワーク環境（TLS中継・
  データセンターIP等）の検証で落ちるものと判断した。

最終結論: 輸送の問題は全て解けたが、VM内サインインは環境の信頼性検証が
最終段にも効くため、このVMのネットワーク条件では成立しない。
Duet の利用は Muse のクラウドブラウザ経由（同日に往復成功済み）を使う。
コードは1回だけ使用し、ログ・ファイル・リポジトリには残していない。
