# すべての zsh に効く共通の設定。ここに置けるものの条件は zsh/env.zsh の先頭にある

# ロケール。LC_ALL はここでは決めない(呼び出し側が LC_ALL=C のように指定した値を残すため)
export LANG=en_US.UTF-8
export LC_CTYPE=en_US.UTF-8

# 同じパスを二重に入れない(zsh の中から zsh を起動しても PATH が伸びない)
typeset -U path PATH
