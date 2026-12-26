#!/usr/bin/env bash
# Install pixi, then R, the packages and Quarto from conda-forge. After this, `pixi run make` works.
# For networks that block the hosts of rig and Posit Package Manager.
set -euo pipefail
[ "$(uname -s)" = Linux ] || { echo "On your computer, install pixi instead: https://pixi.sh" >&2; exit 1; }
cd "$(dirname "$0")"
prefix=/usr/local/bin && [ -w $prefix ] || prefix=$HOME/.local/bin
mkdir -p "$prefix" && export PATH="$prefix:$PATH"
if ! command -v pixi >/dev/null; then
  # GitHub shows the checksum of every file beside it on the release page.
  case $(uname -m) in
  x86_64) sum=8b101f60fcd7a3792e5788f92477f9e5d77ab7aa57f30ab25e244fbf7bac6aa7 ;;
  *) sum=d30d089b12d00802d01cb5c87a5a74b2259feee045b4fef75956249910c08f34 ;;
  esac
  file=$(mktemp)
  curl -fsSL --retry 3 "https://github.com/prefix-dev/pixi/releases/download/v0.87.0/pixi-$(uname -m)-unknown-linux-musl.tar.gz" -o "$file"
  sha256sum -c - <<<"$sum  $file" >&2
  tar xzf "$file" -C "$prefix"
  rm "$file"
fi
# pixi has its own certificates. An agent's network proxy needs the system's.
export SSL_CERT_FILE=${SSL_CERT_FILE:-/etc/ssl/certs/ca-certificates.crt}
# So do programs from conda-forge that download, for the rest of a Claude session.
[ -z "${CLAUDE_ENV_FILE:-}" ] || echo "export SSL_CERT_FILE=$SSL_CERT_FILE" >>"$CLAUDE_ENV_FILE"
pixi install -q --frozen || pixi install -q --frozen # a download may fail once
