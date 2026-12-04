# Java。17 が無ければ既定の JDK になる。JDK が 1 つも無ければ JAVA_HOME は触らない
if java_home=$(/usr/libexec/java_home -v 17 2>/dev/null); then export JAVA_HOME=$java_home; fi
unset java_home
