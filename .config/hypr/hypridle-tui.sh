#!/usr/bin/env bash
# hypridle-tui -- terminal UI for hypridle.
#
# Lets you see the idle chain at a glance, switch hypridle itself on and off,
# and retune when each stage fires. Edits reach the daemon by restarting
# hypridle.service, because hypridle 0.1.7 handles no reload signal -- respawning
# is the only way to make it re-read hypridle.conf.
#
# The config is edited in place rather than regenerated: comments, ordering and
# the general{} block are preserved, so the annotated hypridle.conf keeps its
# explanations. Disabling a stage comments its block out with hyprconf's '#',
# which the daemon skips.
#
#   Super+I   launch
#   q         quit
#
# Env: HYPRIDLE_CONFIG to use a different config, HYPRIDLE_TUI_LIB=1 to source
# the functions without entering the UI (the test harness relies on this).
#
# Implementation note: each listener is held as a newline-joined string rather
# than a bash sub-array. This bash refuses both compound assignment to a
# variable subscript (`a[i]=(...)`) and nested subscript reads (`a[i][@]`), so
# 2D arrays are not usable here.

set -uo pipefail

CONFIG=${HYPRIDLE_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/hypr/hypridle.conf}
UNIT=hypridle.service

# ── model ────────────────────────────────────────────────────────────────────
# The file is split into a preamble and a list of listener{} blocks. L_GAP[i]
# holds the verbatim lines that *preceded* listener i -- for i=0 that is the file
# header, the general{} block and the blank line after it; for later blocks it
# is the separator above them. TRAIL is whatever follows the last block.
#
# Per listener: L_OPEN is the `listener {` line, L_RAW the rest of the block
# through its closing brace, plus the derived timeout / command / label / state.
L_GAP=() L_OPEN=() L_RAW=() L_TIMEOUT=() L_CMD=() L_LABEL=() L_ENABLED=()
TRAIL=''

NLISTEN=0
SEL=0
DIRTY=0
CFG_MTIME=0
MAXT=1

MSG=""
MSG_KIND=info

MIN_TIMEOUT=1
MAX_TIMEOUT=86400
BARW=20

# ── colours ──────────────────────────────────────────────────────────────────
if [[ -t 1 && -z ${NO_COLOR:-} ]]; then
  C_RST=$'\e[0m'; C_B=$'\e[1m'; C_DIM=$'\e[2m'; C_REV=$'\e[7m'
  C_GRN=$'\e[32m'; C_YEL=$'\e[33m'; C_RED=$'\e[31m'; C_CYN=$'\e[36m'
else
  C_RST=; C_B=; C_DIM=; C_REV=; C_GRN=; C_YEL=; C_RED=; C_CYN=
fi

log_error() { printf 'hypridle-tui: %s\n' "$*" >&2; }
set_msg()   { MSG=$1; MSG_KIND=${2:-info}; }

term_lines() {
  local n; n=$(tput lines 2>/dev/null)
  [[ $n =~ ^[0-9]+$ ]] && printf '%s' "$n" || printf 24
}

# ── small helpers ────────────────────────────────────────────────────────────

# Drop leading `#` markers and padding, so a commented-out block yields the same
# key/value pairs as a live one.
strip_lead() {
  local s=$1
  while [[ $s =~ ^[[:space:]]*# ]]; do
    s=${s#*#}
    s=${s#"${s%%[![:space:]]*}"}
  done
  printf '%s' "$s"
}

trim() {
  local s=$1
  s=${s#"${s%%[![:space:]]*}"}
  s=${s%"${s##*[![:space:]]}"}
  printf '%s' "$s"
}

# Value of `key = value` inside a block, empty if absent.
kv_get() {
  local key=$1 raw=$2 line c
  [[ -n $raw ]] || return 1
  while IFS= read -r line; do
    c=$(strip_lead "$line"); c=${c%%#*}
    c=$(trim "$c")
    if [[ $c == "$key"*"="* ]]; then
      c=$(trim "${c#*=}")
      printf '%s' "$c"
      return 0
    fi
  done <<< "$raw"
  return 1
}

# Human label derived from the stage's on-timeout command.
stage_label() {
  case "$1" in
    *brightnessctl*)  printf 'Dim' ;;
    *loginctl*lock*)  printf 'Lock' ;;
    *"dpms off"*)     printf 'Blank' ;;
    *dpms*)           printf 'Screen pwr' ;;
    *suspend*)        printf 'Suspend' ;;
    *poweroff*)       printf 'Power off' ;;
    *)                printf 'Custom' ;;
  esac
}

