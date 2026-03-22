Enable extension.

  $ export _ANTIGEN_INTERACTIVE=false
  $ antigen ext cache
  $ antigen ext-list
  cache
  $ ANTIGEN_CACHE=$ADOTDIR/init.zsh

  $ prev=$(env)
  $ antigen reset
  Done. Please open a new shell to see the changes.

  $ antigen list
  You don't have any bundles.
  [1]

Can programatically generate cache.

  $ antigen reset &> /dev/null
  $ antigen cache-gen
  $ ls $ADOTDIR/init*
  .*init.zsh.* (re)
  .*init.zsh.zwc* (re)

Can serialize concurrent apply and keep ZSH populated.

  $ export PLUGIN_DIR
  $ export ANTIGEN_RACE_DELAY=0.2
  $ rm -f "$ADOTDIR/init.zsh" "$ADOTDIR/init.zsh.zwc" "$ADOTDIR/.resources" "$ADOTDIR/.lock"
  $ mkdir -p "$TESTDIR/zdotdir"
  $ ZDOTDIR="$TESTDIR/zdotdir" zsh "$TESTROOT/cache-race-helper.zsh" apply > "$TESTDIR/apply-1" 2>&1 & pid1=$!
  $ ZDOTDIR="$TESTDIR/zdotdir" zsh "$TESTROOT/cache-race-helper.zsh" apply > "$TESTDIR/apply-2" 2>&1 & pid2=$!
  $ wait $pid1 $pid2
  $ grep '^ZSH=' "$TESTDIR"/apply-* | sed 's/^[^:]*://g' | sort -u
  ZSH=.*/test-plugin (re)
  $ grep 'ZSH=""' "$ADOTDIR/init.zsh"
  [1]
  $ zcompile -t "$ADOTDIR/init.zsh.zwc"
  zwc file .* (re)
  .*/init.zsh (re)

Can serialize concurrent cache generation.

  $ rm -f "$ADOTDIR/init.zsh" "$ADOTDIR/init.zsh.zwc" "$ADOTDIR/.resources" "$ADOTDIR/.lock"
  $ ZDOTDIR="$TESTDIR/zdotdir" zsh "$TESTROOT/cache-race-helper.zsh" cache-gen > "$TESTDIR/cache-gen-1" 2>&1 & pid1=$!
  $ ZDOTDIR="$TESTDIR/zdotdir" zsh "$TESTROOT/cache-race-helper.zsh" cache-gen > "$TESTDIR/cache-gen-2" 2>&1 & pid2=$!
  $ wait $pid1 $pid2
  $ grep '^CACHE=' "$TESTDIR"/cache-gen-* | sed 's/^[^:]*://g' | sort -u
  CACHE=.*/init.zsh (re)
  $ grep 'ZSH=""' "$ADOTDIR/init.zsh"
  [1]
  $ zcompile -t "$ADOTDIR/init.zsh.zwc"
  zwc file .* (re)
  .*/init.zsh (re)

Can recover from a stale lock file.

  $ rm -f "$ADOTDIR/init.zsh" "$ADOTDIR/init.zsh.zwc" "$ADOTDIR/.resources" "$ADOTDIR/.lock"
  $ print -r -- 999999 > "$ADOTDIR/.lock"
  $ ZDOTDIR="$TESTDIR/zdotdir" zsh "$TESTROOT/cache-race-helper.zsh" cache-gen
  CACHE=.*/init.zsh (re)
  $ test ! -f "$ADOTDIR/.lock"
