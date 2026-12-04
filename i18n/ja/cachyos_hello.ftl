# About dialog
about-dialog-title = CachyOS Hello
about-dialog-comments = CachyOS のようこそ画面

# Tweaks page
tweaks = チューニング
fixes = メンテナンス
applications = アプリケーション
removed-db-lock = Pacman の DB ロックを解除しました。
lock-doesnt-exist = Pacman の DB ロックは存在しません。
orphans-not-found = 孤立パッケージ (orphans) が見つかりませんでした。
package-not-installed = パッケージ "{$package_name}" がインストールされていません。
gaming-package-installed = ゲーム用パッケージはすでにインストールされています。
winboat-package-installed = Winboat パッケージはすでにインストールされています。
vram-management-package-installed = VRAM 管理パッケージはすでにインストールされています。

# Troubleshooting page
troubleshooting = トラブルシューティング

# Dns Connections page
dns-settings = DNS 設定
select-connection = 設定する接続元:
select-dns-server = DNS サーバーを選択:
apply = 適用
reset = リセット
enable-encrypted-dns = DNS over {$protocol} ({$abbr}) を有効化
dns-type-label = DNS 方式:
dns-type-tooltip = DNS クエリの通信方式を選択できます。暗号化方式 (DoT/DoH/DoQ) を利用する際はサーバー側も対応している必要があります。また DoH と DoQ の場合は blocky のローカルプロキシがインストール･使用されます。
dns-type-plain = 通常 (暗号化なし)
dns-type-dot = DNS over TLS (DoT)
dns-type-doh = DNS over HTTPS (DoH)
dns-type-doq = DNS over QUIC (DoQ)
blocky-install-failed = {$mode} に必要な blocky のインストールに失敗しました。
test-latency = 選択したサーバーのレイテンシを計測
test-latency-tooltip = 選択した DNS サーバーのネットワークレイテンシ (応答速度) を計測
best-server = レイテンシが最速のサーバーを選択
best-server-tooltip = フィルタリング機能つきを除いた通常の DNS サーバーをテストし、最速のサーバーを自動で選択
latency-result = {""}
server-info = {""}
latency-testing = 計測中...
latency-timeout = タイムアウトしました
latency-no-result = サーバーが応答しませんでした
custom-dns = カスタム
dhcp-automatic = DHCP (自動設定)
custom-dns-ip = {$version} アドレス (カンマ区切り):
custom-dns-dot-hostname = DoT ホスト名 (任意):
custom-dns-invalid = 一つ以上の IPv4 または IPv6 アドレスを指定してください
custom-dns-invalid-hostname = DoT ホスト名が不正です
custom-dns-doh-url = DoH URL (DNS over HTTPS 用):
custom-dns-doh-url-required = 正しい DoH の URL を指定してください (https:// で始まる必要があります)
custom-dns-doq-endpoint = DoQ エンドポイント (DNS over QUIC 用):
custom-dns-doq-endpoint-required = 正しい DoQ エンドポイントを入力してください。(quic: や quic:// で始まる必要があります)
dns-check-hint = 適用後は {$dnscheck_url} から DNS プロバイダへの接続を検証してください
dns-server-changed = DNS サーバーの設定に成功しました。
dns-server-pending = DNS サーバーの設定を保存しました。変更を反映するには、ネットワークに再接続するか、接続を一度オフにしてからオンにしてください。
dns-server-failed = DNS サーバーの設定に失敗しました。
dns-server-reset = DNS サーバーをリセットしました。
dns-server-reset-failed = DNS サーバーのリセットに失敗しました。
winboat-install-failed = Winboat のインストールに失敗しました。

# Tweaks page (tweaks)
tweak-enabled-title = {$tweak} を有効化
tweak-psd-tooltip = ブラウザのプロファイルで RAM を利用します (高速化、ディスクの消耗を抑制)
tweak-oomd-tooltip = メモリ不足時にプロセスを事前に終了させ、フリーズを防止します
tweak-bpftune-tooltip = ネットワーク設定を自動的に最適化します
tweak-bluetooth-tooltip = Bluetooth デバイス (マウス、オーディオ等) のサポートを有効にします
tweak-ananicycpp-tooltip = プロセスの優先度を自動調整し、システムの応答性を向上させます
tweak-cachyupdate-tooltip = トレイに更新通知を表示します

# Tweaks page (fixes)
remove-lock-title = DB ロックを解除
reinstall-title = 全パッケージを再インストール
reset-keyrings-title = キーリングをリセット
update-system-title = システム更新
remove-orphans-title = 孤立パッケージ (orphans) を削除
clear-pkgcache-title = パッケージキャッシュをクリア
rankmirrors-title = ミラーをランク付け
dnsserver-title = DNS サーバーを変更
show-kwinw-debug-title = kwin (Wayland) デバッグ画面を表示
install-gaming-title = ゲーム用パッケージをインストール
install-winboat-title = Winboat をインストール
install-vram-management-title = VRAM 管理システムをインストール
install-vram-management-tooltip = VRAM をフォアグラウンドアプリに優先することで、GPU ドライバがシステム RAM (GTT) にバッファを漏らす (やむを得ずシステム RAM に退避させる) ことを防ぎます。
setup-eac-title = Easy Anti-Cheat をセットアップ
setup-eac-tooltip = Easy Anti-Cheat を使用するゲーム向けに、セキュアブートと EAC カーネルをセットアップします。すでに sbctl でセキュアブートを使用している場合を除き、あらかじめファームウェアをセットアップモードにしておいてください。

# Main Page (buttons)
button-about-tooltip = このアプリについて
button-web-resource-tooltip = ウェブで確認
button-development-label = 開発
button-software-label = ソフトウェア
button-donate-label = 寄付
button-forum-label = フォーラム
button-installer-label = インストーラーを起動
button-involved-label = 貢献する
button-readme-label = README (はじめに)
button-release-info-label = リリース情報
button-wiki-label = Wiki

# Main Page (sections)
section-docs = ドキュメント
section-installer = インストール
section-support = サポート
section-project = プロジェクト

# Main Page (launch installer)
calamares-install-type = Calamares でインストール

# Main Page (body)
offline-error = インターネットに接続されていないため、オンラインでのインストールを開始できません
unsupported-hw-warning = 現在の ISO に対応していないハードウェアにインストールしようとしているため、サポート対象外になります
desktop-on-handheld-error = ハンドヘルド型デバイスにデスクトップ版をインストールしようとしています。ハードウェアに適切に対応するため、ハンドヘルド版を利用してください
outdated-version-warning = 現在古いバージョンの CachyOS ISO を利用しています。インストールには最新バージョンを利用することをおすすめします
testing-iso-warning = 現在テスト版 ISO を利用しています。テスト版 ISO では安定性や可用性を保証していません。
tweaksbrowser-label = アプリ/チューニング
appbrowser-label = アプリのインストール
troubleshooting-label = トラブルシューティング
launch-start-label = 起動時に表示
welcome-title = CachyOS へようこそ！
welcome-body =
    コミュニティに参加いただきありがとうございます！

    CachyOS 開発チーム一同、情熱を持って開発した CachyOS を皆さまに楽しんでいただけることを願っています。下のリンクは、はじめてこの OS を利用する場合に役立ちます。CachyOS をぜひご活用ください。フィードバックもお待ちしております。
