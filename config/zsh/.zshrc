# .zshrc

# --- Environment ---
export EDITOR='vim'
export LANG='en_US.UTF-8'

# --- Paths ---
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

# bun
export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"
export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$BUN_INSTALL/_bun" ] && source "$BUN_INSTALL/_bun"

# pnpm
export PNPM_HOME="${PNPM_HOME:-$HOME/.local/share/pnpm}"
case ":$PATH:" in
  *":$PNPM_HOME:"*) ;;
  *) export PATH="$PNPM_HOME:$PATH" ;;
esac

# nvm
export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && source "$NVM_DIR/bash_completion"

# Local environment overrides (optional)
[ -f "$HOME/.local/bin/env" ] && source "$HOME/.local/bin/env"

# --- History ---
HISTFILE="$HOME/.zsh_history"
HISTSIZE=10000
SAVEHIST=10000
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY

# --- Docker auto-start (WSL2 only) ---
if grep -qi microsoft /proc/version 2>/dev/null && command -v service >/dev/null 2>&1; then
    if ! service docker status >/dev/null 2>&1; then
        sudo service docker start >/dev/null 2>&1
    fi
fi

# --- Completion ---
autoload -Uz compinit
compinit

# --- Plugins ---
[ -f "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh" ] && source "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh"
[ -f "$HOME/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] && source "$HOME/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# Accept autosuggestion with Ctrl+Space
bindkey '^ ' autosuggest-accept

# --- Prompt ---
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi

# --- FZF ---
[ -f "$HOME/.fzf.zsh" ] && source "$HOME/.fzf.zsh"
export FZF_DEFAULT_COMMAND='fd --type f --strip-cwd-prefix --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"

# --- Aliases ---
if command -v bat >/dev/null 2>&1; then
    alias cat='bat -p'
fi

if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons --git'
    alias ll='eza --icons --git -l'
    alias la='eza --icons --git -la'
    alias lt='eza --icons --git --tree'
fi

if command -v oxker >/dev/null 2>&1; then
    alias d='oxker'
fi

if command -v zellij >/dev/null 2>&1; then
    alias z='zellij'
fi

if command -v rg >/dev/null 2>&1; then
    alias grep='rg'
fi

if command -v hx >/dev/null 2>&1; then
    alias helix='hx'
fi

if command -v gitui >/dev/null 2>&1; then
    alias gu='gitui'
fi

if command -v kdash >/dev/null 2>&1; then
    alias k='kdash'
fi

if command -v xh >/dev/null 2>&1; then
    alias http='xh'
fi

if command -v btm >/dev/null 2>&1; then
    alias top='btm'
fi
