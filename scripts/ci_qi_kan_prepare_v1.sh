#!/usr/bin/env bash
# Source in a pinned disposable canonical checkout. The first argument names
# the foreground function that installs Lean and pinned packages only.
# Additional arguments: evidence directory, exact base, verified anchor hints.
qi_prepare_parallel() (
  set -euo pipefail
  local prepare="$1" out="$2" base="$3" helper="$PWD/scripts/ci_qi_kan_build_v1.py"
  shift 3
  test "$(git rev-parse HEAD)" = "$base"
  test "$(git hash-object "$helper")" = 527eb9c07fd6aa1cb01172b57a77e47f59da6bf0
  test ! -e .lake/build
  local tmp checkout pid
  tmp=$(mktemp -d "$RUNNER_TEMP/qi-overlay.XXXXXXXX")
  checkout="$tmp/source"
  git worktree add -q --detach "$checkout" "$base"
  trap 'git worktree remove --force "$checkout"; rmdir "$tmp"' EXIT
  (
    cd "$checkout"
    timeout 900 python3 -I "$helper" restore "$base" "$@" | tee "$out/cache-restore.log"
    grep '^QI_VERIFIED_OVERLAY ' "$out/cache-restore.log"
    test "$(git rev-parse HEAD)" = "$base"
    test -s .lake/build/lib/lean/KuuOSFormal.olean
  ) &
  pid=$!
  trap 'wait "$pid" || true; git worktree remove --force "$checkout"; rmdir "$tmp"' EXIT
  "$prepare"
  wait "$pid"
  trap 'git worktree remove --force "$checkout"; rmdir "$tmp"' EXIT
  test "$(git rev-parse HEAD)" = "$base"
  git diff --exit-code "$base" -- formal lean lakefile.toml lean-toolchain lake-manifest.json
  mkdir -p .lake
  test ! -e .lake/build
  mv -T "$checkout/.lake/build" .lake/build
  test -s .lake/build/lib/lean/KuuOSFormal.olean
)
