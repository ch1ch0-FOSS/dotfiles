# =====================================================================
# ~/.bashrc - Vi-mode + Git prompt
# =====================================================================

# 1. SYSTEM INTEGRATION
if [ -f /etc/bashrc ]; then
    . /etc/bashrc
fi

# 2. ENVIRONMENT VARIABLES
export LANG=en_US.UTF-8
export LC_ALL=en_US.UTF-8
export _JAVA_AWT_WM_NONREPARENTING=1
export NB_DEFAULT_TEMPLATE="$HOME/.nb-templates/generic.md"
export BEADS_HOME="$HOME/beads-data"
export BEADS_DATA="$BEADS_HOME"

# 3. PATH CONFIGURATION
export PATH="/usr/local/bin:/usr/bin:/bin"
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"
export PATH="$PATH:$HOME/.opencode/bin"

# 4. VI MODE CONFIGURATION
set -o vi

# 5. HISTORY MANAGEMENT
export HISTSIZE=50000
export HISTFILESIZE=50000
export HISTCONTROL=ignoredups:erasedups
shopt -s histappend

# 6. GIT PROMPT
if [ -f /usr/share/doc/git/contrib/completion/git-prompt.sh ]; then
    # shellcheck source=/usr/share/doc/git/contrib/completion/git-prompt.sh
    . /usr/share/doc/git/contrib/completion/git-prompt.sh
    GIT_PS1_SHOWDIRTYSTATE=1
    GIT_PS1_SHOWUNSTAGEDFILES=1
    GIT_PS1_SHOWUPSTREAM="verbose"
fi

git_prompt() {
    # __git_ps1 prints like " (main*↑1)" when configured as below
    __git_ps1 " (%s)" 2>/dev/null
}

# 7. PS1 CONSTRUCTION (no static [I]; readline adds the dynamic one)
PS1="\[\033[38;5;250m\]\u@\h\[\033[0m\] \
\[\033[38;5;110m\]\w\[\033[0m\]\
\[\033[38;5;2m\]\$(git_prompt)\[\033[0m\] \
\[\033[38;5;254m\]\$\[\033[0m\] "

# 8. PROMPT COMMAND (shared history between shells)
PROMPT_COMMAND="${PROMPT_COMMAND:+$PROMPT_COMMAND$'\n'}history -a; history -c; history -r"

# 9. COMPLETION
if [ -f /etc/bash_completion ] && ! shopt -oq posix; then
    . /etc/bash_completion
fi

# 10. ESSENTIAL ALIASES
alias ..='cd ..'
alias ...='cd ../..'
#alias gst='git status'
#alias gco='git checkout'
#alias gbr='git branch'
#alias glog='git log --oneline -10'
#alias beads='~/.local/bin/bd'

if command -v lsd >/dev/null 2>&1; then
    alias ls='lsd'
    alias ll='lsd -alF'
    alias la='lsd -A'
    alias l='lsd -CF'
fi

# 13. DOTFILE FUNCTIONS
stow_sync() {
    cd "$HOME/.dotfiles" 2>/dev/null || return
    git pull origin main
    stow --restow --dir="$HOME/.stow" --target="$HOME" *
}

# =====================================================================
# 14. SSH Agent Management (via keychain)
# =====================================================================
# Use keychain for persistent SSH agent across sessions
if command -v keychain >/dev/null 2>&1; then
    eval $(keychain --eval --quiet ~/.ssh/id_ed25519 ~/.ssh/id_ed25519_forgejo)
fi

# =====================================================================
# 15. LOCAL OVERRIDES
# =====================================================================
# Load local overrides if they exist
[ -f ~/.bashrc.local ] && source ~/.bashrc.local

# =====================================================================
# End of ~/.bashrc
# =====================================================================


# =====================================================================
# System Info via FastFetch (no logo to save terminal space)
# =====================================================================
fastfetch 
# =====================================================================

export PATH="/home/ch1ch0/bin:$PATH"
export PATH="$HOME/bin:$PATH"
export PATH="$HOME/iac/bin:$PATH"
#export QWEN_HISTORY_DIR="$HOME/iac/.qwen"

# Wine/Lutris audio fix (PipeWire compatibility)
#alias lutris-audio='SDL_AUDIODRIVER=pulse PULSE_LATENCY_MSEC=60 PIPEWIRE_LATENCY=1024/48000 lutris'
alias opencode='TERM=foot opencode'
