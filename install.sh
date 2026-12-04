#!/usr/bin/env bash
# dot_files のセットアップ。何度実行しても同じ結果になる。
#   1. ~/.dot_files がこのリポジトリを指すようにする
#   2. packages/ のパッケージを入れる(入れられないときは警告して先へ進む)
#   3. マシン専用のファイル(~/.zshrc など)の先頭に、読み込みの 1 行を足す
#   4. Ubuntu だけ: ロケールを作り、ログインシェルを zsh にする
#   5. このリポジトリのコミットに使う名前とメールアドレスを、このリポジトリだけに設定する
set -euo pipefail

DOT=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
LINK=$HOME/.dot_files

case $(uname -s) in
  Darwin) OS=mac ;;
  Linux)  OS=ubuntu ;;  # shortcut: Linux はすべて ubuntu 扱い。別ディストリが増えたら /etc/os-release を読む
  *) echo "未対応の OS: $(uname -s)" >&2; exit 1 ;;
esac

warn() { echo "警告: $*" >&2; }

# --- 1. ~/.dot_files ---------------------------------------------------------
# 設定ファイルはどれも ~/.dot_files/... を参照する。別の場所に clone したときはリンクを張る
if [ -L "$LINK" ] || [ ! -e "$LINK" ]; then
  ln -sfn "$DOT" "$LINK"
elif [ "$(cd "$LINK" && pwd -P)" != "$DOT" ]; then
  echo "$LINK が既にあり、このリポジトリ($DOT)ではない。どちらかを片付けてからやり直す" >&2
  exit 1
fi

# --- 2. パッケージ -----------------------------------------------------------
case $OS in
  mac)
    if command -v brew >/dev/null 2>&1; then
      brew bundle --no-upgrade --file="$DOT/packages/Brewfile" ||
        warn "brew bundle が失敗した。入っていないパッケージがある"
    else
      warn "Homebrew が無いのでパッケージは入れていない。https://brew.sh の手順で入れてから、もう一度実行する"
    fi
    ;;
  ubuntu)
    # root ならそのまま、そうでなければ sudo を使う
    if [ "$(id -u)" -eq 0 ]; then SUDO=""
    elif command -v sudo >/dev/null 2>&1; then SUDO=sudo
    else SUDO=none
    fi

    missing=""
    for p in $(grep -vE '^[[:space:]]*(#|$)' "$DOT/packages/apt.txt"); do
      dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q 'ok installed' || missing="$missing $p"
    done

    if [ -z "$missing" ]; then
      :
    elif [ "$SUDO" = none ]; then
      warn "sudo が無いのでパッケージは入れていない:$missing"
    else
      # $SUDO と $missing は、わざと引用符なしで単語に分けて渡す
      { $SUDO apt-get update && $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y $missing; } ||
        warn "apt-get が失敗した。入れようとしたもの:$missing"
    fi
    ;;
esac

# --- 3. 読み込みの 1 行 ------------------------------------------------------
# 先頭に足す。その下に書いてあるマシン専用の設定が後から読まれて、共通の設定に勝つ
hook() {
  local file=$1 line=$2
  if [ -L "$file" ]; then
    warn "$file はシンボリックリンクなので触っていない。マシン専用の実ファイルに置き換えてから、もう一度実行する"
  elif [ ! -e "$file" ]; then
    # 新しく作るファイルは本人だけが読めるようにする(トークンなどを書く場所になるため)
    ( umask 077; printf '%s\n' "$line" > "$file" )
  elif ! grep -qxF -- "$line" "$file"; then
    cp -p "$file" "$file.dot_files.tmp"   # 権限を引き継ぐ
    { printf '%s\n' "$line"; cat "$file"; } > "$file.dot_files.tmp"
    mv "$file.dot_files.tmp" "$file"      # 入れ替えは最後に 1 回。途中で止まっても元のファイルは壊れない
  fi
}

hook "$HOME/.zshenv"    'source ~/.dot_files/zsh/env.zsh'
hook "$HOME/.zshrc"     'source ~/.dot_files/zsh/rc.zsh'
hook "$HOME/.vimrc"     'source ~/.dot_files/vim/vimrc'
hook "$HOME/.tmux.conf" 'source-file ~/.dot_files/tmux/tmux.conf'
hook "$HOME/.gitconfig" '[include] path = ~/.dot_files/git/config'

# --- 4. Ubuntu だけの下準備 ---------------------------------------------------
if [ "$OS" = ubuntu ]; then
  # zsh/common/env.zsh が LANG=en_US.UTF-8 を使う
  if ! locale -a 2>/dev/null | grep -qiE '^en_US\.utf-?8$'; then
    { [ "$SUDO" != none ] && $SUDO locale-gen en_US.UTF-8 >/dev/null; } ||
      warn "en_US.UTF-8 のロケールを作れなかった"
  fi

  # ログインシェルを zsh にする
  zsh_bin=$(command -v zsh || true)
  user=$(id -un)
  if [ -z "$zsh_bin" ]; then
    warn "zsh が無いのでログインシェルは変えていない"
  elif [ "$(getent passwd "$user" | cut -d: -f7)" != "$zsh_bin" ]; then
    { [ "$SUDO" != none ] && $SUDO chsh -s "$zsh_bin" "$user"; } ||
      warn "ログインシェルを変えられなかった。自分で chsh -s $zsh_bin を実行する"
  fi
fi

# --- 5. このリポジトリのコミットに使う名前とメールアドレス ---------------------
# 公開リポジトリなので、コミットに ~/.gitconfig の [user] を使わない(本名や仕事用のアドレスのことがある)。
# 名前は Brook、メールアドレスは最初のコミットと同じものにする(アドレスはこのファイルに書かない)
if [ -e "$DOT/.git" ] && email=$(git -C "$DOT" log --max-parents=0 -1 --format=%ae 2>/dev/null) && [ -n "$email" ]; then
  git -C "$DOT" config --local user.name Brook
  git -C "$DOT" config --local user.email "$email"
else
  warn "このリポジトリの履歴を読めないので、コミットに使う名前とメールアドレスは設定していない"
fi

echo "完了。新しいシェルを開くと反映される"
