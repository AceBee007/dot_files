# 入口(対話シェル用)。~/.zshrc の先頭から `source ~/.dot_files/zsh/rc.zsh` で読む。
# 同じ名前のファイルを「共通 → OS 別」の順に読む。

# DOT と DOT_OS を決め、env.zsh の設定を読む。~/.zshenv でも読んでいるが、ログインシェルでは
# その後に OS の起動ファイル(macOS の /etc/zprofile など)が PATH を並べ替えるので、ここで読み直す
source ${${(%):-%x}:A:h}/env.zsh

# 並びは読み込み順。
# path は tools より前(ツールがあるかどうかの確認が PATH に依存する)。
# aliases は functions より前(エイリアスは関数を定義した時点で展開される)。
for name in path options completion prompt aliases functions tools; do
  for f in $DOT/zsh/{common,$DOT_OS}/$name.zsh(N); do source $f; done
done
unset name f

# 自分の bin を PATH の先頭に戻す(brew や pyenv などが、読み込みの途中で PATH の前に入るため)
path=(~/.local/bin ~/bin $path)
