DEBOUNCE_SECS=20
RECHECK_SECS=5
RECHECKS=3

external_monitor_connected() {
  for f in /sys/class/drm/*/status; do
    conn=$(basename "$(dirname "$f")")
    case "$conn" in
      *eDP*) continue ;;
    esac
    [ "$(cat "$f" 2>/dev/null)" = "connected" ] && return 0
  done
  return 1
}

lid_closed() {
  busctl get-property org.freedesktop.login1 /org/freedesktop/login1 \
    org.freedesktop.login1.Manager LidClosed 2>/dev/null | grep -q 'true'
}

was_closed=0
while true; do
  if lid_closed; then
    if [ "$was_closed" = 0 ]; then
      was_closed=1
      sleep "$DEBOUNCE_SECS"
      if lid_closed; then
        undocked=1
        for _ in $(seq "$RECHECKS"); do
          if external_monitor_connected; then
            undocked=0
            break
          fi
          sleep "$RECHECK_SECS"
        done
        if [ "$undocked" = 1 ] && lid_closed; then
          systemctl suspend
        fi
      fi
    fi
  else
    was_closed=0
  fi
  sleep 5
done
