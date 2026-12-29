#!/usr/bin/env bash
# crack_live.sh  —  Live password-crack demo for MT220 PBL (Group #02)
# Runs on the SSH box that has the RTX 5090 + hashcat.
# A volunteer types a FAKE password (hidden). We hash it, then hashcat
# brute-forces the hash on the GPU and reveals it + the real wall-clock time.
#
# SAFETY / DEMO RULES (enforced below):
#   - Only a made-up password, invented on the spot. Never a real one.
#   - Allowed: lowercase letters a-z and digits 0-9 only.
#   - Max length 8  (so it actually cracks in front of the class).
#
# One-time setup on the box:
#   sudo apt install hashcat        # or your distro's package
#   hashcat -b -m 0                 # benchmark MD5 -> note the GH/s for your slide
#
# Usage:
#   chmod +x crack_live.sh
#   ./crack_live.sh

set -u
HASHMODE=0            # 0 = MD5 (fast, good for a live demo)
MAXLEN=8
CHARSET='?l?d'       # lowercase + digits
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

command -v hashcat >/dev/null || { echo "hashcat not found. Install it first."; exit 1; }
command -v md5sum  >/dev/null || { echo "md5sum not found."; exit 1; }

echo "=============================================="
echo "   MT220 PBL  ·  Live Password Crack (5090)"
echo "=============================================="
echo "Rules: FAKE password only · a-z and 0-9 · max $MAXLEN chars"
echo
# -s hides what they type, so you never see it
read -s -p "Volunteer, type a FAKE password, then Enter: " PW
echo

# validate
if [[ -z "$PW" ]]; then echo "Empty. Aborting."; exit 1; fi
if (( ${#PW} > MAXLEN )); then echo "Too long (${#PW}). Keep it <= $MAXLEN for the live demo."; exit 1; fi
if [[ ! "$PW" =~ ^[a-z0-9]+$ ]]; then echo "Only lowercase a-z and digits 0-9 for this demo."; exit 1; fi

LEN=${#PW}
HASH="$(printf '%s' "$PW" | md5sum | cut -d' ' -f1)"
echo "$HASH" > "$WORK/hash.txt"

echo
echo "Length entered : $LEN character(s)"
echo "MD5 hash       : $HASH   <-- this is all the computer starts with"
echo "Charset        : lowercase + digits (36 symbols)"
echo "Model predicts : 36^$LEN / 9.62e10 = $(python3 -c "print(f'{36**$LEN/9.62e10:.4g} s')" 2>/dev/null || echo '(see demo page)')"
echo
echo "Starting GPU brute force on the 5090..."
echo "----------------------------------------------"

START=$(date +%s.%N)
hashcat -m "$HASHMODE" -a 3 -1 "$CHARSET" \
        --increment --increment-min 1 --increment-max "$MAXLEN" \
        "$WORK/hash.txt" '?1?1?1?1?1?1?1?1' \
        --potfile-disable --quiet \
        --outfile "$WORK/out.txt" --outfile-format 2
END=$(date +%s.%N)

echo "----------------------------------------------"
if [[ -s "$WORK/out.txt" ]]; then
  FOUND="$(cut -d: -f1 "$WORK/out.txt" | head -1)"
  SECS=$(python3 -c "print(f'{$END-$START:.3f}')" 2>/dev/null || awk "BEGIN{print $END-$START}")
  echo "   CRACKED:  $FOUND"
  echo "   REAL TIME ON THE 5090:  ${SECS} seconds"
  echo
  echo "   Compare this to the model prediction above — same ballpark = our"
  echo "   regression's hidden formula was right."
else
  echo "   Not found within length $MAXLEN. (Did they follow the a-z/0-9 rule?)"
fi
echo "=============================================="
