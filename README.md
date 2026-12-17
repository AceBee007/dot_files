# dot_files

macOS と Ubuntu で同じターミナル環境を使うための設定ファイル集です。zsh、vim、tmux、git の設定を管理します。

## セットアップ方法

### 実行するコマンド

```bash
git clone git@github.com:AceBee007/dot_files.git ~/.dot_files && ~/.dot_files/install.sh
```

### install.sh の処理内容

`install.sh` は次の 5 つの処理を行います。何度実行しても結果は同じです。

1. `~/.dot_files` がこのリポジトリを指すようにする。別の場所に clone した場合は、シンボリックリンクを作成する。
2. `packages/` のパッケージをインストールする。macOS は Homebrew、Ubuntu は apt を使用する。インストールできない場合は、警告を表示して処理を続ける。
3. マシン専用のファイルの先頭に、このリポジトリを読み込む 1 行を追加する。既存の内容は削除しない。ファイルが無い場合は、本人だけが読める権限で新しく作成する。
4. Ubuntu の場合は、`en_US.UTF-8` のロケールを生成し、ログインシェルを zsh に変更する。
5. このリポジトリのコミットに使う名前とメールアドレスを、このリポジトリだけに設定する。名前は `Brook`、メールアドレスは最初のコミットと同じものを使用する。これにより、`~/.gitconfig` の `[user]` に記載した名前とメールアドレスは、このリポジトリのコミットには使用されない。

### 追加される読み込み行

処理 3 で追加する行は次のとおりです。

| マシン専用のファイル | 追加する行 |
| --- | --- |
| `~/.zshenv` | `source ~/.dot_files/zsh/env.zsh` |
| `~/.zshrc` | `source ~/.dot_files/zsh/rc.zsh` |
| `~/.vimrc` | `source ~/.dot_files/vim/vimrc` |
| `~/.tmux.conf` | `source-file ~/.dot_files/tmux/tmux.conf` |
| `~/.gitconfig` | `[include] path = ~/.dot_files/git/config` |

### 初回起動時の動作

初回の起動時に、zsh は zplug でプラグインを、vim は Vundle でプラグインを取得します。

### 既存の設定があるマシンでの注意

`install.sh` は読み込みの 1 行を追加するだけで、既存の内容は削除しません。このリポジトリと同じ設定がマシン専用のファイルに残っている場合、同じ設定が 2 回読み込まれます。リポジトリに含まれている設定は、マシン専用のファイルから削除してください。

## 設定の配置先

設定は、適用したいマシンの範囲に応じて配置先を分けます。

| 配置先 | git での同期 | 配置する設定 |
| --- | --- | --- |
| `zsh/common/`、`vim/`、`git/`、`tmux/tmux.conf` | する | すべてのマシンに共通の設定 |
| `zsh/mac/`、`tmux/mac.conf`、`packages/Brewfile` | する | すべての macOS マシンに共通の設定 |
| `zsh/ubuntu/`、`tmux/ubuntu.conf`、`packages/apt.txt` | する | すべての Ubuntu マシンに共通の設定 |
| `~/.zshrc`、`~/.zshenv`、`~/.vimrc`、`~/.tmux.conf`、`~/.gitconfig` | しない | そのマシンだけの設定、秘密情報、仕事用の設定 |

**リポジトリに含めないもの**：このリポジトリは公開しているため、トークン、アカウント名、社内の URL は含めません。`~/.gitconfig` の `[user]` と署名の設定も、マシン専用のファイルに記載します。

**共通の設定の上書き**：マシン専用のファイルでは、読み込みの 1 行より下に記載した設定が後から読み込まれます。そのため、共通の設定をそのマシンだけ上書きできます。

## zsh の読み込み順

入口は 2 つあります。どちらの入口も、共通のファイルを読み込んでから OS 別のファイルを読み込みます。

| 入口 | 読み込み元 | 適用されるシェル |
| --- | --- | --- |
| `zsh/env.zsh` | `~/.zshenv` | すべての zsh。スクリプトや `ssh ホスト コマンド` のような、対話でない zsh を含む |
| `zsh/rc.zsh` | `~/.zshrc` | 対話シェル |

### すべての zsh に適用する設定

`zsh/env.zsh` が OS を判定し、`zsh/common/env.zsh` の次に `zsh/mac/env.zsh` または `zsh/ubuntu/env.zsh` を読み込みます。ロケールと PATH の基本的な設定は、ここに記載しています。

`env.zsh` という名前のファイルには、短時間で終わり、何も表示しない設定だけを記載します。対話でない zsh も読み込むためです。時間のかかる処理はすべてのスクリプトを遅くし、表示があると `scp` や `rsync` の通信が失敗することがあります。

### 対話シェルに適用する設定

`zsh/rc.zsh` は、最初に `zsh/env.zsh` を読み込みます。ログインシェルでは、`~/.zshenv` の後に OS の起動ファイルが PATH を並べ替えるためです。続けて、次の名前のファイルを左から順に読み込みます。

```
path → options → completion → prompt → aliases → functions → tools
```

それぞれの名前について、共通のファイルを読み込んでから OS 別のファイルを読み込みます。たとえば `aliases` の場合は、`zsh/common/aliases.zsh` の次に `zsh/mac/aliases.zsh` または `zsh/ubuntu/aliases.zsh` を読み込みます。

新しい名前のファイルを追加する場合は、`rc.zsh` の並びにもその名前を追加します。

### 人が開いた端末だけに適用する設定

次の設定は、人が開いた端末(対話シェルで、標準入力と標準出力が端末)だけに適用します。`rc.zsh` がこの条件を判定し、結果を変数 `DOT_TTY` に入れます。

- `aliases.zsh` のエイリアス
- `options.zsh` の `noclobber` と `mark_dirs`
- `functions.zsh` の `chpwd`(`cd` の後の `ls`)
- `tools.zsh` の zplug のプラグイン

端末を持たないシェルでは、これらを適用せず、zsh の既定の動作にします。Claude Code などのツールは、端末を持たない zsh で `~/.zshrc` を読み込み、その設定でコマンドを実行します。そこで `cp -i` の確認や上書きの禁止が効くと、コマンドが止まったり古いファイルが残ったりするためです。人向けの設定を追加する場合は、`DOT_TTY` が空でないときだけ適用します。

## 更新方法

```bash
git -C ~/.dot_files pull
```

更新した設定は、次に開いたシェルから反映されます。`install.sh` の再実行が必要になるのは、`packages/` を変更した場合と、`install.sh` に処理が追加された場合(読み込み行の追加など)です。

## 外部由来のファイル

`zsh/lib/git-prompt.sh` は、git 本体の `contrib/completion/git-prompt.sh` です(GPL-2.0)。
