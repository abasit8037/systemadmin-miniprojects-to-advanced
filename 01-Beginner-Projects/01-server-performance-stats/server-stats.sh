#!/usr/bin/env bash
#
# server-stats.sh - basic server performance statistics for any Linux server.
#
# Reports:
#   * Total CPU usage
#   * Memory usage (used vs free, with percentages)
#   * Disk usage (used vs free, with percentages)
#   * Top 5 processes by CPU usage
#   * Top 5 processes by memory usage
#   * Extras: OS version, kernel, uptime, load average,
#             logged-in users, failed login attempts
#
# Usage: ./server-stats.sh [-h|--help] [--no-color]
#
# Needs only bash, awk, ps, df and /proc. Run as root (sudo) to see
# failed login attempts on most systems.

set -u
export LC_ALL=C

# ---------- options ----------
USE_COLOR=1
for arg in "$@"; do
  case "$arg" in
    -h|--help)
      sed -n '2,17p' "$0" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    --no-color) USE_COLOR=0 ;;
    *) echo "Unknown option: $arg (try --help)" >&2; exit 1 ;;
  esac
done

if [ "$(uname -s)" != "Linux" ]; then
  echo "This script supports Linux only." >&2
  exit 1
fi

# colors only when writing to a terminal
if [ "$USE_COLOR" -eq 1 ] && [ -t 1 ]; then
  BOLD=$'\033[1m'; CYAN=$'\033[36m'; DIM=$'\033[2m'; RESET=$'\033[0m'
else
  BOLD=""; CYAN=""; DIM=""; RESET=""
fi

section() { printf '\n%s== %s ==%s\n' "${BOLD}${CYAN}" "$1" "$RESET"; }

# bytes -> human readable (KiB/MiB/GiB/TiB)
human() {
  awk -v b="$1" 'BEGIN {
    split("B KiB MiB GiB TiB PiB", u, " ")
    i = 1
    while (b >= 1024 && i < 6) { b /= 1024; i++ }
    if (i == 1) printf "%d %s", b, u[i]; else printf "%.1f %s", b, u[i]
  }'
}

# ---------- header ----------
printf '%sServer Performance Stats%s\n' "$BOLD" "$RESET"
printf '%sHost: %s | Generated: %s%s\n' "$DIM" "$(hostname 2>/dev/null || echo unknown)" "$(date '+%Y-%m-%d %H:%M:%S %Z')" "$RESET"

# ---------- system info (stretch) ----------
section "System"
os_name="unknown"
if [ -r /etc/os-release ]; then
  os_name=$(. /etc/os-release && echo "${PRETTY_NAME:-${NAME:-unknown}}")
fi
echo "OS version : $os_name"
echo "Kernel     : $(uname -sr) ($(uname -m))"

if uptime -p >/dev/null 2>&1; then
  up=$(uptime -p)
else
  up=$(awk '{ s=int($1); printf "up %dd %dh %dm", s/86400, (s%86400)/3600, (s%3600)/60 }' /proc/uptime)
fi
echo "Uptime     : ${up#up }"

cores=$(nproc 2>/dev/null || grep -c '^processor' /proc/cpuinfo)
if [ -r /proc/loadavg ]; then
  read -r l1 l5 l15 _ < /proc/loadavg
  echo "Load avg   : $l1 (1m), $l5 (5m), $l15 (15m) on $cores core(s)"
fi

# ---------- total CPU usage ----------
# Sample /proc/stat twice, one second apart, and compare busy vs idle time.
section "CPU"
read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < /proc/stat
sleep 1
read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < /proc/stat
idle1=$((i1 + w1)); idle2=$((i2 + w2))
total1=$((u1 + n1 + s1 + i1 + w1 + q1 + sq1 + st1))
total2=$((u2 + n2 + s2 + i2 + w2 + q2 + sq2 + st2))
awk -v dt=$((total2 - total1)) -v di=$((idle2 - idle1)) 'BEGIN {
  if (dt <= 0) { print "Total CPU usage : n/a"; exit }
  used = (dt - di) * 100 / dt
  printf "Total CPU usage : %.1f%% used, %.1f%% idle (1s sample)\n", used, 100 - used
}'

