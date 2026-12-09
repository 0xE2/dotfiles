# force zsh to show the complete history
alias history="history 0"

# some more ls aliases
alias ll='ls -lah'
alias la='ls -A'
alias l='ls -CF'

alias m='micro'
alias ts='tailscale'
alias k='kubectl'
alias mr='mise run'

alias kctx='kubectx'
alias kns='kubens'

# https://stackoverflow.com/questions/24947080/implementing-autocompletion-to-zsh-aliases
# https://superuser.com/questions/1549955/how-to-export-hash-d-directories-to-scripts

# hash -d vs plain variable:
#   hash -d registers ~name in the named-directory table at startup, so prompt
#   abbreviation (~ws/foo) and ~name<Tab> completion work immediately. It does
#   not create $name.
#   A plain assignment creates $name, and ~name still resolves (zsh falls back
#   to a parameter whose value starts with "/"), but the prompt/completion only
#   pick it up after ~name has been expanded once. Add `export` to expose it
#   to child processes and scripts.
hash -d w=~/work # Roughly like (but also creates $w) - `w="${HOME}/work"``
hash -d ws=~/workspace

function lk {
    cd "$(walk --icons --preview --with-border "$@")"
}
