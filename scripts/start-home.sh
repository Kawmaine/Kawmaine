#!/usr/bin/env bash
# Connect this PC to the Grok Build chat as home-box.
set -euo pipefail

REPO_URL="https://github.com/Kawmaine/Kawmaine.git"
REPO_DIR="${HOME_BOX_DIR:-$HOME/Kawmaine}"
WORKER_NAME="home-box"
LOG_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/home-box"
AUTOSTART=0

if [ "${1:-}" = "--autostart" ]; then
  AUTOSTART=1
fi

export PATH="$HOME/.local/bin:$PATH"

need() {
  command -v "$1" >/dev/null 2>&1 || {
    echo "Missing $1. Install it, then run this script again."
    exit 1
  }
}

need git
need curl

if ! command -v cursor-agent >/dev/null 2>&1; then
  echo "Installing the Grok Build CLI."
  curl https://cursor.com/install -fsS | bash
  export PATH="$HOME/.local/bin:$PATH"
fi

if ! command -v cursor-agent >/dev/null 2>&1; then
  echo "cursor-agent is still not on PATH. Open a new terminal and run this script again."
  exit 1
fi

if [ ! -d "$REPO_DIR/.git" ]; then
  echo "Cloning $REPO_URL to $REPO_DIR"
  git clone "$REPO_URL" "$REPO_DIR"
else
  git -C "$REPO_DIR" fetch origin
fi

status_text="$(cursor-agent status 2>&1 || true)"
if printf '%s\n' "$status_text" | grep -qiE 'not logged|not signed|logged out|unauthenticated|login required'; then
  signed_in=0
elif printf '%s\n' "$status_text" | grep -qiE 'logged in|signed in|@'; then
  signed_in=1
else
  signed_in=0
fi
if [ "$signed_in" -eq 0 ]; then
  echo "Sign in with the same account as the Grok Build chat."
  cursor-agent login
fi

mkdir -p "$LOG_DIR"

worker_args=(worker --name "$WORKER_NAME" --worker-dir "$REPO_DIR" --idle-release-timeout 0)
if [ -n "${DISPLAY:-}${WAYLAND_DISPLAY:-}" ]; then
  worker_args=(worker --computer-use --name "$WORKER_NAME" --worker-dir "$REPO_DIR" --idle-release-timeout 0)
fi

if pgrep -f "cursor-agent worker .*start|agent worker .*start" >/dev/null 2>&1; then
  echo "home-box worker is already running."
else
  echo "Starting home-box. Leave this PC signed in."
  nohup cursor-agent "${worker_args[@]}" start >>"$LOG_DIR/worker.log" 2>&1 &
  echo $! >"$LOG_DIR/worker.pid"
  sleep 2
  if ! kill -0 "$(cat "$LOG_DIR/worker.pid")" 2>/dev/null; then
    echo "Worker exited. Last log lines:"
    tail -n 40 "$LOG_DIR/worker.log" || true
    exit 1
  fi
fi

if [ "$AUTOSTART" -eq 1 ]; then
  unit_dir="$HOME/.config/systemd/user"
  mkdir -p "$unit_dir"
  cat >"$unit_dir/home-box.service" <<EOF
[Unit]
Description=Grok Build home-box worker
After=network-online.target

[Service]
Type=simple
WorkingDirectory=$REPO_DIR
Environment=PATH=$HOME/.local/bin:/usr/local/bin:/usr/bin
ExecStart=$(command -v cursor-agent) ${worker_args[*]} start
Restart=on-failure
RestartSec=5

[Install]
WantedBy=default.target
EOF
  systemctl --user daemon-reload
  systemctl --user enable --now home-box.service
  echo "Autostart enabled for this user."
fi

echo
echo "home-box is starting."
echo "Go back to the Grok Build chat and say: start"
echo "Log: $LOG_DIR/worker.log"
