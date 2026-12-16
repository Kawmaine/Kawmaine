#!/usr/bin/env bash
# Read-only snapshot of the home PC. Does not print secrets.
set -u

have() { command -v "$1" >/dev/null 2>&1; }

echo "os=$(uname -s) $(uname -r)"
echo "hostname=$(hostname)"
echo "user=$(id -un)"

if have nvidia-smi; then
  nvidia-smi --query-gpu=name,memory.total,driver_version --format=csv,noheader || true
else
  echo "gpu=nvidia-smi not found"
fi

for tool in cursor-agent agent agy ollama ffmpeg python3; do
  if have "$tool"; then
    echo "tool $tool=yes path=$(command -v "$tool")"
  else
    echo "tool $tool=no"
  fi
done

if have cursor-agent; then
  cursor-agent --version 2>/dev/null || true
  cursor-agent status 2>/dev/null || true
fi

if have agy; then
  agy --version 2>/dev/null || true
fi

for path in \
  "$HOME/.gemini" \
  "$HOME/.antigravity" \
  "$HOME/Library/Application Support/Antigravity" \
  "$HOME/.config/Antigravity" \
  "$HOME/ComfyUI" \
  "$HOME/comfyui" \
  "/opt/ComfyUI"
do
  if [ -e "$path" ]; then
    echo "path present $path"
  fi
done

if have ollama; then
  ollama list 2>/dev/null || true
fi

for mount in /mnt/g /media/g /g; do
  if [ -d "$mount" ]; then
    echo "g_drive=present path=$mount"
    find "$mount" -mindepth 1 -maxdepth 1 -printf 'g_drive %y %f\n' 2>/dev/null | head -n 80
  fi
done

if pgrep -f "cursor-agent worker start" >/dev/null 2>&1 || pgrep -f "agent worker start" >/dev/null 2>&1; then
  echo "worker_process=running"
else
  echo "worker_process=not-running"
fi
