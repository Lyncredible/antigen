# Initialize lock lib
-antigen-lock-init () {
  # Default lock path.
  -antigen-set-default ANTIGEN_LOCK $ADOTDIR/.lock
  typeset -g _ANTIGEN_LOCK_PROCESS=false
  typeset -g _ANTIGEN_LOCK_OWNER=''
  typeset -g _ANTIGEN_LOCK_WAITED=false
  
  # Use env variable to determine if we should load this extension
  -antigen-set-default ANTIGEN_MUTEX true
  # Set ANTIGEN_MUTEX to false to avoid loading this extension
  if [[ $ANTIGEN_MUTEX == true ]]; then
    return 0;
  fi
  
  # Do not use mutex
  return 1;
}

-antigen-lock-owner-alive () {
  local owner="$1"
  [[ -n "$owner" && "$owner" == <-> ]] || return 1
  kill -0 "$owner" 2> /dev/null
}

-antigen-lock-read-owner () {
  local owner=''
  [[ -f "$ANTIGEN_LOCK" ]] || return 1
  IFS= read -r owner < "$ANTIGEN_LOCK" || return 1
  print -r -- "$owner"
}

-antigen-lock-take () {
  local owner="$$"

  setopt localoptions noclobber
  print -r -- "$owner" > "$ANTIGEN_LOCK" 2> /dev/null || return 1

  _ANTIGEN_LOCK_OWNER="$owner"
  return 0
}

-antigen-lock-acquire () {
  local owner="$$"
  local waited=false

  if [[ "$_ANTIGEN_LOCK_OWNER" == "$owner" ]]; then
    return 0
  fi

  while true; do
    if -antigen-lock-take; then
      _ANTIGEN_LOCK_WAITED=$waited
      return 0
    fi

    local current_owner=$(-antigen-lock-read-owner 2> /dev/null)
    if [[ -z "$current_owner" ]]; then
      rm -f -- "$ANTIGEN_LOCK" 2> /dev/null
      continue
    fi

    if [[ "$current_owner" == "$owner" ]]; then
      _ANTIGEN_LOCK_OWNER="$owner"
      return 0
    fi

    if ! -antigen-lock-owner-alive "$current_owner"; then
      rm -f -- "$ANTIGEN_LOCK" 2> /dev/null
      continue
    fi

    [[ $_ANTIGEN_LOCK_PROCESS == false ]] && printf "Antigen: Another process in running.\n"
    _ANTIGEN_LOCK_PROCESS=true
    waited=true
    sleep 0.05
  done
}

-antigen-lock-release () {
  local owner="$$"
  local current_owner=$(-antigen-lock-read-owner 2> /dev/null)

  WARN "Freeing antigen-lock file at $ANTIGEN_LOCK"

  if [[ "$_ANTIGEN_LOCK_OWNER" == "$owner" && ( -z "$current_owner" || "$current_owner" == "$owner" ) ]]; then
    rm -f -- "$ANTIGEN_LOCK" &> /dev/null
  fi

  _ANTIGEN_LOCK_OWNER=''
  _ANTIGEN_LOCK_PROCESS=false
  _ANTIGEN_LOCK_WAITED=false
}

-antigen-lock-execute () {
  # Hook antigen-apply in order to serialize shared cache work.
  antigen-lock () {
    LOG "antigen-lock called"
    if ! -antigen-lock-acquire; then
      return -1
    fi
  }
  antigen-add-hook antigen-apply antigen-lock pre
}
