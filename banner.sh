
#!/data/data/com.termux/files/usr/bin/bash
# ================================================================
#  TERMUX ANIMATED BANNER  v2
#  à¦¬à§à¦¯à¦¬à¦¹à¦¾à¦°:
#     bash banner.sh              -> à¦à¦•à¦¬à¦¾à¦° à¦šà¦¾à¦²à¦¿à¦¯à¦¼à§‡ à¦¦à§‡à¦–à§à¦¨
#     bash banner.sh --install    -> à¦ªà§à¦°à¦¤à¦¿à¦¬à¦¾à¦° Termux à¦–à§à¦²à¦²à§‡ à¦…à¦Ÿà§‹ à¦šà¦²à¦¬à§‡ + root prompt
#     bash banner.sh --uninstall  -> à¦¸à¦¬ à¦†à¦—à§‡à¦° à¦®à¦¤à§‹ à¦•à¦°à§‡ à¦¦à§‡à¦¬à§‡
# ================================================================

# ------------------------- CONFIG -------------------------------
NAME="MEHIDI BRO"           # à¦¬à¦¡à¦¼ à¦²à§‹à¦—à§‹à¦° à¦¨à¦¾à¦®
OPERATOR="MEHIDI BRO"    # Operator à¦«à¦¿à¦²à§à¦¡
THEME="red"            # red | green | cyan | purple
SPEED=0.008            # à¦Ÿà¦¾à¦‡à¦ªà¦¿à¦‚ à¦¸à§à¦ªà¦¿à¦¡ (à¦•à¦® = à¦¦à§à¦°à§à¦¤, à§¦ = à¦¤à¦¾à§Žà¦•à§à¦·à¦£à¦¿à¦•)
RAIN_SECONDS=2         # rain à¦®à§‹à¦Ÿ à¦•à¦¤à¦•à§à¦·à¦£ à¦šà¦²à¦¬à§‡ (à¦¸à§‡à¦•à§‡à¦¨à§à¦¡, à§§-à§© à¦­à¦¾à¦²à§‹)
FIGFONT="standard"     # figlet à¦«à¦¨à§à¦Ÿ: standard, slant, big, small, banner3 ...
# ----------------------------------------------------------------

ESC=$'\033'
case "$THEME" in
  green)  C=32 ;; cyan) C=36 ;; purple) C=35 ;; *) C=31 ;;
esac
R="${ESC}[1;${C}m"   # à¦‰à¦œà§à¦œà§à¦¬à¦² à¦®à§‚à¦² à¦°à¦™
D="${ESC}[0;${C}m"   # à¦—à¦¾à¦¢à¦¼ à¦°à¦™ (à¦²à§‡à¦œ/à¦«à§‡à¦¡)
W="${ESC}[1;37m"     # à¦¸à¦¾à¦¦à¦¾
G="${ESC}[1;32m"     # à¦¸à¦¬à§à¦œ (OK / ACCESS / ONLINE à¦‡à¦¤à§à¦¯à¦¾à¦¦à¦¿à¦° à¦œà¦¨à§à¦¯)
N="${ESC}[0m"

COLS=${BANNER_COLS:-$(tput cols 2>/dev/null || echo 45)}
LINES_N=${BANNER_LINES:-$(tput lines 2>/dev/null || echo 24)}
HOST=$(echo "$NAME" | tr 'A-Z ' 'a-z-')

hide_cursor() { printf '%s' "${ESC}[?25l"; }
show_cursor() { printf '%s' "${ESC}[?25h"; }
cleanup() { show_cursor; printf '%s' "$N"; }

