#!/usr/bin/env bash
set -euo pipefail

if [[ $# -ne 1 ]]; then
  printf 'Usage: bash %s /path/to/panel-checkout\n' "$0" >&2
  exit 2
fi

patch_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
patch="$patch_dir/panel-api.patch"
cd -- "$1"

if [[ "$(git rev-parse --is-inside-work-tree 2>/dev/null)" != true ]] ||
   [[ -n "$(git rev-parse --show-prefix)" ]] ||
   [[ ! -f VERSION || ! -f panel/server/index.js ]]; then
  printf 'Pass the root of a Git checkout of the panel.\n' >&2
  exit 2
fi

if git apply --reverse --check "$patch" 2>/dev/null; then
  printf 'API patch is already applied.\n'
  exit 0
fi

if ! git apply --check "$patch"; then
  printf 'The patch conflicts with this checkout. Resolve it in a separate checkout before deploying. No files were changed.\n' >&2
  exit 1
fi

git apply "$patch"
printf 'API patch applied. Run npm --prefix panel ci and npm --prefix panel test before deploying.\n'
