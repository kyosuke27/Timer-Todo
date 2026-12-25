#!/bin/bash
# managed-by: setup-app-release v1
# アプリのリリース
#   ./release.sh setup              最初の1回だけ。fastlaneの導入とIssuer IDの登録
#   ./release.sh check              テストと事前確認。何も送らない
#   ./release.sh prepare            ビルドして、アップロードまで。審査には出さない
#   ./release.sh screenshots 1.2.0  ストア画像だけを差し替え
#   ./release.sh submit 1.2.0       審査に提出
#   ./release.sh publish 1.2.0      承認された版を公開
set -euo pipefail
cd "$(dirname "$0")"
# fastlaneはUTF-8の環境で動かす必要がある
if [ "$(uname)" = Darwin ]; then export LANG=ja_JP.UTF-8 LC_ALL=ja_JP.UTF-8; else export LANG=C.UTF-8 LC_ALL=C.UTF-8; fi
export FASTLANE_SKIP_UPDATE_CHECK=1

setup() {
  ruby -e 'exit(Gem::Version.new(RUBY_VERSION) >= Gem::Version.new("3.0") ? 0 : 1)' || {
    echo "Ruby 3.0以上が必要です（今は $(ruby -v)）。rbenvなどで新しいRubyを入れてください"; exit 1; }
  command -v bundle >/dev/null || gem install bundler
  bundle config set --local path vendor/bundle
  bundle install
  local dir="$HOME/.appstoreconnect" issuer
  mkdir -p "$dir"
  # キーIDやチームIDを間違えて入れると認証で失敗するため、形が合うまで聞き直す
  local uuid='^[0-9a-fA-F]{8}(-[0-9a-fA-F]{4}){3}-[0-9a-fA-F]{12}$'
  until grep -Eqs "$uuid" "$dir/issuer_id"; do
    echo "Issuer IDは、チームキーの一覧の上にある36文字のIDです（例 12345678-abcd-1234-abcd-1234567890ab）"
    read -r -p "Issuer ID: " issuer
    printf '%s\n' "${issuer//[[:space:]]/}" > "$dir/issuer_id"
  done
  # 自分以外が鍵を読めないようにする
  chmod 700 "$dir"
  find "$dir" -type f -exec chmod 600 {} +
  if [ -z "$(find "$dir" -name 'AuthKey_*.p8')" ]; then
    echo "次に、AuthKey_XXXX.p8 を $dir に置いてください"
  else
    echo "準備ができました。次は ./release.sh check"
  fi
}

case "${1:-}" in
  setup) setup ;;
  check|prepare) bundle exec fastlane ios "$1" ;;
  screenshots|submit|publish) bundle exec fastlane ios "$1" "confirm:${2:-}" ;;
  *) sed -n '3,9p' "$0" | sed 's/^# \{0,1\}//'; exit 1 ;;
esac
