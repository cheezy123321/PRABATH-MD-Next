#!/usr/bin/env bash
# PRABATH-MD_Next installer / updater for a VPS (Ubuntu/Debian…) or Termux.
#   curl -fsSL https://raw.githubusercontent.com/prabathLK/PRABATH-MD-Next/main/install.sh | bash
# Run it again any time to update – your .env, session and data are kept.
set -euo pipefail
REPO="${PMD_KIT_REPO:-prabathLK/PRABATH-MD-Next}"
DIR="${PMD_DIR:-$HOME/prabath-md}"
say() { printf '\033[1;32m%s\033[0m\n' "$*"; }
die() { printf '\033[1;31m%s\033[0m\n' "$*" >&2; exit 1; }

case "$(uname -m)" in
  x86_64|amd64) ARCH=amd64 ;;
  aarch64|arm64|armv8*) ARCH=arm64 ;;
  *) die "Unsupported CPU $(uname -m) – amd64 or arm64 needed (or use Docker)." ;;
esac
TERMUX=0; [ -n "${PREFIX:-}" ] && [ -d "${PREFIX}" ] && echo "$PREFIX" | grep -q com.termux && TERMUX=1
if [ $TERMUX = 1 ] && [ "$ARCH" = "arm64" ]; then
  ASSET="prabath-md-android-arm64"
else
  ASSET="prabath-md-linux-$ARCH"
fi

say "➜ Installing tools (ffmpeg, webp)…"
SUDO=""; [ "$(id -u)" != 0 ] && command -v sudo >/dev/null && SUDO=sudo
if [ $TERMUX = 1 ]; then
  pkg install -y ffmpeg libwebp curl ca-certificates >/dev/null 2>&1 || pkg install -y ffmpeg libwebp curl >/dev/null
elif command -v apt-get >/dev/null; then
  $SUDO apt-get update -qq && $SUDO apt-get install -y -qq ffmpeg webp curl ca-certificates >/dev/null
elif command -v dnf >/dev/null; then
  $SUDO dnf install -y -q ffmpeg-free libwebp-tools curl || true
elif command -v apk >/dev/null; then
  $SUDO apk add -q ffmpeg libwebp-tools curl
else
  say "⚠️ Install ffmpeg + webp yourself (voice notes / stickers need them)."
fi

mkdir -p "$DIR"; cd "$DIR"
say "➜ Downloading PRABATH-MD ($ASSET)…"
BASE="https://github.com/${REPO}/releases/latest/download"
curl -fL --retry 2 --connect-timeout 20 -o prabath-md.new "$BASE/$ASSET" || die "Download failed."
curl -fsSL -o SHA256SUMS "$BASE/SHA256SUMS" || die "Checksum download failed."
want=$(awk -v f="$ASSET" '$2==f {print $1; exit}' SHA256SUMS)
have=$(sha256sum prabath-md.new | awk '{print $1}')
[ -n "$want" ] && [ "$want" = "$have" ] || { rm -f prabath-md.new; die "Checksum mismatch – download again."; }
chmod +x prabath-md.new && mv -f prabath-md.new prabath-md
./prabath-md version || die "Binary failed to execute on this device. Make sure you are using F-Droid/GitHub Termux."

if [ ! -f .env ]; then
  say "➜ First setup"
  read -rp "Your WhatsApp number (e.g. 94771234567): " num </dev/tty
  read -rp "DATABASE_URL (MongoDB/PostgreSQL/MySQL, Enter = local files): " db </dev/tty
  { echo "BOT_NUMBER=${num//[^0-9]/}"; [ -n "$db" ] && echo "DATABASE_URL=$db"; echo "TZ=Asia/Colombo"; echo "PORT=8080"; } > .env
  chmod 600 .env
fi

if [ $TERMUX = 0 ] && [ "$(id -u)" = 0 ] && command -v systemctl >/dev/null && [ -d /run/systemd/system ]; then
  cat > /etc/systemd/system/prabath-md.service <<UNIT
[Unit]
Description=PRABATH-MD_Next WhatsApp bot
After=network-online.target
Wants=network-online.target

[Service]
WorkingDirectory=$DIR
EnvironmentFile=$DIR/.env
ExecStart=$DIR/prabath-md
Restart=always
RestartSec=5
NoNewPrivileges=true

