#!/usr/bin/env bash
# crack_remote.sh — runs ON the RTX 5090 box. Driven by the laptop bridge (server.py) over SSH.
# Emits a simple line protocol on stdout:
#   META {"length":N,"charset":C,"combos":X,"hashmode":M}
#   <hashcat --status-json objects, one per line>        (speed/progress)
#   DONE {"plain":"...","seconds":S,"found":true|false}
#
# Usage (the bridge calls one of these):
#   crack_remote.sh pw   <<< "secretpw"        # crack a given fake password (hidden)
#   crack_remote.sh len 6                      # make a random length-6 target, then crack it
#
# Env knobs:
#   HASHMODE  hashcat -m value (0=MD5 fast, 1400=SHA256 slower -> better staircase). Default 1400.
#   MAXLEN    refuse longer (keeps the live crack finite). Default 8.
#   CSET      hashcat custom charset for -1. Default '?l?d' (lowercase + digits, 36 symbols).

set -u
HASHMODE="${HASHMODE:-1400}"
MAXLEN="${MAXLEN:-8}"
CSET="${CSET:-?l?d}"
MODE="${1:-pw}"
WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT

HC="${HASHCAT:-$HOME/hashcat/hashcat}"
[ -x "$HC" ] || HC="$(command -v hashcat 2>/dev/null || true)"
[ -n "$HC" ] && [ -x "$HC" ] || { echo 'DONE {"found":false,"error":"hashcat not found"}'; exit 1; }

# pick a hashing helper for the chosen mode
hash_of(){ # $1 = plaintext
  case "$HASHMODE" in
    0)    printf '%s' "$1" | md5sum  | cut -d' ' -f1 ;;
    100)  printf '%s' "$1" | sha1sum | cut -d' ' -f1 ;;
    1400) printf '%s' "$1" | sha256sum | cut -d' ' -f1 ;;
    *)    printf '%s' "$1" | sha256sum | cut -d' ' -f1 ;;
  esac
}

if [ "$MODE" = "len" ]; then
  N="${2:?need length}"
  [ "$N" -le "$MAXLEN" ] || { echo "DONE {\"found\":false,\"error\":\"length>$MAXLEN\"}"; exit 1; }
  PW="$(tr -dc 'a-z0-9' </dev/urandom | head -c "$N")"
else
  read -r PW
  PW="${PW%$'\r'}"; PW="${PW#"${PW%%[![:space:]]*}"}"; PW="${PW%"${PW##*[![:space:]]}"}"
  [ -n "$PW" ] || { echo 'DONE {"found":false,"error":"empty"}'; exit 1; }
  [ "${#PW}" -le "$MAXLEN" ] || { echo "DONE {\"found\":false,\"error\":\"too long\"}"; exit 1; }
  case "$PW" in *[!a-z0-9]*) echo 'DONE {"found":false,"error":"use a-z 0-9 only"}'; exit 1;; esac
fi

LEN=${#PW}
# charset size implied by CSET (?l=26 ?u=26 ?d=10)
C=0; case "$CSET" in *'?l'*) C=$((C+26));; esac; case "$CSET" in *'?u'*) C=$((C+26));; esac
case "$CSET" in *'?d'*) C=$((C+10));; esac; [ "$C" -gt 0 ] || C=36
COMBOS="$(python3 -c "print($C**$LEN)" 2>/dev/null || echo 0)"
H="$(hash_of "$PW")"; echo "$H" > "$WORK/h.txt"

echo "META {\"length\":$LEN,\"charset\":$C,\"combos\":$COMBOS,\"hashmode\":$HASHMODE,\"hash\":\"$H\"}"

MASK="$(printf '?1%.0s' $(seq 1 "$LEN"))"
START=$(date +%s.%N)
"$HC" -m "$HASHMODE" -a 3 -1 "$CSET" -O \
        "$WORK/h.txt" "$MASK" \
        --potfile-disable --status --status-json --status-timer 1 \
        -o "$WORK/out.txt" --outfile-format 2 --quiet 2>/dev/null
END=$(date +%s.%N)
SECS="$(python3 -c "print(f'{$END-$START:.3f}')" 2>/dev/null || echo 0)"

if [ -s "$WORK/out.txt" ]; then
  PLAIN="$(cut -d: -f1 "$WORK/out.txt" | head -1)"
  echo "DONE {\"plain\":\"$PLAIN\",\"seconds\":$SECS,\"found\":true}"
else
  echo "DONE {\"found\":false,\"seconds\":$SECS}"
fi