# ---------- memory ----------
# "Free" means available memory (free + reclaimable cache), which is what
# applications can actually use.
section "Memory"
awk '
  function hum(kb,   b, i, u) {
    b = kb * 1024; split("B KiB MiB GiB TiB", u, " "); i = 1
    while (b >= 1024 && i < 5) { b /= 1024; i++ }
    return sprintf("%.1f %s", b, u[i])
  }
  /^MemTotal:/     { total = $2 }
  /^MemAvailable:/ { avail = $2; have_avail = 1 }
  /^MemFree:/      { free = $2 }
  /^Buffers:/      { buf = $2 }
  /^Cached:/       { cache = $2 }
  /^SwapTotal:/    { st = $2 }
  /^SwapFree:/     { sf = $2 }
  END {
    if (!have_avail) avail = free + buf + cache
    if (total <= 0) { print "Memory stats unavailable"; exit }
    used = total - avail
    printf "Total : %s\n", hum(total)
    printf "Used  : %s (%.1f%%)\n", hum(used), used * 100 / total
    printf "Free  : %s (%.1f%%)\n", hum(avail), avail * 100 / total
    if (st > 0) printf "Swap  : %s used of %s (%.1f%%)\n", hum(st - sf), hum(st), (st - sf) * 100 / st
  }' /proc/meminfo

# ---------- disk ----------
# Total across local filesystems; falls back to "/" (e.g. inside containers).
section "Disk"
disk_line=$(df -P -B1 --total \
  -x tmpfs -x devtmpfs -x squashfs -x overlay -x efivarfs -x iso9660 2>/dev/null \
  | awk '/^total/ { print $3, $4 }')
if [ -z "$disk_line" ]; then
  disk_line=$(df -P -B1 / 2>/dev/null | awk 'NR == 2 { print $3, $4 }')
fi

if [ -n "$disk_line" ]; then
  read -r d_used d_avail <<< "$disk_line"
  d_total=$((d_used + d_avail))
  if [ "$d_total" -gt 0 ]; then
    d_upct=$(awk -v u="$d_used" -v t="$d_total" 'BEGIN { printf "%.1f", u * 100 / t }')
    d_fpct=$(awk -v a="$d_avail" -v t="$d_total" 'BEGIN { printf "%.1f", a * 100 / t }')
    echo "Total : $(human "$d_total")"
    echo "Used  : $(human "$d_used") (${d_upct}%)"
    echo "Free  : $(human "$d_avail") (${d_fpct}%)"
  else
    echo "Disk stats unavailable"
  fi
else
  echo "Disk stats unavailable"
fi

# ---------- top processes ----------
# Note: ps reports %CPU as CPU time over the process's lifetime, not a
# live reading. Good for spotting heavy processes, not instant spikes.
top_procs() {
  # $1 = sort key (%cpu or %mem)
  ps -eo pid,user:12,%cpu,%mem,comm --sort=-"$1" 2>/dev/null | head -n 6
}

section "Top 5 processes by CPU usage"
top_procs %cpu

section "Top 5 processes by memory usage"
top_procs %mem

# ---------- logged-in users (stretch) ----------
section "Logged-in users"
if command -v who >/dev/null 2>&1; then
  n_users=$(who | wc -l)
  echo "Sessions: $n_users"
  if [ "$n_users" -gt 0 ]; then
    who | awk '{ printf "  %-12s %-8s %s %s\n", $1, $2, $3, $4 }'
  fi
else
  echo "'who' not available"
fi

# ---------- failed login attempts (stretch) ----------
section "Failed login attempts"
failed=""
source_name=""
if [ -r /var/log/btmp ] && command -v lastb >/dev/null 2>&1; then
  failed=$(lastb 2>/dev/null | grep -c -v -e '^$' -e '^btmp begins')
  source_name="btmp"
elif [ -r /var/log/auth.log ]; then
  failed=$(grep -c "Failed password" /var/log/auth.log 2>/dev/null)
  source_name="/var/log/auth.log"
elif [ -r /var/log/secure ]; then
  failed=$(grep -c "Failed password" /var/log/secure 2>/dev/null)
  source_name="/var/log/secure"
fi

if [ -n "$failed" ]; then
  echo "Failed attempts: $failed (from $source_name)"
else
  echo "Not available (log not readable; try running with sudo)"
fi

echo
