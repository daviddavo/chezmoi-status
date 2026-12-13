# chezmoi-status: startup check for chezmoi drift, uncommitted/unpushed changes, and upstream updates

() {
  [[ -o interactive && "$TERM" != "dumb" ]] || return 0
  (( $+commands[chezmoi] )) || return 0

  local src
  src="$(chezmoi source-path 2>/dev/null)" || return 0
  [[ -d "$src/.git" ]] || return 0

  local interval="${CHEZMOI_STATUS_FETCH_INTERVAL:-21600}"
  local cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}/chezmoi-status"
  local stamp_file="$cache_dir/last_fetch"

  if (( interval > 0 )) && (( $+commands[git] )); then
    zmodload -F zsh/stat b:zstat 2>/dev/null
    zmodload zsh/datetime 2>/dev/null
    local -A st
    local need_fetch=0
    if [[ ! -e "$stamp_file" ]]; then
      need_fetch=1
    elif zstat -H st "$stamp_file" 2>/dev/null; then
      (( EPOCHSECONDS - st[mtime] >= interval )) && need_fetch=1
    fi
    if (( need_fetch )); then
      mkdir -p "$cache_dir"
      touch "$stamp_file"
      ( git -C "$src" fetch -q </dev/null >/dev/null 2>&1 &| )
    fi
  fi

  local drift git_dirty ahead behind
  drift="$(chezmoi status 2>/dev/null)"
  git_dirty="$(git -C "$src" status --porcelain 2>/dev/null)"
  ahead="$(git -C "$src" rev-list '@{u}..HEAD' --count 2>/dev/null)"
  behind="$(git -C "$src" rev-list 'HEAD..@{u}' --count 2>/dev/null)"

  [[ -n "$drift" ]]       && print -P "%F{yellow}⚠ chezmoi: local drift (run 'chezmoi diff' / 'chezmoi re-add')%f"
  [[ -n "$git_dirty" ]]   && print -P "%F{yellow}⚠ chezmoi: uncommitted changes in source repo%f"
  (( ${ahead:-0} > 0 ))   && print -P "%F{yellow}⚠ chezmoi: ${ahead} unpushed commit(s)%f"
  (( ${behind:-0} > 0 ))  && print -P "%F{cyan}↓ chezmoi: ${behind} upstream update(s) (run 'chezmoi update')%f"
}