# ---------- à¦Ÿà¦¾à¦‡à¦ªà¦°à¦¾à¦‡à¦Ÿà¦¾à¦° ----------
# à¦°à¦™ à¦¦à¦¿à¦¯à¦¼à§‡ à¦²à§‡à¦–à¦¾ à¦à¦• à¦à¦• à¦…à¦•à§à¦·à¦° à¦•à¦°à§‡ à¦Ÿà¦¾à¦‡à¦ª à¦•à¦°à§‡ (à¦²à¦¾à¦‡à¦¨ à¦¶à§‡à¦· à¦•à¦°à§‡ à¦¨à¦¾)
type_seg() {
  local color="$1" text="$2" i
  printf '%s' "$color"
  if [[ "$SPEED" == "0" ]]; then printf '%s' "$text"; return; fi
  for ((i=0; i<${#text}; i++)); do
    printf '%s' "${text:$i:1}"
    sleep "$SPEED"
  done
}

# à¦ªà§à¦°à§‹ à¦²à¦¾à¦‡à¦¨ à¦Ÿà¦¾à¦‡à¦ª à¦•à¦°à§‡ à¦¨à¦¤à§à¦¨ à¦²à¦¾à¦‡à¦¨à§‡ à¦¯à¦¾à¦¯à¦¼
type_text() {
  type_seg "${2:-$R}" "$1"
  printf '%s\n' "$N"
}

# ---------- 1) Matrix rain (à¦¸à§‹à¦œà¦¾ à¦¨à¦¿à¦šà§‡ à¦ªà¦¡à¦¼à§‡, à¦²à§‡à¦œ à¦®à§à¦›à§‡ à¦¯à¦¾à¦¯à¦¼) ----------
matrix_rain() {
  local chars='01ABCDEFGHIJKLMNOPQRSTUVWXYZ$#%&@*<>/|=+'
  local nch=${#chars}
  local ncols=$(( (COLS + 1) / 2 ))
  local -a head len spd wh active
  local c x h p m t ch ch2 buf alive frame=0 spawning spawn_frames max_frames

  for ((c=0; c<ncols; c++)); do
    head[c]=$(( -(RANDOM % LINES_N) ))   # à¦¸à§à¦•à§à¦°à¦¿à¦¨à§‡à¦° à¦‰à¦ªà¦°à§‡ à¦†à¦²à¦¾à¦¦à¦¾ à¦†à¦²à¦¾à¦¦à¦¾ à¦¸à¦®à¦¯à¦¼à§‡ à¦¶à§à¦°à§
    len[c]=$(( 5 + RANDOM % 10 ))
    spd[c]=$(( 1 + RANDOM % 2 ))
    (( RANDOM % 5 == 0 )) && wh[c]=1 || wh[c]=0   # à¦ªà§à¦°à¦¾à¦¯à¦¼ à§«à¦Ÿà¦¾à¦° à§§à¦Ÿà¦¾ à¦•à¦²à¦¾à¦®à§‡à¦° à¦®à¦¾à¦¥à¦¾ à¦¸à¦¾à¦¦à¦¾
    active[c]=1
  done

  spawn_frames=$(( RAIN_SECONDS * 20 ))        # à¦¨à¦¤à§à¦¨ à¦•à¦²à¦¾à¦® à¦à¦‡ à¦¸à¦®à¦¯à¦¼ à¦ªà¦°à§à¦¯à¦¨à§à¦¤ à¦ªà¦¡à¦¼à¦¬à§‡
  max_frames=$(( spawn_frames + 14 ))          # à¦à¦°à¦ªà¦° à¦¬à¦¡à¦¼à¦œà§‹à¦° à¦à¦¤à¦Ÿà§à¦•à§ à¦¸à¦®à¦¯à¦¼à§‡à¦‡ à¦¶à§‡à¦·
  clear
  while :; do
    buf=""; alive=0
    (( frame < spawn_frames )) && spawning=1 || spawning=0

    for ((c=0; c<ncols; c++)); do
      (( active[c] )) || continue
      alive=1
      (( frame % spd[c] )) && continue

      head[c]=$(( head[c] + 1 ))
      h=${head[c]}
      x=$(( c * 2 + 1 ))

      # à¦®à¦¾à¦¥à¦¾
      if (( h >= 1 && h <= LINES_N )); then
        ch=${chars:RANDOM%nch:1}
        if (( wh[c] )); then buf+="${ESC}[${h};${x}H${W}${ch}"
        else                 buf+="${ESC}[${h};${x}H${R}${ch}"; fi
      fi
      # à¦†à¦—à§‡à¦° à¦®à¦¾à¦¥à¦¾ -> à¦‰à¦œà§à¦œà§à¦¬à¦² à¦°à¦™
      p=$(( h - 1 ))
      if (( p >= 1 && p <= LINES_N )); then
        ch=${chars:RANDOM%nch:1}
        buf+="${ESC}[${p};${x}H${R}${ch}"
      fi
      # à¦®à¦¾à¦à¦–à¦¾à¦¨ -> à¦—à¦¾à¦¢à¦¼ (à¦«à§‡à¦¡)
      m=$(( h - len[c] / 2 ))
      if (( m >= 1 && m <= LINES_N )); then
        ch2=${chars:RANDOM%nch:1}
        buf+="${ESC}[${m};${x}H${D}${ch2}"
      fi
      # à¦²à§‡à¦œà§‡à¦° à¦¶à§‡à¦· -> à¦®à§à¦›à§‡ à¦«à§‡à¦²à§‹ (à¦à¦Ÿà¦¾à¦‡ à¦†à¦—à§‡à¦° à¦¬à¦¾à¦— à¦ à¦¿à¦• à¦•à¦°à§‡)
      t=$(( h - len[c] ))
      if (( t >= 1 && t <= LINES_N )); then
        buf+="${ESC}[${t};${x}H "
      fi
      # à¦ªà§à¦°à§‹ à¦•à¦²à¦¾à¦® à¦¨à¦¿à¦šà§‡ à¦šà¦²à§‡ à¦—à§‡à¦²à§‡: à¦¨à¦¤à§à¦¨ à¦•à¦°à§‡ à¦¶à§à¦°à§ à¦¬à¦¾ à¦¬à¦¨à§à¦§
      if (( t > LINES_N )); then
        if (( spawning )); then
          head[c]=$(( -(RANDOM % LINES_N) ))
          len[c]=$(( 5 + RANDOM % 10 ))
          spd[c]=$(( 1 + RANDOM % 2 ))
          (( RANDOM % 5 == 0 )) && wh[c]=1 || wh[c]=0
        else
          active[c]=0
        fi
      fi
    done

    printf '%s' "$buf"
    (( alive )) || break
    frame=$((frame + 1))
    (( frame >= max_frames )) && break
    sleep 0.04
  done
  printf '%s' "$N"
  clear
}

# ---------- 2) à¦¬à§à¦Ÿ à¦Ÿà¦¾à¦¸à§à¦• (à¦Ÿà¦¾à¦‡à¦ªà¦¿à¦‚ à¦‡à¦«à§‡à¦•à§à¦Ÿà§‡) ----------
task() { type_text "[ OK ] $1" "$R"; }

boot_messages() {
  type_text "[!] RESTRICTED ACCESS >> ${NAME} TERMINAL" "$R"
  task "Initializing ${NAME} core" 10
  task "Establishing encrypted tunnel" 12
  task "Bypassing security layers" 14
  task "Loading kernel modules" 9
  type_text "[#] ROOT ACCESS : GRANTED" "$G"
  echo
}

# ---------- 3) à¦¬à¦¡à¦¼ à¦²à§‹à¦—à§‹ + à¦—à§à¦²à¦¿à¦š ----------
logo() {
  local txt n k col off l
  if command -v figlet >/dev/null 2>&1; then
    txt=$(figlet -f "$FIGFONT" -w $((COLS - 3)) "$NAME" 2>/dev/null || figlet "$NAME")
  else
    local line; line=$(printf 'â•%.0s' $(seq 1 $((${#NAME} + 4))))
    txt=$(printf 'â•”%sâ•—\nâ•‘  %s  â•‘\nâ•š%sâ•' "$line" "$NAME" "$line")
  fi
  n=$(printf '%s\n' "$txt" | wc -l)

  # à¦ªà§à¦°à¦¥à¦®à¦¬à¦¾à¦° à¦†à¦à¦•à¦¾
  while IFS= read -r l; do printf '%s%s%s\n' "$R" "$l" "$N"; done <<<"$txt"

  # à¦—à§à¦²à¦¿à¦š: à¦°à¦™ à¦¬à¦¦à¦²à¦¾à¦¯à¦¼ à¦“ à¦à¦•à¦Ÿà§ à¦¡à¦¾à¦¨à§‡-à¦¬à¦¾à¦®à§‡ à¦•à¦¾à¦à¦ªà§‡
  for k in 1 2 3 4 5 6; do
    printf '%s[%dA' "$ESC" "$n"
    case $((k % 3)) in 0) col=$W ;; 1) col=$D ;; *) col=$R ;; esac
    off=$(printf '%*s' $((RANDOM % 3)) '')
    while IFS= read -r l; do printf '%s%s%s%s[K\n' "$col" "$off" "$l" "$ESC"; done <<<"$txt"
    sleep 0.07
  done
  # à¦¶à§‡à¦·à§‡ à¦¸à§à¦¥à¦¿à¦°
  printf '%s[%dA' "$ESC" "$n"
  while IFS= read -r l; do printf '%s%s%s%s[K\n' "$R" "$l" "$N" "$ESC"; done <<<"$txt"

  printf '%s   [ SYSTEM SECURED BY %s ]%s\n\n' "$R" "$NAME" "$N"
}

# ---------- 4) Progress bar ----------
progress() {
  local width=$((COLS - 22)); (( width > 30 )) && width=30; (( width < 10 )) && width=10
  local i j f e
  for ((i=0; i<=width; i++)); do
    f=""; e=""
    for ((j=0; j<i; j++)); do f+="â–°"; done
    for ((j=i; j<width; j++)); do e+="â–±"; done
    printf '\r%s> Decrypting: [%s%s%s%s%s] %3d%%%s' \
      "$G" "$G" "$f" "${ESC}[0;32m" "$e" "$G" "$((i * 100 / width))" "$N"
    sleep 0.0$((2 + RANDOM % 6))
  done
  printf '\n\n'
}

# ---------- 5) Info box ----------
collect_info() {
  I_MODEL=$(getprop ro.product.model 2>/dev/null); I_MODEL=${I_MODEL:-$(uname -m)}
  I_KERNEL=$(uname -r | cut -d- -f1)
  I_NETC="$G"
  if ping -c1 -W1 8.8.8.8 >/dev/null 2>&1; then I_NET="ONLINE"; else I_NET="OFFLINE"; I_NETC="$R"; fi
}

info_row() {
  type_seg "$R" "â”‚ $(printf '%-9s' "$1"): "
  type_seg "${3:-$W}" "$2"
  printf '%s\n' "$N"
}

# à¦¬à¦•à§à¦¸ + à¦¶à§‡à¦· à¦²à¦¾à¦‡à¦¨ à¦†à¦à¦•à§‡ (SPEED=0 à¦¹à¦²à§‡ à¦à¦• à¦à¦Ÿà¦•à¦¾à¦¯à¦¼)
draw_box() {
  type_text "â”Œâ”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€" "$R"
  info_row "STATUS"   "COMPROMISED"
  info_row "OPERATOR" "$OPERATOR"
  info_row "ACCESS"   "ROOT / ADMIN" "$G"
  info_row "DEVICE"   "$I_MODEL"
  info_row "KERNEL"   "kernel-$I_KERNEL"
  info_row "NETWORK"  "$I_NET" "$I_NETC"
  info_row "TIME"     "$(date +%H:%M:%S)"
  info_row "DATE"     "$(date +%d-%m-%Y)"
  type_text "â””â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€â”€" "$R"
  echo
  type_text "Hack the system rule the game" "$G"
  echo
}

# ---------- 6) à¦…à§à¦¯à¦¾à¦¨à¦¿à¦®à§‡à¦¶à¦¨ à¦¶à§‡à¦·à§‡: à¦¸à§à¦•à§à¦°à¦¿à¦¨ à¦®à§à¦›à§‡ à¦¶à§à¦§à§ à¦¬à¦•à§à¦¸ + à¦²à¦¾à¦‡à¦¨ à¦°à¦¾à¦–à§‡ ----------
final_screen() {
  sleep 0.8
  clear
  local SPEED=0
  draw_box
}

# ---------- Install / Uninstall ----------
install_hook() {
  local rc="$HOME/.bashrc" me UN
  UN="${NAME// /_}"
  me=$(readlink -f "$0")
  # à¦†à¦—à§‡ à¦‡à¦¨à¦¸à§à¦Ÿà¦² à¦¥à¦¾à¦•à¦²à§‡ à¦ªà§à¦°à¦¨à§‹à¦Ÿà¦¾ à¦¸à¦°à¦¿à¦¯à¦¼à§‡ à¦¨à¦¤à§à¦¨ à¦•à¦°à§‡ à¦¬à¦¸à¦¾à¦¯à¦¼ (à¦†à¦ªà¦¡à§‡à¦Ÿà§‡à¦° à¦œà¦¨à§à¦¯)
  if grep -q '# >>> termux-banner >>>' "$rc" 2>/dev/null; then
    sed -i '/# >>> termux-banner >>>/,/# <<< termux-banner <<</d' "$rc"
  fi
  cat >> "$rc" <<EOF
# >>> termux-banner >>>
[ -z "\$BANNER_SHOWN" ] && export BANNER_SHOWN=1 && bash "$me"
PS1='\[\e[1;${C}m\]â”Œâ”€â”€ <<${UN}>>\nâ””â”€>> \[\e[0m\]'
# <<< termux-banner <<<
EOF
  echo "à¦‡à¦¨à¦¸à§à¦Ÿà¦² à¦¹à¦¯à¦¼à§‡à¦›à§‡à¥¤ Termux à¦¬à¦¨à§à¦§ à¦•à¦°à§‡ à¦†à¦¬à¦¾à¦° à¦–à§à¦²à§à¦¨à¥¤"
}

uninstall_hook() {
  sed -i '/# >>> termux-banner >>>/,/# <<< termux-banner <<</d' "$HOME/.bashrc"
  echo "à¦¸à¦°à¦¿à¦¯à¦¼à§‡ à¦«à§‡à¦²à¦¾ à¦¹à¦¯à¦¼à§‡à¦›à§‡à¥¤"
}

main() {
  trap cleanup EXIT INT TERM
  hide_cursor
  matrix_rain
  boot_messages
  logo
  progress
  collect_info
  draw_box
  final_screen
  show_cursor
}

# à¦¸à§à¦•à§à¦°à¦¿à¦ªà§à¦Ÿ à¦¸à¦°à¦¾à¦¸à¦°à¦¿ à¦šà¦¾à¦²à¦¾à¦²à§‡à¦‡ à¦¶à§à¦§à§ main à¦šà¦²à¦¬à§‡ (source à¦•à¦°à¦²à§‡ à¦¨à¦¯à¦¼)
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  case "$1" in
    --install)   install_hook ;;
    --uninstall) uninstall_hook ;;
    *)           main ;;
  esac
fi
