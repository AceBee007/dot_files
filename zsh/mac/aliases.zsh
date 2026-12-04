# BSD の ls は -G で色を付ける。色は LSCOLORS で決まる
export LSCOLORS=Exfxcxdxbxegedabagacad
alias ls='ls -ahFG'

# -Y はファイルシステムの種類を出す(GNU の -T に当たる)。古い macOS の df には無い
alias df='df -hY'
