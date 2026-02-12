#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VERSIONS_FILE="$BASE_DIR/versions.env"
OUTPUT_FILE="$BASE_DIR/docs/versions.md"
CHECK_ONLY=0

usage() {
    cat <<'USAGE'
Usage: scripts/render-versions-doc.sh [--check] [--output PATH]

Options:
  --check         Validate that generated content matches the output file
  --output PATH   Override output file path (default: docs/versions.md)
  -h, --help      Show help
USAGE
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --check) CHECK_ONLY=1 ;;
            --output)
                [[ -n "${2:-}" ]] || {
                    echo "[versions][error] --output requires a value" >&2
                    exit 1
                }
                OUTPUT_FILE="$2"
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                echo "[versions][error] Unknown option: $1" >&2
                exit 1
                ;;
        esac
        shift
    done
}

generate_content() {
    cat <<EOF_DOC
# Tool Versions

This file is generated from versions.env by scripts/render-versions-doc.sh.

## Versions

| Component | Version |
| :--- | :--- |
| Helix | ${HELIX_VERSION} |
| Docker Engine | ${DOCKER_ENGINE_VERSION} |
| Docker CLI | ${DOCKER_CLI_VERSION} |
| containerd | ${CONTAINERD_VERSION} |
| Docker Buildx | ${DOCKER_BUILDX_VERSION} |
| Docker Compose | ${DOCKER_COMPOSE_VERSION} |
EOF_DOC
}

main() {
    parse_args "$@"

    [[ -f "$VERSIONS_FILE" ]] || {
        echo "[versions][error] versions file not found: $VERSIONS_FILE" >&2
        exit 1
    }

    # shellcheck source=/dev/null
    source "$VERSIONS_FILE"

    local rendered
    rendered="$(generate_content)"

    if (( CHECK_ONLY )); then
        if [[ ! -f "$OUTPUT_FILE" ]]; then
            echo "[versions][error] output file missing: $OUTPUT_FILE" >&2
            exit 1
        fi

        if ! diff -u "$OUTPUT_FILE" <(printf '%s\n' "$rendered") >/dev/null; then
            echo "[versions][error] $OUTPUT_FILE is outdated. Run scripts/render-versions-doc.sh" >&2
            exit 1
        fi

        echo "[versions] up-to-date: $OUTPUT_FILE"
        return
    fi

    mkdir -p "$(dirname "$OUTPUT_FILE")"
    printf '%s\n' "$rendered" > "$OUTPUT_FILE"
    echo "[versions] generated: $OUTPUT_FILE"
}

main "$@"
