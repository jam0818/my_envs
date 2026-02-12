#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
RESET='\033[0m'

BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
LINK_MANIFEST="$BASE_DIR/config/link-manifest.tsv"
VERSIONS_FILE="$BASE_DIR/versions.env"

RUN_SYSTEM=1
RUN_TOOLS=1
RUN_LINKS=1
RUN_SHELL=1
RUN_SKILLS=0
SKILLS_AGENT="codex"
SKILLS_DEST=""
SKILLS_MODE="copy"

log() {
    echo -e "${GREEN}[SETUP] $*${RESET}"
}

warn() {
    echo -e "${YELLOW}[WARN] $*${RESET}"
}

fail() {
    echo -e "${RED}[ERROR] $*${RESET}" >&2
    exit 1
}

usage() {
    cat <<'USAGE'
Usage: ./install.sh [options]

Options:
  --link-only            Run only configuration linking
  --skip-system          Skip apt update/upgrade and base package install
  --skip-tools           Skip Rust/tools installation
  --skip-links           Skip symlink setup
  --skip-shell           Skip changing default shell to zsh
  --sync-skills          Sync reusable skills to an agent directory
  --skills-agent NAME    Agent name for --sync-skills (codex|claude|cursor|gemini)
  --skills-dest PATH     Override destination directory for skills
  --skills-mode MODE     copy (default) or link
  -h, --help             Show this help
USAGE
}

require_arg() {
    local opt="$1"
    local val="${2:-}"
    [[ -n "$val" ]] || fail "${opt} requires a value"
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --link-only)
                RUN_SYSTEM=0
                RUN_TOOLS=0
                RUN_SHELL=0
                ;;
            --skip-system) RUN_SYSTEM=0 ;;
            --skip-tools) RUN_TOOLS=0 ;;
            --skip-links) RUN_LINKS=0 ;;
            --skip-shell) RUN_SHELL=0 ;;
            --sync-skills) RUN_SKILLS=1 ;;
            --skills-agent)
                require_arg "$1" "${2:-}"
                SKILLS_AGENT="$2"
                shift
                ;;
            --skills-dest)
                require_arg "$1" "${2:-}"
                SKILLS_DEST="$2"
                shift
                ;;
            --skills-mode)
                require_arg "$1" "${2:-}"
                SKILLS_MODE="$2"
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                fail "Unknown option: $1"
                ;;
        esac
        shift
    done
}

load_versions() {
    [[ -f "$VERSIONS_FILE" ]] || fail "versions file not found: $VERSIONS_FILE"
    # shellcheck source=/dev/null
    source "$VERSIONS_FILE"
}

install_system_packages() {
    if ! command -v apt >/dev/null 2>&1; then
        warn "apt not found. Skipping system package installation."
        return
    fi

    log "System update and base package installation..."
    sudo apt update
    sudo apt upgrade -y
    sudo apt install -y zsh git curl wget build-essential unzip xclip locales

    log "Generating locales..."
    sudo locale-gen en_US.UTF-8 ja_JP.UTF-8
    sudo update-locale LANG=en_US.UTF-8
}

ensure_rust() {
    if command -v rustc >/dev/null 2>&1; then
        log "Rust is already installed."
        return
    fi

    log "Installing Rust (rustup)..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    # shellcheck source=/dev/null
    source "$HOME/.cargo/env"
}

install_cargo_tools() {
    local tools=(
        starship
        zellij
        yazi-fm
        yazi-cli
        oxker
        ripgrep
        fd-find
        eza
        bat
        gitui
        bottom
        xh
        git-delta
        just
        kdash
    )

    log "Installing Rust-based tools via cargo..."

    local installed
    installed="$(cargo install --list 2>/dev/null || true)"

    for tool in "${tools[@]}"; do
        if grep -q "^${tool} v" <<<"$installed"; then
            log "${tool} is already installed."
            continue
        fi

        log "Installing ${tool}..."
        cargo install "$tool" --locked
    done
}

install_fzf_and_zsh_plugins() {
    if [[ ! -d "$HOME/.fzf" ]]; then
        log "Installing fzf..."
        git clone --depth 1 https://github.com/junegunn/fzf.git "$HOME/.fzf"
        "$HOME/.fzf/install" --all
    fi

    if [[ ! -d "$HOME/.zsh/zsh-autosuggestions" ]]; then
        log "Installing zsh-autosuggestions..."
        git clone https://github.com/zsh-users/zsh-autosuggestions "$HOME/.zsh/zsh-autosuggestions"
    fi

    if [[ ! -d "$HOME/.zsh/zsh-syntax-highlighting" ]]; then
        log "Installing zsh-syntax-highlighting..."
        git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$HOME/.zsh/zsh-syntax-highlighting"
    fi
}

