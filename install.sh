#!/bin/sh
# Installs the cove CLI from the latest release of batalabs/cove.marketplace.
#   curl -fsSL https://github.com/batalabs/cove.marketplace/releases/latest/download/install.sh | sh
# COVE_INSTALL_DIR overrides the install folder (default ~/.local/bin).
# COVE_VERSION installs a given release, e.g. 0.7.0 (default: latest).
set -eu

repo="batalabs/cove.marketplace"
dir="${COVE_INSTALL_DIR:-$HOME/.local/bin}"

fail() { echo "cove install: $*" >&2; exit 1; }

case "$(uname -s)" in
  Linux) os=linux ;;
  Darwin) os=darwin ;;
  *) fail "unsupported system $(uname -s); on Windows run: irm https://github.com/batalabs/cove.marketplace/releases/latest/download/install.ps1 | iex" ;;
esac
case "$(uname -m)" in
  x86_64 | amd64) arch=amd64 ;;
  arm64 | aarch64) arch=arm64 ;;
  *) fail "unsupported CPU $(uname -m)" ;;
esac

if [ -n "${COVE_VERSION:-}" ]; then
  base="https://github.com/$repo/releases/download/v${COVE_VERSION#v}"
else
  base="https://github.com/$repo/releases/latest/download"
fi
asset="cove_${os}_${arch}.tar.gz"

if command -v curl > /dev/null 2>&1; then
  get() { curl -fsSL "$1" -o "$2"; }
elif command -v wget > /dev/null 2>&1; then
  get() { wget -q "$1" -O "$2"; }
else
  fail "needs curl or wget"
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

echo "Downloading $asset"
get "$base/$asset" "$tmp/$asset" || fail "download failed: $base/$asset"
get "$base/checksums.txt" "$tmp/checksums.txt" || fail "download failed: $base/checksums.txt"

want="$(grep -E " [*]?$asset\$" "$tmp/checksums.txt" | cut -d' ' -f1)"
[ -n "$want" ] || fail "$asset is not in checksums.txt"
if command -v sha256sum > /dev/null 2>&1; then
  got="$(sha256sum "$tmp/$asset" | cut -d' ' -f1)"
else
  got="$(shasum -a 256 "$tmp/$asset" | cut -d' ' -f1)"
fi
[ "$got" = "$want" ] || fail "checksum mismatch for $asset"

tar -xzf "$tmp/$asset" -C "$tmp"
bin="$(find "$tmp" -type f -name cove | head -n 1)"
[ -n "$bin" ] || fail "no cove binary in $asset"

mkdir -p "$dir"
install -m 0755 "$bin" "$dir/cove" 2> /dev/null || { cp "$bin" "$dir/cove" && chmod 0755 "$dir/cove"; }
echo "Installed $("$dir/cove" version) to $dir/cove"

case ":$PATH:" in
  *":$dir:"*) ;;
  *) echo "Add $dir to your PATH, for example: echo 'export PATH=\"$dir:\$PATH\"' >> ~/.profile" ;;
esac
echo "Next: cove login --server https://app.coved.sh"
