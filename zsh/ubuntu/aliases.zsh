# GNU の ls は --color で色を付ける。色は LS_COLORS(common/completion.zsh)で決まる
alias ls='ls -ahF --color=auto'

alias df='df -Th'

# macOS の open に当たるもの
(( $+commands[xdg-open] )) && alias open='xdg-open'