[Install]
WantedBy=multi-user.target
UNIT
  systemctl daemon-reload && systemctl enable --now prabath-md >/dev/null && systemctl restart prabath-md
  say "✅ Running as a service – logs: journalctl -u prabath-md -f"
else
  pkill -f "$DIR/run-loop.sh" 2>/dev/null || true
  pkill -f "$DIR/prabath-md" 2>/dev/null || true
  pkill -x prabath-md 2>/dev/null || true
  sleep 0.5
  PORT_VAL=$(awk -F= '/^PORT=/{gsub(/[^0-9]/,"",$2); print $2; exit}' "$DIR/.env" 2>/dev/null || true)
  PORT_VAL="${PORT_VAL:-8080}"
  if [ $TERMUX = 1 ]; then
    export TMPDIR="${TMPDIR:-$PREFIX/tmp}"
    [ -f "$PREFIX/etc/tls/cert.pem" ] && export SSL_CERT_FILE="${SSL_CERT_FILE:-$PREFIX/etc/tls/cert.pem}"
    export SUPERVISOR=off
    command -v termux-wake-lock >/dev/null && termux-wake-lock || true
    cat > "$DIR/run-loop.sh" <<'TERMUXLOOP'
#!/usr/bin/env bash
cd "$(dirname "$0")"
export TMPDIR="${TMPDIR:-$PREFIX/tmp}"
[ -f "$PREFIX/etc/tls/cert.pem" ] && export SSL_CERT_FILE="${SSL_CERT_FILE:-$PREFIX/etc/tls/cert.pem}"
export SUPERVISOR=off
while true; do
  "$PWD/prabath-md"
  code=$?
  if [ "$code" -eq 0 ]; then
    exit 0
  fi
  echo "[auto-restart] PRABATH-MD exited (code $code) – restarting in 3s..."
  sleep 3
done
TERMUXLOOP
    chmod +x "$DIR/run-loop.sh"
    cat > "$DIR/start.sh" <<'TERMUXSTART'
#!/usr/bin/env bash
cd "$(dirname "$0")"
command -v termux-wake-lock >/dev/null && termux-wake-lock || true
pkill -f "$PWD/run-loop.sh" 2>/dev/null || true
pkill -f "$PWD/prabath-md" 2>/dev/null || true
pkill -x prabath-md 2>/dev/null || true
sleep 0.5
nohup bash "$PWD/run-loop.sh" >> "$PWD/bot.log" 2>&1 &
echo "✅ PRABATH-MD started! Open http://localhost:8080 | Logs: tail -f $PWD/bot.log"
TERMUXSTART
    chmod +x "$DIR/start.sh"
    printf '\n=== PRABATH-MD starting (%s) ===\n' "$(date '+%Y-%m-%d %H:%M:%S')" >> "$DIR/bot.log"
    nohup bash "$DIR/run-loop.sh" >> "$DIR/bot.log" 2>&1 &
    bot_pid=$!
    ready=0
    for _ in 1 2 3 4 5 6 7 8 9 10; do
      if curl -sf "http://127.0.0.1:${PORT_VAL}/health" >/dev/null 2>&1; then
        ready=1
        break
      fi
      sleep 1
    done
    if [ "$ready" -eq 1 ]; then
      say "✅ PRABATH-MD is LIVE on http://localhost:${PORT_VAL} (PID $bot_pid)!"
    else
      say "⚠️ Bot is still starting or logged an error – recent bot.log:"
      tail -n 20 "$DIR/bot.log" 2>/dev/null || true
    fi
    say "📋 Live logs: tail -f $DIR/bot.log"
    say "ℹ️ Termux: keep the Termux wake-lock notification active. Restart anytime: bash $DIR/start.sh"
    say "🌐 Open http://localhost:${PORT_VAL} in your phone browser to link WhatsApp (QR / pairing code)."
    exit 0
  fi
  nohup "$DIR/prabath-md" >> "$DIR/bot.log" 2>&1 &
  bot_pid=$!
  sleep 1
  if ! kill -0 "$bot_pid" 2>/dev/null; then
    tail -n 15 "$DIR/bot.log" 2>/dev/null || true
    die "PRABATH-MD exited immediately – see $DIR/bot.log above."
  fi
  say "✅ Started in the background (PID $bot_pid) – logs: tail -f $DIR/bot.log"
fi
say "🌐 Open http://<this-device-ip>:${PORT_VAL:-8080} to link WhatsApp (QR / pairing code)."
