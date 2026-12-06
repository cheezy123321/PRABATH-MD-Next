<div align="center">

# 🤖 PRABATH-MD_Next (Go Edition)

**Fast, Lightweight & Ultra-Stable WhatsApp Bot** — built in Go with a built-in Web Dashboard, QR / Pairing Code linking, Sub-Bots, and Anti-Crash Supervisor.

[![Official Website](https://img.shields.io/badge/Official%20Platform-md.prabath.top-00ff87?style=for-the-badge&logo=vercel&logoColor=000)](https://md.prabath.top)
[![Dashboard](https://img.shields.io/badge/Deploy%20Dashboard-md.prabath.top%2Fdashboard-06b6d4?style=for-the-badge)](https://md.prabath.top/dashboard)

</div>

> **Important:** This repository contains **deploy configurations & binaries only** — no source code is exposed or required. The bot runs from a pre-compiled static binary / Docker image, so deployments finish in seconds!
>
> **වැදගත්:** මෙම repository එකේ අඩංගු වන්නේ **deploy settings සහ compiled image/binaries පමණි**. ඔබට කිසිදු source code එකක් build කිරීමට අවශ්‍ය නොවේ — තත්පර කිහිපයකින් deploy කරගත හැක.

---

## 🌐 Recommended: Deploy via Official Website (`md.prabath.top`)

The easiest way to deploy and manage your PRABATH-MD_Next bot is through our official web portal:

👉 **[https://md.prabath.top](https://md.prabath.top)**

From your dashboard at **`md.prabath.top/dashboard`**, you can:
- **1-Click Deploy to Heroku** (Container stack — automatic setup, live build & run logs, env manager)
- **1-Click Deploy to Koyeb** (Docker image `ghcr.io/prabathlk/prabath-md-next:stable` — free tier supported)
- **Interactive VPS / Termux / Docker Generator** — step-by-step commands tailored to your environment
- **Cloud Backups & Restore** — keep your apps & configs safe
- **Wiki & Commands Explorer** — browse all commands at [`md.prabath.top/wiki`](https://md.prabath.top/wiki)

---

## ✅ What You Need Before Deploying / පටන් ගන්න කලින්

1. **`BOT_NUMBER`** *(Required)* — Your WhatsApp number with country code, digits only (e.g. `94771234567`). Only this number can link WhatsApp and claim the bot's built-in dashboard.
2. **`DATABASE_URL`** *(Required on cloud platforms)* — Free [MongoDB Atlas](https://www.mongodb.com/cloud/atlas/register), PostgreSQL, MySQL, or a GitHub token (`GITHUB_AUTH_TOKEN`). Keeps your session and settings safe across restarts. (Optional on VPS/Termux where local files work out of the box.)
3. **`SESSION_ID`** *(Optional)* — Not required! Once deployed, simply open your bot's web URL (`https://<your-app>` or `http://<ip>:8080`) and link WhatsApp using **QR Code** or **Pairing Code** directly from the bot's built-in dashboard.

> Deploy වුණාට පස්සේ ඔබේ App URL එක open කරලා **QR Code** හෝ **Pairing Code** මගින් WhatsApp link කරන්න → Dashboard password එක සාදාගන්න. ඉවරයි!

---

## 🚀 Direct One-Click Cloud Deploy

| Platform | Deploy Button | Notes |
|---|---|---|
| **Official Portal (Recommended)** | [Open md.prabath.top/dashboard](https://md.prabath.top/dashboard) | Full Heroku, Koyeb & VPS manager + logs & backups |
| **Heroku** | [![Deploy](https://www.herokucdn.com/deploy/button.svg)](https://heroku.com/deploy?template=https://github.com/prabathLK/PRABATH-MD-Next) | Uses `heroku.yml` container stack (Eco/Basic dyno) |
| **Render** | [![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/prabathLK/PRABATH-MD-Next) | Free plan OK (built-in anti-sleep keep-alive) |
| **Koyeb** | [![Deploy to Koyeb](https://www.koyeb.com/static/images/deploy/button.svg)](https://app.koyeb.com/deploy?type=docker&image=ghcr.io/prabathlk/prabath-md-next:stable&name=prabath-md&ports=8080;http;/&env[BOT_NUMBER]=&env[DATABASE_URL]=&env[TZ]=Asia/Colombo) | Free instance OK (Frankfurt `fra` recommended) |
| **Railway** | New Project → *Deploy from GitHub repo* → `prabathLK/PRABATH-MD-Next` | Uses `railway.json` |
| **Fly.io** | `fly launch --copy-config` | Uses `fly.toml` |
| **Any Docker Host** | `docker run -d -p 8080:8080 -e BOT_NUMBER=9477... ghcr.io/prabathlk/prabath-md-next:stable` | Health endpoint: `/health` |

---

## 📱 Termux (Android) & 🖥️ Linux VPS — Step-by-Step

### Quick 1-Line Installer (Ubuntu / Debian / Termux)

```bash
curl -fsSL https://raw.githubusercontent.com/prabathLK/PRABATH-MD-Next/main/install.sh | bash
```

### Termux (මුල ඉඳන් සරලව — Step by Step)

1. Download **Termux** from **F-Droid** or GitHub Releases *(do not use the outdated Google Play Store version)*.
2. Open Termux and update packages:
   ```bash
   pkg update && pkg upgrade -y && pkg install -y curl
   ```
3. Run the installer:
   ```bash
   curl -fsSL https://raw.githubusercontent.com/prabathLK/PRABATH-MD-Next/main/install.sh | bash
   ```
4. Enter your `BOT_NUMBER` (e.g. `94771234567`) and press Enter (or paste a `DATABASE_URL`).
5. Keep the Termux wake-lock notification active and disable Android Battery Optimization for Termux.
6. Open **`http://localhost:8080`** in your phone browser to link WhatsApp (QR / Pairing Code)!
   - View logs anytime: `tail -f ~/prabath-md/bot.log`

### 🪟 Windows (Native 1-Line Installer — Zero WSL / Zero Docker!)

Open **PowerShell** and run:
```powershell
irm https://raw.githubusercontent.com/prabathLK/PRABATH-MD-Next/main/install.ps1 | iex
```
It verifies SHA-256, installs `ffmpeg` automatically, creates a **Desktop shortcut (`PRABATH-MD Bot`)**, starts the bot, and opens **`http://localhost:8080`** to link WhatsApp via QR / Pairing Code!

### Docker Compose (VPS / Home Server)

```bash
git clone https://github.com/prabathLK/PRABATH-MD-Next.git prabath-md
cd prabath-md
cat > .env << 'EOF'
BOT_NUMBER=94771234567
DATABASE_URL=your_mongodb_or_sql_url
TZ=Asia/Colombo
PORT=8080
EOF
docker compose up -d
```

For full interactive guides for **Termux, Linux VPS, Docker, Windows & macOS**, visit **[https://md.prabath.top/dashboard-vps](https://md.prabath.top/dashboard-vps)**.

---

## 🔄 Updating / Update කරන්නේ කොහොමද

The bot automatically notifies you in your own WhatsApp chat when a new stable version is released. Your session, settings, and database stay untouched.

| Platform | How to update |
|---|---|
| **md.prabath.top Dashboard** | Click **Redeploy** on Koyeb or deploy latest on Heroku |
| **Heroku** | *Deploy* tab → **Manual deploy** → Deploy `main` |
| **Render** | **Manual Deploy** → Deploy latest reference |
| **Koyeb** | Service → **Redeploy** |
| **Railway** | Deployments → **Redeploy** |
| **Docker** | `docker compose pull && docker compose up -d` (or auto: `docker compose --profile autoupdate up -d`) |
| **VPS / Termux** | Run the 1-line `install.sh` command again |

---

## 😴 Anti-Sleep for Free Cloud Plans (Render, Koyeb, Heroku Eco)

The Go edition includes built-in `KEEP_ALIVE=auto`. It automatically detects your public URL (or learns it the first time you open the bot dashboard) and pings itself periodically. If a host still sleeps due to external routing rules, add a free monitor on [UptimeRobot](https://uptimerobot.com) or [cron-job.org](https://cron-job.org) pinging `https://<your-app>/ping` every 5 minutes.

---

## ⚙️ Environment Variables

| Variable | Default | Description |
|---|---|---|
| `BOT_NUMBER` | – | **Required** · Your WhatsApp number (`94771234567`) |
| `DATABASE_URL` | – | **Required on Cloud** · MongoDB / PostgreSQL / MySQL URL (or `DATABASE` / `GITHUB_AUTH_TOKEN`) |
| `SESSION_ID` | – | Optional `PRABATH-MD~…` session (if skipping QR / pairing dashboard) |
| `SESSION_SECRET` | auto | Dashboard JWT/cookie signing secret |
| `TZ` | `Asia/Colombo` | Time zone |
| `PORT` | `8080` | Web dashboard & health port |
| `KEEP_ALIVE` | `auto` | Built-in anti-sleep (`auto` / `on` / `off`) |
| `KEEP_ALIVE_URL` | auto | Explicit public URL to keep awake |
| `SUPERVISOR` | `on` | Anti-crash auto-restart (`off` to disable) |
| `BOT_RAM_LIMIT_MB` | auto | Optional RAM budget in MB (auto: 1–2 GB PC, 512 MB–1.5 GB Termux, container cgroup on Cloud) |
| `BOT_STORAGE_LIMIT_GB` | auto | Optional storage quota in GB (auto: 10 GB PC, 4 GB Termux, 20 GB VPS; `unlimited` to disable) |

---

## 🛡️ Security & Architecture

* **Owner Lock:** Only `BOT_NUMBER` can link WhatsApp and claim the bot dashboard; new-device logins require a WhatsApp verification code.
* **Encrypted Storage:** Configs and sessions stored remotely are AES-256 encrypted.
* **Anti-Crash Supervisor:** Automatic recovery on unexpected errors with owner chat alerts.
* **No Source Exposure:** Official releases publish verified SHA-256 static binaries and signed Docker images only.

---

> **Migrating from the old GitLab / Node.js PRABATH-MD?**
> Deploy the new Go edition via **[md.prabath.top](https://md.prabath.top)** or the buttons above, link WhatsApp again, and delete the old Node.js app.
>
> **පරණ GitLab / JS PRABATH-MD එකෙන් එනවා නම්:** [md.prabath.top](https://md.prabath.top) හරහා හෝ ඉහත button එකෙන් අලුත් Go edition එක deploy කර WhatsApp link කර, පරණ app එක delete කරන්න.
