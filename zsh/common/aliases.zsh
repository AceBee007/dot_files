# -----------------------------
# Alias
# -----------------------------
# グローバルエイリアス
alias -g L='| less'
alias -g H='| head'
alias -g G='| grep'
alias -g GI='| grep -ri'
alias grep='grep --color=auto'

# エイリアス
# ls そのもの(色の付け方)は OS で違うので、mac/ と ubuntu/ の aliases.zsh で決める
alias lst='ls -ltr'
alias la='ls -la'
alias ll='ls -l'

alias du="du -h"
alias su="su -l"
alias so='source'
alias vi='vim'
alias vz='vim ~/.zshrc'
alias c='cdr'
alias cp='cp -i'
alias rm='rm -i'
alias mkdir='mkdir -p'
alias ..='c ../'
alias back='pushd'
alias diff='diff -U1'

# historyに日付を表示
alias h="fc -lt '%F %T' 1"

alias tma='tmux attach'
alias tml='tmux list-window'

alias dki="docker run -i -t -P"
alias dex="docker exec -i -t"
alias drmf='docker stop $(docker ps -a -q) && docker rm $(docker ps -a -q)'

# Docker aliases
# remove all the exited image
alias dockerrmall='docker rm $(docker ps -a --filter status=exited -q)'
alias dockerrminone='docker rmi $(docker images | grep none | awk "{print \$3}")'
alias dockerffmpeg='docker run --rm -v "$(pwd):$(pwd)" -w "$(pwd)" jrottenberg/ffmpeg'

alias pipallupgrade="pip freeze --local | grep -v '^\-e' | cut -d = -f 1  | xargs pip install -U"

alias gocov2html="gocov convert coverage.out | gocov-html >! .vscode/coverage.html && open .vscode/coverage.html"
alias gocov2html2="gocov convert coverage-vscode-test.out | gocov-html >! .vscode/coverage-vscode-test.html && open .vscode/coverage-vscode-test.html"