install_helix() {
    if command -v hx >/dev/null 2>&1; then
        log "Helix is already installed."
        return
    fi

    local helix_version="$HELIX_VERSION"
    local archive="helix-${helix_version}-x86_64-linux.tar.xz"
    local url="https://github.com/helix-editor/helix/releases/download/${helix_version}/${archive}"
    local tmp_dir

    log "Installing Helix editor from GitHub releases (${helix_version})..."

    mkdir -p "$HOME/.local/bin" "$CONFIG_DIR/helix/runtime"
    tmp_dir="$(mktemp -d)"

    curl -fsSL "$url" -o "$tmp_dir/$archive"
    tar -xf "$tmp_dir/$archive" -C "$tmp_dir"

    cp "$tmp_dir/helix-${helix_version}-x86_64-linux/hx" "$HOME/.local/bin/"
    cp -r "$tmp_dir/helix-${helix_version}-x86_64-linux/runtime/"* "$CONFIG_DIR/helix/runtime/"

    rm -rf "$tmp_dir"

    if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        export PATH="$HOME/.local/bin:$PATH"
    fi
}

expand_destination() {
    local value="$1"
    value="${value/#\~/$HOME}"
    value="${value//\$HOME/$HOME}"
    value="${value//\$XDG_CONFIG_HOME/$CONFIG_DIR}"
    printf '%s\n' "$value"
}

link_config_file() {
    local src="$1"
    local dest="$2"

    mkdir -p "$(dirname "$dest")"

    if [[ -L "$dest" ]]; then
        local current
        current="$(readlink "$dest")"
        if [[ "$current" == "$src" ]]; then
            log "Link already exists for $dest"
            return
        fi
        log "Updating symlink for $dest"
        ln -sfn "$src" "$dest"
        return
    fi

    if [[ -e "$dest" ]]; then
        local backup
        backup="${dest}.bak.$(date +%Y%m%d%H%M%S)"
        warn "Backing up existing file: $dest -> $backup"
        mv "$dest" "$backup"
    fi

    log "Linking $src -> $dest"
    ln -s "$src" "$dest"
}

link_configs_from_manifest() {
    [[ -f "$LINK_MANIFEST" ]] || fail "Link manifest not found: $LINK_MANIFEST"

    log "Linking configuration files from manifest..."

    while IFS='|' read -r src_rel dest_raw; do
        [[ -z "${src_rel// }" ]] && continue
        [[ "$src_rel" =~ ^# ]] && continue

        local src dest
        src="$BASE_DIR/$src_rel"
        dest="$(expand_destination "$dest_raw")"

        [[ -e "$src" ]] || fail "Source config not found: $src"
        link_config_file "$src" "$dest"
    done < "$LINK_MANIFEST"
}

setup_git_include() {
    local config_path="$BASE_DIR/config/git/config"

    if ! git config --global --get-all include.path | grep -qx "$config_path"; then
        log "Adding include.path to ~/.gitconfig"
        git config --global --add include.path "$config_path"
    fi
}

install_fonts() {
    [[ -d "$BASE_DIR/fonts" ]] || return

    shopt -s nullglob
    local fonts=("$BASE_DIR"/fonts/*.ttf)
    shopt -u nullglob

    (( ${#fonts[@]} > 0 )) || return

    log "Installing fonts..."
    mkdir -p "$HOME/.local/share/fonts"
    cp "${fonts[@]}" "$HOME/.local/share/fonts/"

    if command -v fc-cache >/dev/null 2>&1; then
        fc-cache -fv
    fi
}

change_default_shell() {
    local current_shell
    current_shell="$(basename "${SHELL:-}")"

    if [[ "$current_shell" == "zsh" ]]; then
        return
    fi

    log "Changing default shell to zsh..."
    chsh -s "$(command -v zsh)"
}

sync_agent_skills() {
    local sync_script="$BASE_DIR/scripts/sync-agent-skills.sh"

    [[ -x "$sync_script" ]] || fail "Skill sync script is missing or not executable: $sync_script"

    log "Syncing skills for agent: $SKILLS_AGENT"

    local cmd=("$sync_script" --agent "$SKILLS_AGENT" --mode "$SKILLS_MODE")
    if [[ -n "$SKILLS_DEST" ]]; then
        cmd+=(--dest "$SKILLS_DEST")
    fi

    "${cmd[@]}"
}

main() {
    parse_args "$@"
    load_versions
    mkdir -p "$CONFIG_DIR"

    if (( RUN_SYSTEM )); then
        install_system_packages
    fi

    if (( RUN_TOOLS )); then
        ensure_rust
        install_cargo_tools
        install_fzf_and_zsh_plugins
        install_helix
    fi

    if (( RUN_LINKS )); then
        link_configs_from_manifest
        setup_git_include
        install_fonts
    fi

    if (( RUN_SHELL )); then
        change_default_shell
    fi

    if (( RUN_SKILLS )); then
        sync_agent_skills
    fi

    log "Setup completed. Restart your terminal session."
}

main "$@"
