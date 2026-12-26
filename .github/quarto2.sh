#!/usr/bin/env bash
# Installs Quarto 2, and a Pandoc that is new enough for its Markdown output, on a Linux runner.
# Fixed versions: Quarto 2 changes every few days. The checksums are on the release pages.
set -euo pipefail
case $(uname -m) in
x86_64)
  arch=amd64
  q2=4bd390aabe8f63afeef374f7f03ef824b338819c61f113f8bb14cdd010935647
  pandoc=b1b952cf00581713d9141f571b1855bc40fc766061ea97e51bba6f48efa0ddac
  ;;
aarch64)
  arch=arm64
  q2=edd5166ae1191c0f3f21d779d7a19b48b39902e755b2a66080101bf5d108d225
  pandoc=715e5137b7594c243c4f5462ebae6d62d9d3f5bfa826f4ae833ade5e40a07052
  ;;
esac
prefix=$HOME/.local/quarto2
mkdir -p "$prefix/bin"
get() { # <path on GitHub> <checksum> <file>
  curl -fsSL --retry 3 "https://github.com/$1" -o "$3"
  echo "$2  $3" | sha256sum -c - >/dev/null
}
work=$(mktemp -d)
get "quarto-dev/q2/releases/download/v2.0.55/q2-2.0.55-linux_$arch.tar.gz" "$q2" "$work/q2.tar.gz" &
get "jgm/pandoc/releases/download/3.15/pandoc-3.15-linux-$arch.tar.gz" "$pandoc" "$work/pandoc.tar.gz" &
wait -n # each stops here if its download failed
wait -n
tar xzf "$work/q2.tar.gz" -C "$prefix"
tar xzf "$work/pandoc.tar.gz" -C "$prefix" --strip-components=1
ln -sf "$(find "$prefix" -name q2 -type f | head -1)" "$prefix/bin/q2"
rm -r "$work"
[ -z "${GITHUB_PATH:-}" ] || echo "$prefix/bin" >>"$GITHUB_PATH"
"$prefix/bin/q2" --version
"$prefix/bin/pandoc" --version | head -1
