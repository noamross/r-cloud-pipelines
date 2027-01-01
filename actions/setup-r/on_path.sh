# shellcheck shell=bash
on_path() { # for this script and for the steps that follow
  if [ "$RUNNER_OS" = Windows ]; then PATH=$(cygpath -u "$1"):$PATH; else PATH=$1:$PATH; fi
  if [ "$RUNNER_OS" = Windows ]; then cygpath -w "$1"; else echo "$1"; fi >>"$GITHUB_PATH"
}
