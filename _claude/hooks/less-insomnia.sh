#!/bin/bash

SCRIPT_DIR=`dirname $0` && SCRIPT_DIR=$(cd "$SCRIPT_DIR"; pwd) && echo "[DEBUG] $(date +'%F %T') $SCRIPT_DIR"

TMPBASE=${1:-${TMPDIR:-/tmp}}
LOCK_DIR="$TMPBASE/code_caffeinate"
SESS_DIR="$LOCK_DIR/sessions" && mkdir -p "$SESS_DIR"
PID_FILE="$LOCK_DIR/pid" && touch "$SESS_DIR/$PPID"

[ ! -d "$SESS_DIR" ] && exit 0

#echo "[DEBUG] $(date +'%F %T') cleanup_marker"
rm -f "$SESS_DIR/$PPID"

#echo "[DEBUG] $(date +'%F %T') cleanup_stale"
for f in "$SESS_DIR"/*; do
    [ -f "$f" ] || continue
    sid=$(basename "$f")
    if ! ps -p "$sid" > /dev/null 2>&1; then
        rm -f "$f"
    fi
done

#echo "[DEBUG] $(date +'%F %T') cleanup_remaining_0"
remaining=$(find "$SESS_DIR" -type f 2>/dev/null | wc -l | tr -d ' ')

if [ "$remaining" -eq 0 ]; then
    if [ -f "$PID_FILE" ]; then
        pid=$(cat "$PID_FILE")
        if ps -p "$pid" -o args= 2>/dev/null | grep -q '^caffeinate'; then
            kill "$pid" 2>/dev/null
        fi
    fi
    rm -rf "$LOCK_DIR"
fi
