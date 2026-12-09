# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.config/zsh/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export PATH="$HOME/go/bin:$HOME/.local/bin:$HOME/bin:$PATH"

# Activate mise after extending PATH so its managed tools take precedence
if [[ -x $HOME/.local/bin/mise ]]; then
  eval "$("$HOME/.local/bin/mise" activate zsh)"
fi

[ -f "${ZDOTDIR}/aliasrc.zsh" ] && source "${ZDOTDIR}/aliasrc.zsh"
[ -f "${ZDOTDIR}/optionrc.zsh" ] && source "${ZDOTDIR}/optionrc.zsh"
[ -f "${ZDOTDIR}/pluginrc.zsh" ] && source "${ZDOTDIR}/pluginrc.zsh"
[ -f "${ZDOTDIR}/env.zsh" ] && source "${ZDOTDIR}/env.zsh"

# History
HISTFILE=~/.histfile
HISTSIZE=5000
SAVEHIST=4000


# Don't consider certain characters ('/') part of the word
# Useful for path navigation
WORDCHARS=${WORDCHARS//\/}

# hide EOL sign ('%')
PROMPT_EOL_MARK=""

# Configure completion system

# https://thevaluable.dev/zsh-completion-guide-examples/
# run-help autoload / man zshmisc -> AUTOLOADING FUNCTIONS
# man zshbuiltins -> search autoload

shell_integration_root="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles/shell-integrations/current/zsh"
completion_generation=none
if [[ -d $shell_integration_root/completions ]]; then
  fpath=("$shell_integration_root/completions" "$ZDOTDIR/completions" "$ZDOTDIR/zfunc" "${fpath[@]}")
  completion_generation="${${shell_integration_root:A}:h:t}"
else
  fpath=("$ZDOTDIR/completions" "$ZDOTDIR/zfunc" "${fpath[@]}")
fi

ZSH_COMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/dotfiles-zcompdump-${ZSH_VERSION}-${completion_generation}"
# https://www.reddit.com/r/zsh/comments/13sy6z6/understanding_autoload_x/
# -U - suppress alias expansion during reading
# -z - mark the function to be autoloaded using the zsh style
autoload -Uz compinit
compinit -i -d "$ZSH_COMPDUMP"
autoload -U bashcompinit && bashcompinit
zmodload -i zsh/parameter

for integration_file in "$shell_integration_root"/integrations/*.zsh(N); do
  source "$integration_file"
done

for completion_alias in \
  k:kubectl \
  kctx:kubectx \
  kns:kubens \
  m:micro \
  ts:tailscale; do
  alias_name=${completion_alias%%:*}
  target_name=${completion_alias#*:}
  if [[ -n ${_comps[$target_name]-} ]]; then
    compdef "${_comps[$target_name]}" "$alias_name"
  fi
done
unset alias_name completion_alias completion_generation integration_file shell_integration_root target_name


####################################################################################################
# Configure key bindings
####################################################################################################

# bindkey -l will give you a list of existing keymap names
# bindkey -M <keymap> will list all the bindings in a given keymap
# bindkey with no arguments will print all keybindings for main (emacs or viins) keymap
# zle -al will list all the widgets (functions) you can bind to keys
# man zshzle (https://zsh.sourceforge.io/Doc/Release/Zsh-Line-Editor.html) -> STANDARD WIDGETS section
# sed -n l will show you the characters that are being typed
# zmodload zsh/terminfo
# https://github.com/romkatv/zsh4humans/blob/bb139177bced8338e99e78380b2932b1a9c32209/fn/-z4h-init#L319 | some of default bindings
bindkey -e                                        # emacs key bindings
# bindkey ' ' magic-space                           # do history expansion on space
bindkey '^U' backward-kill-line                   # ctrl + U
# bindkey '^[[3;5~' kill-word                       # ctrl + Supr
bindkey '^[[3~' delete-char                       # delete
bindkey '^[[1;5C' forward-word                    # ctrl + right arrow
bindkey '^[[1;5D' backward-word                   # ctrl + left arrow
bindkey '^[[5~' beginning-of-buffer-or-history    # page up
bindkey '^[[6~' end-of-buffer-or-history          # page down
bindkey '^[[H' beginning-of-line                  # home
bindkey '^[[F' end-of-line                        # end
bindkey '^[[Z' undo                               # shift + tab undo last action

# Just '^[[A' / '^[[B' doesn't work for me
# https://invisible-island.net/ncurses/man/user_caps.5.html#h3-Extended-key-definitions
bindkey "$terminfo[kcuu1]" history-substring-search-up   # up arrow
bindkey "$terminfo[kcud1]" history-substring-search-down # down arrow
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down

####################################################################################################
# Set up colors
####################################################################################################

# autoload -U colors && colors

# Enable color support of ls, less and man, and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    # test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    export LS_COLORS="$LS_COLORS:ow=30;44:" # fix ls color for folders with 777 permissions

    alias ls='ls --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
    alias diff='diff --color=auto'
    alias ip='ip --color=auto'

    # Color man 
    # https://unix.stackexchange.com/questions/108699/documentation-on-less-termcap-variables
    # https://www.gnu.org/software/termutils/manual/termcap-1.3/html_mono/termcap.html#SEC33 -> search `mb' etc
    export LESS_TERMCAP_mb=$'\E[1;31m'     # begin blink
    export LESS_TERMCAP_md=$'\E[1;36m'     # begin bold
    export LESS_TERMCAP_me=$'\E[0m'        # reset bold/blink
    export LESS_TERMCAP_so=$'\E[01;43;34m' # begin highlight
    export LESS_TERMCAP_se=$'\E[0m'        # reset highlight
    export LESS_TERMCAP_us=$'\E[1;32m'     # begin underline
    export LESS_TERMCAP_ue=$'\E[0m'        # reset underline
    export LESS=-R # allows raw control characters only for colors to be displayed

    # Take advantage of $LS_COLORS for completion as well
    zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
    zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
fi

####################################################################################################
# Enable completion features
####################################################################################################

zstyle ':completion:*:*:*:*:*' menu select  # navigate completions using the arrow keys
zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' completer _expand _complete
zstyle ':completion:*' format 'Completing %d'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'  # allows case-insensitive matching
zstyle ':completion:*' rehash true  # automatically find new executables in path
zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
zstyle ':completion:*' use-compctl false
zstyle ':completion:*' verbose true
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'

####################################################################################################
# Set up config for plugins
####################################################################################################

# zsh-users/zsh-autosuggestions
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#999'

# The command-not-found will look-up command in the database and suggest
# installation of packages available from the repository
if [ -f /etc/zsh_command_not_found ]; then
    . /etc/zsh_command_not_found
fi

# To customize prompt, run `p10k configure` or edit $ZDOTDIR/.p10k.zsh.
[[ ! -f $ZDOTDIR/.p10k.zsh ]] || source $ZDOTDIR/.p10k.zsh


####################################################################################################
# Other
####################################################################################################

# Required for GPG passphrase prompts in terminal
export GPG_TTY=$(tty)

autoload -Uz get_tunnel_ipv4
autoload -Uz mitmproxy-env
autoload -Uz pipxu-shell
autoload -Uz kpx

if (( $+commands[podman] )) && (( $+commands[wslinfo] )); then
  export DOCKER_HOST=unix://mnt/wsl/podman-sockets/podman-machine-default/podman-root.sock
fi
