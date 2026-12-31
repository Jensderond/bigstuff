#!/bin/sh
# Installs the latest release of Bigstuff: https://github.com/Jensderond/bigstuff
#
#   BIGSTUFF_VERSION=v0.1.0   install this version
#   BIGSTUFF_DIR=/some/dir    install here instead of ~/.local/bin
set -eu

die() { printf 'bigstuff: %s\n' "$*" >&2; exit 1; }

sha256() {
  shasum -a 256 "$1" | cut -d ' ' -f 1
}

# Everything is in a function, so a download that breaks off halfway runs nothing.
main() {
  dir=${BIGSTUFF_DIR:-$HOME/.local/bin}
  case "$(uname -s) $(uname -m)" in
    "Darwin arm64")
      name=bigstuff-macos-arm64
      [ "$(sw_vers -productVersion | cut -d . -f 1)" -ge 15 ] || die "needs macOS 15 or newer"
      ;;
    *) die "it only runs on macOS on Apple Silicon for now, not on $(uname -s) $(uname -m)" ;;
  esac
  if [ -n "${BIGSTUFF_VERSION:-}" ]; then release=download/$BIGSTUFF_VERSION; else release=latest/download; fi
  url=https://github.com/Jensderond/bigstuff/releases/$release

  tmp=$(mktemp -d)
  new=$dir/.bigstuff.$$
  trap 'rm -rf "$tmp" "$new"' EXIT
  for file in "$name.tar.gz" SHA256SUMS; do
    curl -fsSL --proto '=https' --connect-timeout 15 --max-time 300 -o "$tmp/$file" "$url/$file" || die "could not download $url/$file"
  done
  want=$(awk -v file="$name.tar.gz" '$2 == file { print $1 }' "$tmp/SHA256SUMS")
  [ -n "$want" ] && [ "$(sha256 "$tmp/$name.tar.gz")" = "$want" ] || die "the download is damaged, please try again"

  tar -xzf "$tmp/$name.tar.gz" -C "$tmp"
  mkdir -p "$dir"
  cp "$tmp/$name/bigstuff" "$new"
  chmod 755 "$new"
  # Keep the old version unless the new one works here.
  version=$("$new" --version) || die "the new version doesn't run on this system"
  # Moving within one directory replaces a running or linked bigstuff safely.
  mv -f "$new" "$dir/bigstuff"
  printf 'Installed bigstuff %s in %s\n' "$version" "$dir"
  case ":$PATH:" in
    *":$dir:"*) ;;
    *) printf 'Add it to your PATH, for example in ~/.profile or ~/.zshrc:\n\n  export PATH="%s:$PATH"\n' "$dir" ;;
  esac
}

main "$@"
