# Homebrew。Apple Silicon は /opt/homebrew、Intel は /usr/local にある
for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [[ -x $brew_bin ]]; then eval "$($brew_bin shellenv)"; break; fi
done
unset brew_bin
