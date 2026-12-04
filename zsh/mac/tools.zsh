# Homebrew で入れたツール。HOMEBREW_PREFIX は mac/path.zsh の brew shellenv が設定する
if [[ -n $HOMEBREW_PREFIX ]]; then
  # nvm(~/.nvm に直接入れた nvm は common/tools.zsh が読む)
  [ -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ] && . "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
  [ -s "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm" ] && . "$HOMEBREW_PREFIX/opt/nvm/etc/bash_completion.d/nvm"

  # The next line updates PATH for the Google Cloud SDK.
  [ -f "$HOMEBREW_PREFIX/share/google-cloud-sdk/path.zsh.inc" ] && . "$HOMEBREW_PREFIX/share/google-cloud-sdk/path.zsh.inc"

  # The next line enables shell command completion for gcloud.
  [ -f "$HOMEBREW_PREFIX/share/google-cloud-sdk/completion.zsh.inc" ] && . "$HOMEBREW_PREFIX/share/google-cloud-sdk/completion.zsh.inc"
fi