# Seconds -> "2m 30s" / "1h 05m"
fmt_dur() {
  local s=${1:-0}
  (( s < 0 )) && s=0
  if   (( s < 60 ));   then printf '%ds' "$s"
  elif (( s < 3600 )); then printf '%dm %02ds' $(( s / 60 )) $(( s % 60 ))
  else                      printf '%dh %02dm' $(( s / 3600 )) $(( (s % 3600) / 60 ))
  fi
}

# "900" / "15m" / "1h" -> DUR_SECS
DUR_SECS=0
parse_dur() {
  local v=${1,,}
  [[ $v =~ ^([0-9]+)([smhd]?)$ ]] || return 1
  local n=${BASH_REMATCH[1]} u=${BASH_REMATCH[2]}
  case $u in
    ''|s) DUR_SECS=$n ;;
    m)    DUR_SECS=$(( n * 60 )) ;;
    h)    DUR_SECS=$(( n * 3600 )) ;;
    d)    DUR_SECS=$(( n * 86400 )) ;;
  esac
  (( DUR_SECS < MIN_TIMEOUT ))  && DUR_SECS=$MIN_TIMEOUT
  (( DUR_SECS > MAX_TIMEOUT )) && DUR_SECS=$MAX_TIMEOUT
  return 0
}

# ── config parsing ───────────────────────────────────────────────────────────

file_mtime() { stat -c %Y "$CONFIG" 2>/dev/null || stat -f %m "$CONFIG" 2>/dev/null || printf 0; }

