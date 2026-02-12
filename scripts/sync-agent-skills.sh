#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SKILLS_ROOT="$BASE_DIR/agents/skills"
SHARED_SKILLS_DIR="$SKILLS_ROOT/shared"
MANIFEST_DIR="$SKILLS_ROOT/manifests"

AGENT=""
DEST=""
MODE="copy"
MANIFEST=""
CLEAN=0
DRY_RUN=0

log() {
    echo "[skills] $*"
}

fail() {
    echo "[skills][error] $*" >&2
    exit 1
}

usage() {
    cat <<'USAGE'
Usage: scripts/sync-agent-skills.sh --agent <name> [options]

Options:
  --agent NAME        Agent name (codex|claude|cursor|gemini)
  --dest PATH         Destination directory (optional)
  --manifest PATH     Override manifest file path
  --mode MODE         copy (default) or link
  --clean             Remove skills in destination that are not listed in manifest
  --dry-run           Show actions without changing files
  -h, --help          Show help
USAGE
}

default_dest() {
    case "$1" in
        codex) printf '%s\n' "$HOME/.codex/skills/local" ;;
        claude) printf '%s\n' "$HOME/.claude/skills" ;;
        cursor) printf '%s\n' "$HOME/.cursor/skills" ;;
        gemini) printf '%s\n' "$HOME/.gemini/skills" ;;
        *) fail "Unsupported agent: $1 (use codex|claude|cursor|gemini)" ;;
    esac
}

trim() {
    local value="$1"
    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"
    printf '%s' "$value"
}

run_cmd() {
    if (( DRY_RUN )); then
        printf '[dry-run] '
        printf '%q ' "$@"
        printf '\n'
        return
    fi

    "$@"
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --agent)
                [[ -n "${2:-}" ]] || fail "--agent requires a value"
                AGENT="$2"
                shift
                ;;
            --dest)
                [[ -n "${2:-}" ]] || fail "--dest requires a value"
                DEST="$2"
                shift
                ;;
            --manifest)
                [[ -n "${2:-}" ]] || fail "--manifest requires a value"
                MANIFEST="$2"
                shift
                ;;
            --mode)
                [[ -n "${2:-}" ]] || fail "--mode requires a value"
                MODE="$2"
                shift
                ;;
            --clean) CLEAN=1 ;;
            --dry-run) DRY_RUN=1 ;;
            -h|--help)
                usage
                exit 0
                ;;
            *) fail "Unknown option: $1" ;;
        esac
        shift
    done
}

contains_skill() {
    local candidate="$1"
    shift
    local skill
    for skill in "$@"; do
        [[ "$skill" == "$candidate" ]] && return 0
    done
    return 1
}

sync_one_skill() {
    local skill="$1"
    local src="$SHARED_SKILLS_DIR/$skill"
    local dest="$DEST/$skill"

    [[ -d "$src" ]] || fail "Skill not found in shared catalog: $src"

    mkdir -p "$DEST"

    if [[ "$MODE" == "copy" ]]; then
        if [[ -e "$dest" || -L "$dest" ]]; then
            run_cmd rm -rf "$dest"
        fi
        run_cmd cp -a "$src" "$dest"
    else
        run_cmd ln -sfn "$src" "$dest"
    fi

    log "Synced: $skill -> $dest"
}

clean_unmanaged_skills() {
    local -a keep_skills=("$@")

    [[ -d "$DEST" ]] || return

    shopt -s nullglob dotglob
    local path name
    for path in "$DEST"/*; do
        [[ -d "$path" || -L "$path" ]] || continue
        name="$(basename "$path")"

        if ! contains_skill "$name" "${keep_skills[@]}"; then
            run_cmd rm -rf "$path"
            log "Removed unmanaged skill: $name"
        fi
    done
    shopt -u nullglob dotglob
}

main() {
    parse_args "$@"

    [[ -n "$AGENT" ]] || fail "--agent is required"
    [[ "$MODE" == "copy" || "$MODE" == "link" ]] || fail "--mode must be copy or link"

    if [[ -z "$DEST" ]]; then
        DEST="$(default_dest "$AGENT")"
    fi

    if [[ -z "$MANIFEST" ]]; then
        MANIFEST="$MANIFEST_DIR/$AGENT.txt"
    fi

    [[ -f "$MANIFEST" ]] || fail "Manifest not found: $MANIFEST"

    local -a skills=()
    local line
    while IFS= read -r line || [[ -n "$line" ]]; do
        line="$(trim "$line")"
        [[ -z "$line" ]] && continue
        [[ "$line" =~ ^# ]] && continue
        skills+=("$line")
    done < "$MANIFEST"

    (( ${#skills[@]} > 0 )) || fail "No skills found in manifest: $MANIFEST"

    log "Agent: $AGENT"
    log "Destination: $DEST"
    log "Mode: $MODE"
    log "Manifest: $MANIFEST"

    local skill
    for skill in "${skills[@]}"; do
        sync_one_skill "$skill"
    done

    if (( CLEAN )); then
        clean_unmanaged_skills "${skills[@]}"
    fi

    log "Done."
}

main "$@"
