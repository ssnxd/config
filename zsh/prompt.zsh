# Powerline prompt drawn by zsh itself: path, git, version, then a chevron on
# its own line. Git state comes from gitstatus (github.com/romkatv/gitstatus),
# a per-shell daemon that answers in a few milliseconds even in large repos,
# so a prompt costs no extra processes. Colours are the terminal's ANSI palette,
# so the prompt follows the Rex theme. Needs a Nerd Font (OpenMono Nerd).
#
# Install gitstatus: git clone --depth=1 https://github.com/romkatv/gitstatus ~/.local/share/gitstatus

zmodload zsh/datetime
zmodload -F zsh/stat b:zstat
setopt prompt_subst

typeset -g _p_dark='#0d1117'                  # text on the coloured segments
typeset -g _p_sep=$''                    # powerline arrow
typeset -g _p_apple=$''
typeset -g _p_branch=$''
typeset -g _p_tag=$''
typeset -g _p_lock=$'\U000F033E'
typeset -g _p_stash=$''

typeset -g _p_gitstatus=0
if [[ -r ${XDG_DATA_HOME:-$HOME/.local/share}/gitstatus/gitstatus.plugin.zsh ]]; then
  source ${XDG_DATA_HOME:-$HOME/.local/share}/gitstatus/gitstatus.plugin.zsh
  # -s/-u/-c/-d -1: count staged, unstaged, conflicted and untracked files without a cap.
  gitstatus_start -s -1 -u -1 -c -1 -d -1 _P_GIT && _p_gitstatus=1
fi

# Helpers return through REPLY, so a prompt forks no subshells.

# Same shape as the old starship prompt: blue path, green git, purple version,
# always all three, so the purple tip shows even when git or version is empty.
_p_line() {
  local d=$_p_dark
  REPLY="%K{blue}%F{$d}$1%K{green}%F{blue}$_p_sep%F{$d}$2%K{magenta}%F{green}$_p_sep%F{$d}$3%k%F{magenta}$_p_sep%f"
}

# Version of the package in this directory (package.json or Cargo.toml),
# cached until the file changes.
typeset -gA _p_version_cache
_p_version() {
  setopt local_options extended_glob
  REPLY=
  local f v line
  for f in package.json Cargo.toml; do
    [[ -f $f ]] || continue
    local -a mtime; zstat -A mtime +mtime -- $f 2>/dev/null
    local key="$PWD/$f:$mtime[1]"
    if (( ! ${+_p_version_cache[$key]} )); then
      v=
      while IFS= read -r line; do
        if [[ $line == (#b)[[:space:]]#(\"version\"|version)[[:space:]]#[:=][[:space:]]#\"([^\"]##)\"* ]]; then
          v=$match[2]; break
        fi
      done < $f
      _p_version_cache[$key]=$v
    fi
    v=$_p_version_cache[$key]
    [[ -n $v ]] && { REPLY="v$v"; return; }
  done
}

_p_git() {
  REPLY=
  (( _p_gitstatus )) || return
  gitstatus_query -t 0.5 _P_GIT || return
  [[ $VCS_STATUS_RESULT == ok-sync ]] || return
  local ref=${VCS_STATUS_LOCAL_BRANCH:-${VCS_STATUS_TAG:-${VCS_STATUS_COMMIT[1,7]}}}
  local s=
  (( VCS_STATUS_NUM_CONFLICTED )) && s+='='
  (( VCS_STATUS_STASHES ))        && s+=$_p_stash
  (( VCS_STATUS_NUM_UNSTAGED_DELETED + VCS_STATUS_NUM_STAGED_DELETED )) && s+='✘'
  (( VCS_STATUS_NUM_UNSTAGED - VCS_STATUS_NUM_UNSTAGED_DELETED > 0 )) && s+='!'
  (( VCS_STATUS_NUM_STAGED - VCS_STATUS_NUM_STAGED_DELETED > 0 ))     && s+='+'
  (( VCS_STATUS_NUM_UNTRACKED ))  && s+='?'
  if [[ -n $VCS_STATUS_REMOTE_BRANCH ]]; then
    local a=$VCS_STATUS_COMMITS_AHEAD b=$VCS_STATUS_COMMITS_BEHIND
    if (( a && b )); then s+="⇕⇡$a⇣$b"
    elif (( a )); then s+="⇡$a"
    elif (( b )); then s+="⇣$b"
    else s+='✓'
    fi
  fi
  REPLY=" $_p_branch ${ref//\%/%%} ${s:+$s }"
}

typeset -g _p_cmd_start= _p_first=1
_p_preexec() { _p_cmd_start=$EPOCHREALTIME }

_p_precmd() {
  local exit=$? took=
  if [[ -n $_p_cmd_start ]]; then
    local -i secs=$(( EPOCHREALTIME - _p_cmd_start ))  # integer: drops the fraction
    _p_cmd_start=
    if (( secs >= 2 )); then
      (( secs >= 3600 )) && took+="$(( secs / 3600 ))h"
      (( secs >= 60 )) && took+="$(( secs % 3600 / 60 ))m"
      took+="$(( secs % 60 ))s"
    fi
  fi

  local dir=${(%):-%3~}
  [[ -w $PWD ]] || dir+=" $_p_lock"
  _p_git
  local git=$REPLY
  _p_version
  local version=$REPLY
  [[ -n $version ]] && version=" $_p_tag ${version//\%/%%} "
  [[ -z $version && -n $git && -z $VCS_STATUS_LOCAL_BRANCH && -n $VCS_STATUS_TAG ]] &&
    version=" $_p_tag $VCS_STATUS_TAG "   # detached HEAD on a tag

  _p_line " $_p_apple  ${dir//\%/%%} " "$git" "$version"
  local line1=$REPLY
  [[ -n $took ]] && line1+=" %F{8}$took%f"
  local char="%B%F{$(( exit ? 1 : 2 ))}❯%f%b "

  # A blank line between commands, but not above the first prompt.
  (( _p_first )) && { _p_first=0; PROMPT="$line1"$'\n'"$char"; } || PROMPT=$'\n'"$line1"$'\n'"$char"
}

autoload -Uz add-zsh-hook
add-zsh-hook preexec _p_preexec
add-zsh-hook precmd _p_precmd
PROMPT2='%F{8}∙%f '
