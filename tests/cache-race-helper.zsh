#!/usr/bin/env zsh

: ${ANTIGEN:?}
: ${ADOTDIR:?}
: ${PLUGIN_DIR:?}

export _ANTIGEN_INTERACTIVE=false
export ANTIGEN_AUTO_CONFIG=false
export ANTIGEN_CACHE="${ANTIGEN_CACHE:-$ADOTDIR/init.zsh}"
export ANTIGEN_RSRC="${ANTIGEN_RSRC:-$ADOTDIR/.resources}"

source "$ANTIGEN/antigen.zsh"

if [[ -n "${ANTIGEN_RACE_DELAY:-}" ]]; then
  functions -c -- -antigen-cache-generate -antigen-cache-generate-real
  -antigen-cache-generate () {
    sleep "$ANTIGEN_RACE_DELAY"
    -antigen-cache-generate-real "$@"
  }
fi

-antigen-use-oh-my-zsh () {
  typeset -g ZSH ZSH_CACHE_DIR
  ZSH="$PLUGIN_DIR"
  ZSH_CACHE_DIR="$ZSH/cache"
}

case "$1" in
  apply)
    antigen use oh-my-zsh || exit $?
    antigen bundle "$PLUGIN_DIR" > /dev/null 2>&1 || true
    antigen apply > /dev/null 2>&1 || exit $?
    print -r -- "ZSH=$ZSH"
    ;;
  cache-gen)
    antigen use oh-my-zsh || exit $?
    antigen bundle "$PLUGIN_DIR" > /dev/null 2>&1 || true
    antigen cache-gen > /dev/null 2>&1 || exit $?
    print -r -- "CACHE=$ANTIGEN_CACHE"
    ;;
  *)
    print -u2 -- "usage: cache-race-helper.zsh <apply|cache-gen>"
    exit 1
    ;;
esac
