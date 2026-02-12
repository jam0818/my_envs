#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

cd "$BASE_DIR"

if ! command -v shellcheck >/dev/null 2>&1; then
    echo "[lint-shell][error] shellcheck not found" >&2
    exit 1
fi

if ! command -v shfmt >/dev/null 2>&1; then
    echo "[lint-shell][error] shfmt not found" >&2
    exit 1
fi

mapfile -t shell_files < <(rg --files -g '*.sh' | sort)

if (( ${#shell_files[@]} == 0 )); then
    echo "[lint-shell] no shell scripts found"
    exit 0
fi

echo "[lint-shell] checking syntax with bash -n"
for file in "${shell_files[@]}"; do
    bash -n "$file"
done

echo "[lint-shell] running shellcheck"
shellcheck "${shell_files[@]}"

echo "[lint-shell] running shfmt (check mode)"
shfmt -d "${shell_files[@]}"

echo "[lint-shell] ok"
