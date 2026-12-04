# Homebrew。Apple Silicon は /opt/homebrew、Intel は /usr/local にある
for brew_bin in /opt/homebrew/bin/brew /usr/local/bin/brew; do
  if [[ -x $brew_bin ]]; then eval "$($brew_bin shellenv)"; break; fi
done

# Java。17 が無ければ既定の JDK になる。JDK が 1 つも無ければ JAVA_HOME は触らない
if java_home=$(/usr/libexec/java_home -v 17 2>/dev/null); then export JAVA_HOME=$java_home; fi

unset brew_bin java_home
