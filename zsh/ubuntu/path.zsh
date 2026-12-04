# Java。既定の java(update-alternatives で選んだもの)の場所から求める
if (( $+commands[java] )); then export JAVA_HOME=${commands[java]:A:h:h}; fi
