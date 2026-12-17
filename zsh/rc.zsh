# 入口(対話シェル用)。~/.zshrc の先頭から `source ~/.dot_files/zsh/rc.zsh` で読む。
# 同じ名前のファイルを「共通 → OS 別」の順に読む。

# DOT と DOT_OS を決め、env.zsh の設定を読む。~/.zshenv でも読んでいるが、ログインシェルでは
# その後に OS の起動ファイル(macOS の /etc/zprofile など)が PATH を並べ替えるので、ここで読み直す
source ${${(%):-%x}:A:h}/env.zsh

# 人が開いた端末(対話シェルで、標準入出力が端末)のときだけ、人向けの設定を読む。
# Claude Code などは端末なしの zsh で ~/.zshrc を読み、その設定でコマンドを動かすので、そこでは既定の動作にする。
# 人向けの設定: aliases.zsh のエイリアス、options.zsh の noclobber と mark_dirs、functions.zsh の chpwd、tools.zsh のプラグイン
if [[ -o interactive && -t 0 && -t 1 ]]; then DOT_TTY=1; else DOT_TTY=; fi

# 並びは読み込み順。
# path は tools より前(ツールがあるかどうかの確認が PATH に依存する)。
# aliases は functions より前(エイリアスは関数を定義した時点で展開される)。
for name in path options completion prompt aliases functions tools; do
  if [[ $name == aliases && -z $DOT_TTY ]]; then continue; fi
  for f in $DOT/zsh/{common,$DOT_OS}/$name.zsh(N); do source $f; done
done
unset name f

# 自分の bin を PATH の先頭に戻す(brew や pyenv などが、読み込みの途中で PATH の前に入るため)
path=(~/.local/bin ~/bin $path)
