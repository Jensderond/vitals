#!/bin/sh
# Installs the latest release of Vitals: https://github.com/Jensderond/vitals
#
#   VITALS_VERSION=v0.1.0   install this version
#   VITALS_DIR=/some/dir    install here instead of ~/.local/bin
set -eu

die() { printf 'vitals: %s\n' "$*" >&2; exit 1; }

sha256() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1
}

# Everything is in a function, so a download that breaks off halfway runs nothing.
main() {
  dir=${VITALS_DIR:-$HOME/.local/bin}
  case "$(uname -s) $(uname -m)" in
    "Darwin arm64")
      name=vitals-macos-arm64
      [ "$(sw_vers -productVersion | cut -d . -f 1)" -ge 15 ] || die "needs macOS 15 or newer"
      ;;
    "Linux x86_64") name=vitals-linux-x86_64 ;;
    "Linux aarch64" | "Linux arm64") name=vitals-linux-arm64 ;;
    *) die "there is no download for $(uname -s) $(uname -m)" ;;
  esac
  if [ -n "${VITALS_VERSION:-}" ]; then release=download/$VITALS_VERSION; else release=latest/download; fi
  url=https://github.com/Jensderond/vitals/releases/$release

  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  for file in "$name.tar.gz" SHA256SUMS; do
    curl -fsSL --proto '=https' -o "$tmp/$file" "$url/$file" || die "could not download $url/$file"
  done
  want=$(awk -v file="$name.tar.gz" '$2 == file { print $1 }' "$tmp/SHA256SUMS")
  [ -n "$want" ] && [ "$(sha256 "$tmp/$name.tar.gz")" = "$want" ] || die "the download is damaged, please try again"

  tar -xzf "$tmp/$name.tar.gz" -C "$tmp"
  mkdir -p "$dir"
  # Moving within one directory replaces a running or linked vitals safely.
  cp "$tmp/$name/vitals" "$dir/.vitals.new"
  chmod 755 "$dir/.vitals.new"
  mv -f "$dir/.vitals.new" "$dir/vitals"
  printf 'Installed %s in %s\n' "$("$dir/vitals" --version)" "$dir"
  case ":$PATH:" in
    *":$dir:"*) ;;
    *) printf 'Add it to your PATH, for example in ~/.profile or ~/.zshrc:\n\n  export PATH="%s:$PATH"\n' "$dir" ;;
  esac
}

main "$@"
