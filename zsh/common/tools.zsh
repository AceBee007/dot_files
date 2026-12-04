# -----------------------------
# Plugin
# -----------------------------
# zplugが無ければインストール
if [[ ! -d ~/.zplug ]];then
  git clone https://github.com/zplug/zplug ~/.zplug
fi

if [[ -f ~/.zplug/init.zsh ]]; then
  # zplugを有効化する
  # Claude Code のシェルはプラグイン構成が違うので、キャッシュを分ける (共有すると互いに作り直して重複行ができる)
  [[ -n $CLAUDECODE ]] && ZPLUG_CACHE_DIR=~/.zplug/cache-claude
  source ~/.zplug/init.zsh

  # プラグインList
  # zplug "ユーザー名/リポジトリ名", タグ
  zplug "zsh-users/zsh-completions"
  zplug "zsh-users/zsh-autosuggestions"
  zplug "zsh-users/zsh-syntax-highlighting", defer:2
  # Claude Code のシェルでは enhancd を無効化 (対話用 cd 拡張のため不要。フックが壊れた状態で発火し awk / enhancd.log エラーが出る)
  if [[ -z $CLAUDECODE ]]; then
    zplug "b4b4r07/enhancd", use:init.sh
  fi
  #zplug "junegunn/fzf-bin", as:command, from:gh-r, file:fzf

  # インストールしていないプラグインをインストール
  if ! zplug check --verbose; then
    printf "Install? [y/N]: "
    if read -q; then
        echo; zplug install
    fi
  fi

  # コマンドをリンクして、PATH に追加し、プラグインは読み込む
  zplug load --verbose
fi

# -----------------------------
# Python
# -----------------------------
export PYENV_ROOT="$HOME/.pyenv"
path=($PYENV_ROOT/bin $path)
if (( $+commands[pyenv] )); then
  eval "$(pyenv init --path)"
  eval "$(pyenv init -)"
fi

# -----------------------------
# Golang
# -----------------------------
export GOENV_ROOT="$HOME/.goenv"
path=($GOENV_ROOT/bin $path)
if (( $+commands[goenv] )); then
  eval "$(goenv init -)"
fi
if (( $+commands[go] )); then
  export CGO_ENABLED=1
  #export GOPATH=$HOME/dev/go
  #export PATH=$PATH:$(go env GOROOT)/bin:$GOPATH/bin
fi

# -----------------------------
# Node
# -----------------------------
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"

# -----------------------------
# direnv
# -----------------------------
if (( $+commands[direnv] )); then
  eval "$(direnv hook zsh)"
fi

# -----------------------------
# Poetry
# -----------------------------
# pyproject.toml のあるディレクトリで開いたシェルは、poetry の仮想環境に入る
if [[ -e pyproject.toml ]] && (( $+commands[poetry] )); then
    #echo -e "You are in poetry directory"
    poetry shell
fi
