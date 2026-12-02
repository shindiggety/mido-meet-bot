#!/bin/bash
# Start/Stop Hark Remote Control Service

HARK="/Users/eric/Projects/mido-meet-bot/hark/.build/release/hark"
PIDFILE="/Users/eric/Projects/mido-meet-bot/config/hark-remote.pid"
LOGFILE="/Users/eric/Projects/mido-meet-bot/output/hark-remote.log"

case "$1" in
  start)
    if [ -f "$PIDFILE" ] && kill -0 $(cat "$PIDFILE") 2>/dev/null; then
      echo "Hark remote control already running (PID $(cat $PIDFILE))"
      exit 0
    fi
    
    echo "Starting Hark remote control on port 8473..."
    nohup "$HARK" --remote-control 8473 > "$LOGFILE" 2>&1 &
    echo $! > "$PIDFILE"
    echo "✓ Hark remote control started (PID $(cat $PIDFILE))"
    echo "  Start: curl -X POST http://localhost:8473/start -H 'Content-Type: application/json' -d '{\"system\":true,\"mix\":true,\"speakers\":true,\"diarize-engine\":\"offline\",\"model\":\"large-v3\"}'"
    echo "  Stop:  curl -X POST http://localhost:8473/stop"
    ;;
    
  stop)
    if [ -f "$PIDFILE" ]; then
      PID=$(cat "$PIDFILE")
      if kill -0 "$PID" 2>/dev/null; then
        echo "Stopping Hark remote control (PID $PID)..."
        kill "$PID"
        rm "$PIDFILE"
        echo "✓ Stopped"
      else
        echo "Process not running, removing stale PID file"
        rm "$PIDFILE"
      fi
    else
      echo "Hark remote control not running (no PID file)"
    fi
    ;;
    
  restart)
    $0 stop
    sleep 1
    $0 start
    ;;
    
  status)
    if [ -f "$PIDFILE" ] && kill -0 $(cat "$PIDFILE") 2>/dev/null; then
      echo "✓ Hark remote control is running (PID $(cat $PIDFILE))"
      echo "  Port: 8473"
      echo "  Log:  $LOGFILE"
    else
      echo "✗ Hark remote control is NOT running"
      echo "  Run: $0 start"
    fi
    ;;
    
  *)
    echo "Usage: $0 {start|stop|restart|status}"
    exit 1
    ;;
esac
