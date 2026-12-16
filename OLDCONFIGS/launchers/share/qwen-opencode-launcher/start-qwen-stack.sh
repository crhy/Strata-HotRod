#!/usr/bin/env bash
set -u

# Qwen3.8 Flash Next + OpenCode launcher for Spaced Linux (Devuan-based, no systemd)
# Safe profile based on the working configuration we established:
#   - Qwen3.8-Flash-Next Q2_0
#   - 12,288 token context
#   - 36 CPU MoE layers
#   - Q8_0 KV cache
#   - lazy SSD-backed loading
#   - smaller prompt/micro batches for desktop stability

MODEL_DIR="/media/rhy/data/Models/Qwen38-Flash-Next"
MODEL_REL="Q2_0/Qwen3.8-Flash-Next-GSQ-RCO-Q2_0-00001-of-00002.gguf"
MODEL="$MODEL_DIR/$MODEL_REL"
LLAMA_SERVER="$HOME/llama.cpp/build/bin/llama-server"
OPENCODE_DIR="$HOME/voxa"
HOST="127.0.0.1"
PORT="8080"

# ---- helpers -----------------------------------------------------------------
msg() {
  printf '%s\n' "$*"
}

have() {
  command -v "$1" >/dev/null 2>&1
}

pick_terminal() {
  if have mate-terminal; then
    TERMINAL_KIND="mate"
  elif have xfce4-terminal; then
    TERMINAL_KIND="xfce"
  elif have gnome-terminal; then
    TERMINAL_KIND="gnome"
  elif have xterm; then
    TERMINAL_KIND="xterm"
  else
    TERMINAL_KIND=""
  fi
}

open_term() {
  local title="$1"
  local cmd="$2"

  case "$TERMINAL_KIND" in
    mate)
      mate-terminal --title="$title" -- bash -lc "$cmd; printf '\n'; echo 'Press Enter to close...'; read -r" &
      ;;
    xfce)
      xfce4-terminal --title="$title" --command="bash -lc '$cmd; printf \\\"\\n\\\"; echo \\\"Press Enter to close...\\\"; read -r'" &
      ;;
    gnome)
      gnome-terminal --title="$title" -- bash -lc "$cmd; printf '\n'; echo 'Press Enter to close...'; read -r" &
      ;;
    xterm)
      xterm -T "$title" -e bash -lc "$cmd; printf '\n'; echo 'Press Enter to close...'; read -r" &
      ;;
    *)
      msg "No supported terminal emulator found. Install mate-terminal or edit this script."
      exit 1
      ;;
  esac
}

# ---- preflight ---------------------------------------------------------------
pick_terminal

if [ ! -d "/media/rhy/data" ]; then
  msg "Data drive mount point is missing: /media/rhy/data"
  msg "Make sure the data SSD is mounted, then try again."
  exit 1
fi

if [ ! -f "$MODEL" ]; then
  msg "Model not found:"
  msg "  $MODEL"
  exit 1
fi

if [ ! -x "$LLAMA_SERVER" ]; then
  msg "llama-server not found or not executable:"
  msg "  $LLAMA_SERVER"
  exit 1
fi

if ! have btop; then
  msg "Warning: btop is not installed; that monitor window will be skipped."
fi

if ! have nvtop; then
  msg "Warning: nvtop is not installed; that monitor window will be skipped."
fi

# ---- server ------------------------------------------------------------------
if curl -fsS "http://$HOST:$PORT/v1/models" >/dev/null 2>&1; then
  msg "Qwen server already appears to be running on $HOST:$PORT; not starting a second copy."
else
  SERVER_CMD="cd '$MODEL_DIR' && exec '$LLAMA_SERVER' \\
    -m '$MODEL_REL' \\
    --alias qwen38-flash-next \\
    --host '$HOST' \\
    --port '$PORT' \\
    --load-mode none \\
    --lazy-mode on \\
    -ngl 99 \\
    --n-cpu-moe 36 \\
    -c 12288 \\
    -np 1 \\
    -fa on \\
    -ctk q8_0 \\
    -ctv q8_0 \\
    -b 256 \\
    -ub 128 \\
    -t 8 \\
    --jinja"

  open_term "Qwen3.8 Flash Next Server" "$SERVER_CMD"
fi

# Give the server terminal a moment to appear before launching monitors.
sleep 1

# ---- monitors ----------------------------------------------------------------
if have btop; then
  open_term "btop - System Monitor" "exec btop"
fi

if have nvtop; then
  open_term "nvtop - GPU Monitor" "exec nvtop"
fi

# ---- OpenCode ----------------------------------------------------------------
# OpenCode is launched too because this recreates the working layout from our
# current setup. Comment out this block if you only want the server + monitors.
if have opencode && [ -d "$OPENCODE_DIR" ]; then
  sleep 1
  open_term "OpenCode - Voxa" "cd '$OPENCODE_DIR' && exec opencode"
fi

msg "Qwen/OpenCode stack launched."
msg "Server: http://$HOST:$PORT/v1"
msg "Profile: Q2_0 | 12K context | n-cpu-moe 36 | Q8_0 KV"
