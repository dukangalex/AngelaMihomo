<p align="center">
  <img src="../snapshots/banner.png" alt="Angela Mihomo" width="100%" />
</p>

<p align="center" dir="ltr">
  <sub><a href="../README.md">简体中文</a> · <a href="README_en.md">English</a> · <a href="README_ru.md">Русский</a> · <a href="README_fa.md">فارسی</a> · <strong>日本語</strong> · <a href="README_ko.md">한국어</a></sub>
</p>

<h1 align="center">♐ Angela Mihomo</h1>
<p align="center">
  <strong>チェーンプロキシを強化した Mihomo クライアント</strong>
</p>

<p align="center">
  <a href="https://github.com/dukangalex/AngelaMihomo/releases"><img src="https://img.shields.io/github/v/release/dukangalex/AngelaMihomo?style=flat-square" alt="Release" /></a>
  <!-- Mihomo core badge: keep in sync with core/CORE_VERSION -->
  <a href="https://github.com/MetaCubeX/mihomo/releases/tag/v1.19.36"><img src="https://img.shields.io/badge/Mihomo%20core-v1.19.36-blueviolet?style=flat-square" alt="Mihomo core v1.19.36" /></a>
  <a href="https://github.com/dukangalex/AngelaMihomo/releases"><img src="https://img.shields.io/github/downloads/dukangalex/AngelaMihomo/total?style=flat-square" alt="Downloads" /></a>
  <a href="../LICENSE"><img src="https://img.shields.io/github/license/dukangalex/AngelaMihomo?style=flat-square" alt="License" /></a>
  <a href="https://t.me/AngelaNexus"><img src="https://img.shields.io/badge/Telegram-Channel-blue?style=flat-square&logo=telegram" alt="Telegram channel" /></a>
  <a href="https://t.me/AngelaMihomoGroup"><img src="https://img.shields.io/badge/Telegram-Group-blue?style=flat-square&logo=telegram" alt="Telegram group" /></a>
</p>

## 特長

**Angela Mihomo** は [Mihomo](https://github.com/MetaCubeX/mihomo) コアを基盤とするクロスプラットフォームのプロキシクライアントで、チェーンプロキシ、システムレベルのリーク対策、すぐに使える体験に重点を置いています。GPL-3.0 ライセンスのもとで独立に開発・公開されています。

* **チェーンプロキシ強化: 入口ホップにはプロキシグループを指定可能。出口は設定時に最初の着地点のみを保持し、生成されるチェーン着地グループには全着地点が表示され、手動選択と自動の最適選択が可能です。入口が失効するとチェーン全体が切断され、入口を迂回した直接接続は決して行われません。**
* **システム明示型リーク対策: WebRTC ブロック、中国のパブリック DNS への直接接続、広告ブロックなどの明示ルールをチェーン方針と統一し、初期状態で有効です。**
* **独立したパッケージ ID: Android の application id は `app.angelamihomo` で、他のクライアントと併存インストールが可能。chain.26 で ID を変更したため、旧版ユーザーは旧アプリで設定をエクスポートし、新アプリにインポートしてください（初回のみ）。**
* **コアとデータの整合: 同梱 Mihomo コアは公式リリースに追随します。ランタイムデータはすべて本プロジェクト独自のデータリポジトリ [angelamihomo-geo](https://github.com/dukangalex/angelamihomo-geo) から配布されます — ソースは公式リリースのみ、各ファイルにハッシュ一覧と署名を付与し、アプリが毎日自動更新します。**

- **chain.36（試用ビルド、カーネル Mihomo v1.19.36）**：内蔵 Tailscale（既定オフ）、全プラットフォームで Rust ルール照合を既定化、十二星座ダークテーマ、デスクトップ下部バー、1ページのルール追加、ノード健全度（記録は手動で有効化）。正式リリースは試用ビルドの検収後です。

## ダウンロード

版番号はここに固定しません（陳腐化防止）。最新のリリースは本リポジトリの Releases ページ先頭に掲載されています。

各プラットフォーム向けパッケージは本リポジトリの **[Releases](https://github.com/dukangalex/AngelaMihomo/releases)** ページから入手できます（Windows、Linux、macOS、Android、Android TV）。

**他のビルドからの移行（Android）**: v1.19.8-chain.26 以降、本アプリは独自のパッケージ名を使用し、他のビルドと併存インストールできます。先に元のアプリでバックアップをエクスポートし、本アプリでインポートしてください。

## 使い方

購読のインポート：プロファイルページに購読リンクを貼り付けるか、ディープリンク `angelamihomo://install-config?url=<購読リンク>` を使用します。ツールボックスの購読コンバーターは端末上で完全にローカルに動作します。

## サポート

リリース告知: https://t.me/AngelaNexus

ディスカッショングループ: https://t.me/AngelaMihomoGroup

バグ報告と機能リクエストは GitHub Issues へお願いします。

## 謝辞

* **[Bettbox](https://github.com/appshubcc/Bettbox)** — 本コードベースの源流となったプロジェクト。appshubcc とすべての貢献者に感謝します。
* **[FlClash](https://github.com/chen08209/FlClash)** — 系譜の起源。
* **[Mihomo](https://github.com/MetaCubeX/mihomo)** — コアエンジン。
* **[DB-IP](https://db-ip.com)** — 都市レベルの IP ジオロケーションと ASN データの提供元（City Lite / ASN Lite — IP Geolocation by DB-IP、CC BY 4.0 で利用）。本プロジェクト独自のデータリポジトリから配布され、アプリは取得後すべての照会をローカルで行います。

謝辞の完全な一覧は[メイン README](../README.md)を参照してください。

## ライセンス

GPL-3.0 — [LICENSE](../LICENSE) を参照。完全なソースコードは本リポジトリにあります。
