#!/usr/bin/env bash
set -Eeuo pipefail

REPO_RAW="https://raw.githubusercontent.com/IrananCODERS/opencode/main"
PORT="${OPENCODE_PORT:-${1:-4096}}"
ENV_FILE="/etc/opencode-server.env"
SERVICE_FILE="/etc/systemd/system/opencode-server.service"
CONFIG_DIR="/root/.config/opencode"
PANEL_BIN="/usr/local/bin/Panel"
TMP_PANEL="$(mktemp)"

log(){ printf '\n[OpenCode Setup] %s\n' "$*"; }
fail(){ printf '\n[OpenCode Setup] ERROR: %s\n' "$*" >&2; exit 1; }
trap 'rm -f "$TMP_PANEL"' EXIT
trap 'fail "Installation stopped near line ${LINENO}. See the error above."' ERR

[[ "$EUID" -eq 0 ]] || fail "Run as root: bash setup.sh"
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT > 0 && PORT < 65536 )) || fail "Invalid port: $PORT"

if command -v apt-get >/dev/null 2>&1; then
  export DEBIAN_FRONTEND=noninteractive
  log "Installing required packages..."
  apt-get update -y
  apt-get install -y curl ca-certificates python3
else
  command -v curl >/dev/null || fail "curl is required."
  command -v python3 >/dev/null || fail "python3 is required."
fi

log "Checking OpenCode executable..."
OPENCODE_BIN="$(command -v opencode || true)"
if [[ -z "$OPENCODE_BIN" ]]; then
  for f in /root/.opencode/bin/opencode /root/.local/bin/opencode /usr/local/bin/opencode /usr/bin/opencode; do
    [[ -x "$f" ]] && OPENCODE_BIN="$f" && break
  done
fi
if [[ -z "$OPENCODE_BIN" ]]; then
  log "Installing OpenCode V2 using the official installer..."
  curl -fsSL https://opencode.ai/v2/install | bash
  hash -r
  OPENCODE_BIN="$(command -v opencode || true)"
  if [[ -z "$OPENCODE_BIN" ]]; then
    for f in /root/.opencode/bin/opencode /root/.local/bin/opencode /usr/local/bin/opencode /usr/bin/opencode; do
      [[ -x "$f" ]] && OPENCODE_BIN="$f" && break
    done
  fi
fi
[[ -n "$OPENCODE_BIN" && -x "$OPENCODE_BIN" ]] || fail "OpenCode executable was not found."

log "Preserving existing config and environment..."
install -d -m 700 "$CONFIG_DIR"
touch "$ENV_FILE"
chmod 600 "$ENV_FILE"
if [[ -f "$CONFIG_DIR/opencode.json" ]]; then
  cp -a "$CONFIG_DIR/opencode.json" "$CONFIG_DIR/opencode.json.backup.$(date +%Y%m%d-%H%M%S)"
fi

log "Downloading Panel from ${REPO_RAW}/Panel ..."
HTTP_CODE="$(curl -L --silent --show-error -o "$TMP_PANEL" -w '%{http_code}' "${REPO_RAW}/Panel")"
[[ "$HTTP_CODE" == "200" && -s "$TMP_PANEL" ]] || fail "Could not download Panel (HTTP ${HTTP_CODE}). Check that Panel is committed in the main branch root."
python3 -m py_compile "$TMP_PANEL" || fail "Downloaded Panel is not valid Python."
install -o root -g root -m 700 "$TMP_PANEL" "$PANEL_BIN"

log "Writing systemd service..."
cat > "$SERVICE_FILE" <<EOF
[Unit]
Description=OpenCode V2 Server
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
User=root
WorkingDirectory=/root
EnvironmentFile=-${ENV_FILE}
ExecStart=${OPENCODE_BIN} serve --hostname 0.0.0.0 --port ${PORT}
Restart=on-failure
RestartSec=5
KillSignal=SIGINT
TimeoutStopSec=30

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable opencode-server.service
systemctl restart opencode-server.service
if ! systemctl is-active --quiet opencode-server.service; then
  systemctl --no-pager --full status opencode-server.service || true
  journalctl -u opencode-server.service -n 60 --no-pager || true
  fail "OpenCode service failed to start."
fi

IP="$(curl -4fsS --max-time 5 https://api.ipify.org 2>/dev/null || true)"
log "Installation completed."
echo "Panel command: Panel"
echo "Port: ${PORT}"
if [[ -n "$IP" ]]; then echo "Web URL: http://${IP}:${PORT}"; else echo "Web URL: http://YOUR_SERVER_IP:${PORT}"; fi
echo "Run Panel and choose option 5 to set the web password."
echo "Built-in OpenCode username is fixed: opencode"
echo "Security: use HTTPS reverse proxy or a private VPN/firewall; Basic Auth over plain HTTP is not encrypted."
