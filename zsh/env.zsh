# 入口(すべての zsh 用)。~/.zshenv の先頭から `source ~/.dot_files/zsh/env.zsh` で読む。rc.zsh も最初にこれを読む。
# ~/.zshenv は、スクリプトや `ssh ホスト コマンド` のような対話でない zsh も読む。
# そのため env.zsh という名前のファイルには、すぐ終わり、何も表示しない設定だけを置く。

DOT=${${(%):-%x}:A:h:h}   # このファイルの 2 つ上 = リポジトリのルート

case $OSTYPE in
  darwin*) DOT_OS=mac ;;
  linux*)  DOT_OS=ubuntu ;;  # shortcut: Linux はすべて ubuntu 扱い。別ディストリが増えたら /etc/os-release を読む
  *)       DOT_OS=other ;;   # 空にしない。空だと下の zsh/$DOT_OS/env.zsh がこのファイル自身を指し、読み込みが終わらない
esac

# 共通 → OS 別の順に読む
for f in $DOT/zsh/{common,$DOT_OS}/env.zsh(N); do source $f; done
unset f

# 自分の bin を PATH の先頭に置く(OS 別のファイルが PATH の前に足すので、ここで最後に足す)
path=(~/.local/bin $path)
if [[ -d ~/.cargo/bin ]]; then path=(~/.cargo/bin $path); fi   # Rust。入れていないマシンでは足さない