parse_config() {
  [[ -r $CONFIG ]] || { log_error "cannot read $CONFIG"; return 1; }

  L_GAP=(); L_OPEN=(); L_RAW=(); L_TIMEOUT=(); L_CMD=(); L_LABEL=(); L_ENABLED=()
  NLISTEN=0
  TRAIL=''

  # PENDING collects lines not yet attached to a listener. Whatever precedes a
  # listener{} -- the file header, general{}, the blank line between blocks --
  # becomes that listener's gap. Attaching gaps to the block that follows keeps a
  # comment sitting above the block it documents, and is what makes a no-edit
  # render byte-identical to the original.
  local line c open='' body='' pending=''
  local in_listener=0

  while IFS= read -r line || [[ -n $line ]]; do
    if (( in_listener )); then
      body+="$line"$'\n'
      c=$(strip_lead "$line"); c=${c%%#*}
      c=$(trim "$c")
      # A listener{} closes on a line that is just `}` once comments and padding
      # are gone. Matching that instead of counting braces keeps a `}` inside a
      # command string from ending the block early.
      if [[ $c == "}" ]]; then
        in_listener=0
        _admit_listener "$open" "${body%$'\n'}"
        body=''
      fi
    elif [[ $line =~ ^[[:space:]]*#?[[:space:]]*listener[[:space:]]*\{ ]]; then
      L_GAP[NLISTEN]=$pending
      pending=''
      in_listener=1
      open=$line
      body=''
    else
      pending+="$line"$'\n'
    fi
  done < "$CONFIG"

  TRAIL=$pending
  CFG_MTIME=$(file_mtime)
  return 0
}

_admit_listener() {
  local open=$1 raw=$2
  local i=$NLISTEN
  L_OPEN[i]=$open
  L_RAW[i]=$raw
  # A block whose opening line starts with '#' is commented out, i.e. off.
  if [[ $open =~ ^[[:space:]]*# ]]; then L_ENABLED[i]=0; else L_ENABLED[i]=1; fi

  local t cmd
  if t=$(kv_get timeout "$raw") && [[ $t =~ ^[0-9]+$ ]]; then
    L_TIMEOUT[i]=$t
  else
    L_TIMEOUT[i]=0
  fi

  cmd=$(kv_get on-timeout "$raw") || cmd=$(kv_get on_idle "$raw")
  L_CMD[i]=$cmd
  L_LABEL[i]=$(stage_label "$cmd")
  NLISTEN=$(( NLISTEN + 1 ))
}

# Set stage $1's timeout to $2, in the model and in the block text, preserving
# indentation and any trailing comment so hand-written notes survive an edit.
set_timeout() {
  local idx=$1 val=$2 line out='' head before cmt_col pad
  L_TIMEOUT[idx]=$val
  while IFS= read -r line; do
    if [[ $line =~ ^([[:space:]#]*)(timeout)([[:space:]]*=[[:space:]]*)([^#]*)(#.*)?$ ]]; then
      head="${BASH_REMATCH[1]}timeout${BASH_REMATCH[3]}${val}"
      # Keep the inline comment in the column it already occupied, so a
      # hand-aligned file stays aligned after an edit.
      if [[ -n ${BASH_REMATCH[5]:-} ]]; then
        before=${line%%#*}          # note: ${#line%%#*} is not valid bash
        cmt_col=${#before}
        pad=$(( cmt_col - ${#head} ))
        (( pad < 1 )) && pad=1
        line="$head$(printf '%*s' "$pad" '')${BASH_REMATCH[5]}"
      else
        line=$head
      fi
    fi
    out+="$line"$'\n'
  done <<< "${L_RAW[idx]}"
  L_RAW[idx]=${out%$'\n'}
}

# Flip stage $1 on or off by commenting its opening line.
set_enabled() {
  local idx=$1 on=$2 stripped
  stripped=$(trim "$(strip_lead "${L_OPEN[idx]}")")
  if (( on )); then
    L_OPEN[idx]=$stripped
  else
    L_OPEN[idx]="# $stripped"
  fi
  L_ENABLED[idx]=$on
}

# Prefix a line with '# ' unless it is blank or already commented.
comment_line() {
  local line=$1
  if [[ -z ${line//[[:space:]]/} ]] || [[ $line =~ ^[[:space:]]*# ]]; then
    printf '%s\n' "$line"
  else
    printf '# %s\n' "$line"
  fi
}

uncomment_line() {
  local line=$1
  if [[ $line =~ ^([[:space:]]*)#[[:space:]]?(.*)$ ]]; then
    printf '%s%s\n' "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}"
  else
    printf '%s\n' "$line"
  fi
}

# Print a gap verbatim, skipping when empty. Gaps keep their trailing newline
# (a blank line *is* content, unlike the closing brace of a block), so this
# feeds the string in rather than using a here-string, which would append an
# extra newline and emit a phantom blank line.
emit_gap() {
  local g=$1 line
  [[ -n $g ]] || return 0
  while IFS= read -r line || [[ -n $line ]]; do
    printf '%s\n' "$line"
  done < <(printf '%s' "$g")
}

# Emit one listener in its current state.
emit_listener() {
  local idx=$1 line
  if (( L_ENABLED[idx] )); then
    uncomment_line "${L_OPEN[idx]}"
    [[ -n ${L_RAW[idx]} ]] && while IFS= read -r line; do uncomment_line "$line"; done <<< "${L_RAW[idx]}"
  else
    comment_line "${L_OPEN[idx]}"
    [[ -n ${L_RAW[idx]} ]] && while IFS= read -r line; do comment_line "$line"; done <<< "${L_RAW[idx]}"
  fi
}

# Write the model back out, with a .bak alongside.
render_config() {
  local tmp i
  tmp=$(mktemp "$CONFIG.XXXXXX") || { log_error 'cannot create temp file'; return 1; }

  {
    for (( i = 0; i < NLISTEN; i++ )); do
      emit_gap "${L_GAP[i]}"
      emit_listener "$i"
    done
    emit_gap "$TRAIL"
  } > "$tmp" || { rm -f "$tmp"; log_error 'write failed'; return 1; }

  cp -p "$CONFIG" "$CONFIG.bak" 2>/dev/null
  cat "$tmp" > "$CONFIG" && rm -f "$tmp" || { rm -f "$tmp"; log_error 'replace failed'; return 1; }
  CFG_MTIME=$(file_mtime)
  return 0
}

# ── systemd ──────────────────────────────────────────────────────────────────

svc_active() { systemctl --user is-active "$UNIT" 2>/dev/null; }

# Seconds since ExecStart, via the monotonic stamp.
UP_SECS=0
svc_uptime() {
  local mono now
  mono=$(systemctl --user show "$UNIT" --property=ActiveEnterTimestampMonotonic --value 2>/dev/null)
  [[ $mono =~ ^[0-9]+$ ]] || { UP_SECS=0; return 1; }
  now=$(cut -d' ' -f1 /proc/uptime 2>/dev/null)
  [[ $now =~ ^[0-9.]+$ ]] || { UP_SECS=0; return 1; }
  UP_SECS=${now%%.*}
  (( UP_SECS > mono / 1000000 )) && UP_SECS=0
  return 0
}

svc_start()   { systemctl --user start   "$UNIT" 2>/dev/null; }
svc_stop()    { systemctl --user stop    "$UNIT" 2>/dev/null; }
svc_restart() { systemctl --user restart "$UNIT" 2>/dev/null; }

# ── model helpers ────────────────────────────────────────────────────────────

n_enabled() {
  local i n=0
  for (( i = 0; i < NLISTEN; i++ )); do (( L_ENABLED[i] )) && n=$(( n + 1 )); done
  printf '%d' "$n"
}

max_timeout() {
  local i m=0
  for (( i = 0; i < NLISTEN; i++ )); do
    (( L_ENABLED[i] )) && (( L_TIMEOUT[i] > m )) && m=${L_TIMEOUT[i]}
  done
  printf '%d' "$m"
}

# Index of the enabled stage that fires first, in BEST_IDX. -1 if none.
BEST_IDX=-1
first_enabled() {
  local i
  BEST_IDX=-1
  for (( i = 0; i < NLISTEN; i++ )); do
    (( L_ENABLED[i] )) || continue
    if (( BEST_IDX < 0 || L_TIMEOUT[i] < L_TIMEOUT[BEST_IDX] )); then BEST_IDX=$i; fi
  done
}

# First enabled stage firing no later than its predecessor, in BAD_IDX.
BAD_IDX=-1
order_warning() {
  local i prev=-1
  BAD_IDX=-1
  for (( i = 0; i < NLISTEN; i++ )); do
    (( L_ENABLED[i] )) || continue
    if (( prev >= 0 && L_TIMEOUT[i] <= L_TIMEOUT[prev] )); then BAD_IDX=$i; return 0; fi
    prev=$i
  done
  return 1
}

adjust() {
  local idx=$1 delta=$2
  local v=${L_TIMEOUT[idx]}
  v=$(( v + delta ))
  (( v < MIN_TIMEOUT ))  && v=$MIN_TIMEOUT
  (( v > MAX_TIMEOUT )) && v=$MAX_TIMEOUT
  set_timeout "$idx" "$v"
  DIRTY=1
  set_msg "${L_LABEL[idx]} fires after $(fmt_dur "$v")" info
}

toggle_stage() {
  local idx=$1 on=1
  (( L_ENABLED[idx] )) && on=0
  set_enabled "$idx" "$on"
  DIRTY=1
  if (( on )); then
    set_msg "${L_LABEL[idx]} enabled" info
  else
    set_msg "${L_LABEL[idx]} disabled -- its block is commented out" info
  fi
}

# ── drawing ──────────────────────────────────────────────────────────────────

# Pad plain text to a width, then colour it -- padding after colourising would
# count the escape bytes and throw the alignment off.
cpad() {
  local txt=$1 w=$2 col=$3 pad
  pad=$(( w - ${#txt} ))
  (( pad > 0 )) && txt+=$(printf '%*s' "$pad" '')
  printf '%s%s%s' "$col" "$txt" "$C_RST"
}

# '#' up to the stage's share of the largest enabled timeout, then spaces.
build_bar() {
  local v=$1 filled='' i rest sp=''
  if (( MAXT > 0 )); then
    for (( i = 1; i <= BARW; i++ )); do
      (( i * MAXT / BARW <= v )) && filled+="#" || break
    done
  fi
  rest=$(( BARW - ${#filled} ))
  (( rest > 0 )) && sp=$(printf '%*s' "$rest" '')
  printf '%s' "$filled$sp"
}

# One frame: home, clear, repaint everything. No cursor addressing below, so a
# taller stage list than the terminal can show just clips instead of wrapping.
draw() {
  local st nxt up dot svc_txt extra mc
  local i cursor label_col state_col after_col bar_col
  local state_txt after_txt bar_txt cmd

  st=$(svc_active)
  nxt=$(n_enabled)

  printf '\033[H\033[2J'
  printf '%s%s%s\n' "$C_REV" "${C_B} hypridle " "$C_RST"

  case $st in
    active)   dot="${C_GRN}●${C_RST}"; svc_txt=running ;;
    failed)   dot="${C_RED}●${C_RST}"; svc_txt=failed ;;
    inactive) dot="${C_YEL}○${C_RST}"; svc_txt=stopped ;;
    *)        dot="${C_YEL}?${C_RST}"; svc_txt=unknown ;;
  esac

  if svc_uptime && (( UP_SECS > 0 )); then up="for $(fmt_dur "$UP_SECS")"; else up=''; fi
  printf ' %s %s%s%s\n' "$dot" "$svc_txt" "${up:+ ${C_DIM}}" "${up:+$up}${up:+${C_RST}}"

  if (( nxt == 0 )); then extra='no stage enabled'; else extra="$nxt/$NLISTEN stages enabled"; fi
  printf '   %s%s%s\n' "$C_DIM" "$extra" "$C_RST"
  printf '   %s%s%s\n' "$C_DIM" "$CONFIG" "$C_RST"
  printf '\n'

  printf '  %s%s%s\n' \
    "$(cpad STAGE 11 "$C_B")$(cpad STATE 7 "$C_B")$(cpad 'AFTER IDLE' 11 "$C_B")SCALE" '' ''

  for (( i = 0; i < NLISTEN; i++ )); do
    cursor='  '
    label_col=''
    (( i == SEL )) && { cursor="${C_B}▸ ${C_RST}"; label_col=$C_B; }

    # Every cell goes through cpad as plain text plus a colour argument.
    # Colouring first and padding after would count the escape bytes as
    # printable width and shear the columns apart.
    if (( L_ENABLED[i] )); then
      state_txt='on'; state_col=$C_GRN
      after_txt=$(fmt_dur "${L_TIMEOUT[i]}"); after_col=''
      bar_txt=$(build_bar "${L_TIMEOUT[i]}"); bar_col=$C_CYN
    else
      state_txt='off'; state_col=$C_DIM
      after_txt='--'; after_col=$C_DIM
      bar_txt=$(build_bar 0); bar_col=$C_DIM
    fi

    printf '%s%s%s%s%s\n' \
      "$cursor" \
      "$(cpad "${L_LABEL[i]}" 11 "$label_col")" \
      "$(cpad "$state_txt" 7 "$state_col")" \
      "$(cpad "$after_txt" 11 "$after_col")" \
      "$(cpad "$bar_txt" "$BARW" "$bar_col")"

    cmd=${L_CMD[i]:-'(no on-timeout)'}
    printf '    %s%s%s\n' "$C_DIM" "$cmd" "$C_RST"
  done

  printf '\n'
  first_enabled
  if (( BEST_IDX < 0 )); then
    printf '  %s! every stage is disabled, hypridle will do nothing%s\n' "$C_YEL" "$C_RST"
  else
    printf '  %sfirst event:%s %s after %s idle\n' \
      "$C_DIM" "$C_RST" "${L_LABEL[BEST_IDX]}" "$(fmt_dur "${L_TIMEOUT[BEST_IDX]}")"
  fi

  if order_warning; then
    printf '  %s! %s fires at or before the stage above it%s\n' \
      "$C_YEL" "${L_LABEL[BAD_IDX]}" "$C_RST"
  fi

  printf '\n'
  if [[ -n $MSG ]]; then
    mc=$C_DIM
    case $MSG_KIND in ok) mc=$C_GRN ;; warn) mc=$C_YEL ;; error) mc=$C_RED ;; esac
    printf ' %s%s%s\n' "$mc" "$MSG" "$C_RST"
  fi

  printf '\n'
  printf ' %s↑↓ select   ←→ ±30s   H/L ±5m   space on/off   e exact   a hypridle   r apply   s save   q quit%s\n' \
    "$C_DIM" "$C_RST"
  if (( DIRTY )); then
    printf ' %sunsaved -- r applies, s saves, R reloads from disk%s\n' "$C_YEL" "$C_RST"
  fi
}

# ── input ────────────────────────────────────────────────────────────────────

# Sets $1 to a key name, or NONE when the read timed out (an idle tick, used to
# refresh the status line).
read_key() {
  local -n _out=$1
  local c='' rest='' c2=''
  IFS= read -rsn1 -t "${2:-0.2}" c || :
  if [[ $c == $'\e' ]]; then
    if IFS= read -rsn1 -t 0.05 rest; then
      if IFS= read -rsn1 -t 0.05 c2; then
        case "$rest$c2" in
          '[A') _out=UP ;;    '[B') _out=DOWN ;;
          '[C') _out=RIGHT ;; '[D') _out=LEFT ;;
          *)    _out=ESC ;;
        esac
      else
        _out=ESC
      fi
    else
      _out=ESC
    fi
  else
    _out=${c:-NONE}
  fi
}

# Single-line prompt; leaves cbreak so read behaves like a shell prompt.
prompt_line() {
  local prompt=$1 buf=''
  stty echo icanon min 0 time 0 2>/dev/null
  printf '\033[%d;1H\033[K %s' "$(($(term_lines) - 2))" "$prompt"
  IFS= read -r buf
  stty -echo -icanon min 1 time 0 2>/dev/null
  REPLY=$buf
}

enter_exact() {
  prompt_line "  ${L_LABEL[SEL]} after (900, 15m, 1h): "
  [[ -n $REPLY ]] || { set_msg 'unchanged' info; return; }
  if ! parse_dur "$REPLY"; then
    set_msg "not a duration: $REPLY" error
    return
  fi
  set_timeout "$SEL" "$DUR_SECS"
  DIRTY=1
  set_msg "${L_LABEL[SEL]} fires after $(fmt_dur "$DUR_SECS")" ok
}

do_master() {
  if [[ $(svc_active) == active ]]; then
    svc_stop  && set_msg 'hypridle stopped' ok || set_msg 'could not stop hypridle' error
  else
    svc_start && set_msg 'hypridle started' ok || set_msg 'could not start hypridle' error
  fi
}

do_save() {
  (( DIRTY )) || { set_msg 'no changes to save' info; return; }
  if render_config; then
    DIRTY=0
    set_msg "saved $CONFIG" ok
  else
    set_msg 'save failed' error
  fi
}

do_apply() {
  do_save
  if svc_restart; then
    set_msg 'hypridle restarted, new timeouts are live' ok
  else
    set_msg "restart failed -- is $UNIT known to systemd?" error
  fi
}

do_reload() {
  if parse_config; then
    DIRTY=0
    (( SEL < NLISTEN )) || SEL=$(( NLISTEN > 0 ? NLISTEN - 1 : 0 ))
    MAXT=$(max_timeout); (( MAXT > 0 )) || MAXT=1
    set_msg "reloaded $CONFIG from disk" ok
  else
    set_msg "could not read $CONFIG" error
  fi
}

tui_cleanup() {
  stty echo icanon 2>/dev/null
  printf '\033[?25h\033[?1049l'
}

tui() {
  MAXT=$(max_timeout); (( MAXT > 0 )) || MAXT=1

  # Read keys from the terminal even if the script was started with redirected
  # stdin. Only stdin is touched -- stdout still has to carry the painting, and
  # stderr is left alone on purpose so failures stay visible instead of being
  # swallowed by the redirection.
  if [[ ! -r /dev/tty ]]; then
    log_error 'no controlling tty'
    return 1
  fi
  exec </dev/tty

  printf '\033[?1049h\033[?25l'
  trap tui_cleanup EXIT INT TERM
  stty -echo -icanon min 1 time 0 2>/dev/null

  local key
  while :; do
    draw
    read_key key 2
    case $key in
      NONE)     ;;
      UP|k)     (( SEL > 0 ))          && SEL=$(( SEL - 1 )) ;;
      DOWN|j)   (( SEL < NLISTEN - 1 )) && SEL=$(( SEL + 1 )) ;;
      LEFT|h)   adjust "$SEL" -30 ;;
      RIGHT|l)  adjust "$SEL" 30 ;;
      H)        adjust "$SEL" -300 ;;
      L)        adjust "$SEL" 300 ;;
      ' '|TAB)  toggle_stage "$SEL" ;;
      e|E|ENTER) enter_exact ;;
      a|A)      do_master ;;
      r)        do_apply ;;
      s)        do_save ;;
      R)        do_reload ;;
      q|Q|ESC)  break ;;
      *)        ;;
    esac
    MAXT=$(max_timeout); (( MAXT > 0 )) || MAXT=1
  done
}

# Sourcing this file for tests must not launch the UI.
if [[ ${HYPRIDLE_TUI_LIB:-0} != 1 ]]; then
  if ! parse_config; then exit 1; fi
  if (( NLISTEN == 0 )); then
    log_error "no listener{} blocks found in $CONFIG"
    exit 1
  fi
  tui
fi