<div align="center">

# 🤖 PRABATH-MD_Next

**WhatsApp bot · Go edition** – ready-made, fast, stable. Link WhatsApp from the web dashboard with a QR or pairing code.

</div>

> This repository only contains deploy settings. The bot comes as a ready-made, compiled image – you don't need to build anything.
> මේ repo එකේ තියෙන්නේ deploy settings විතරයි. Bot එක ready-made image එකක් – build කරන්න දෙයක් නෑ.

## ✅ Before you start / පටන් ගන්න කලින්

1. **BOT_NUMBER** – your WhatsApp number with country code, digits only (`94771234567`).
2. **DATABASE_URL** – a free [MongoDB Atlas](https://www.mongodb.com/cloud/atlas/register) URL (keeps the session and settings across restarts).

After deploying, open the app URL → link WhatsApp (QR / pairing code) → create your dashboard login. That's it.
Deploy වුණාට පස්සේ app URL එක open කරලා WhatsApp link කරන්න → dashboard login එක හදාගන්න. ඉවරයි.

## 🚀 One-click deploy

| Platform | Deploy | Notes |
|---|---|---|
| **Heroku** | [![Deploy](https://www.herokucdn.com/deploy/button.svg)](https://heroku.com/deploy?template=https://github.com/prabathLK/PRABATH-MD-Next) | Eco/Basic dyno |
| **Render** | [![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/prabathLK/PRABATH-MD-Next) | Free plan OK (anti-sleep built in) |
| **Koyeb** | [![Deploy to Koyeb](https://www.koyeb.com/static/images/deploy/button.svg)](https://app.koyeb.com/deploy?type=docker&image=ghcr.io/prabathlk/prabath-md-next:stable&name=prabath-md&ports=8080;http;/&env[BOT_NUMBER]=&env[DATABASE_URL]=&env[TZ]=Asia/Colombo) | Free instance OK (anti-sleep built in) |
| **Railway** | New Project → *Deploy from GitHub repo* → this repo | uses `railway.json` |
| **Fly.io** | `fly launch --copy-config` | uses `fly.toml` |
| **Any Docker host** | image `ghcr.io/prabathlk/prabath-md-next:stable` | port `8080`, health `/health` |

### 🖥️ VPS / Termux

```bash
curl -fsSL https://raw.githubusercontent.com/prabathLK/PRABATH-MD-Next/main/install.sh | bash
```

Or with Docker: `cp .env.example .env` → fill it in → `docker compose up -d`.

## 🔄 Updating / Update කරන්නේ කොහොමද

The bot tells you in its own chat when a new version is out. Your settings and session are kept.

| Platform | How to update |
|---|---|
| Heroku | *Deploy* tab → **Manual deploy** → Deploy branch |
| Render | **Manual Deploy** → Deploy latest reference |
| Koyeb | Service → **Redeploy** |
| Railway | Deployments → **Redeploy** |
| Docker | `docker compose pull && docker compose up -d` (or auto: `docker compose --profile autoupdate up -d`) |
| VPS / Termux | run the install command again |

## 😴 Free plans that sleep (Render, Koyeb, Heroku Eco …)

The bot keeps itself awake by calling its own public URL every few minutes (`KEEP_ALIVE=auto`, on by default).
The URL is detected automatically, or learned when you open the dashboard once. If a platform still puts it to sleep, add a free monitor
([UptimeRobot](https://uptimerobot.com), [cron-job.org](https://cron-job.org)) that opens `https://<your-app>/ping` every 5 minutes.

## ⚙️ Settings (environment variables)

| Name | Default | Meaning |
|---|---|---|
| `BOT_NUMBER` | – | **required** · your WhatsApp number |
| `DATABASE_URL` | – | **required on cloud platforms** · MongoDB / PostgreSQL / MySQL |
| `SESSION_ID` | – | optional `PRABATH-MD~…` session instead of QR / pairing |
| `TZ` | `Asia/Colombo` | time zone |
| `KEEP_ALIVE` | `auto` | anti-sleep self ping (`auto`/`on`/`off`) |
| `KEEP_ALIVE_URL` | auto | public URL to ping if it can't be detected |
| `SUPERVISOR` | `on` | anti-crash auto-restart (`off` to disable) |

## 🛡️ Safety

* Only `BOT_NUMBER` can link the bot and create the dashboard login; new-device logins need a code sent to your WhatsApp.
* The bot restarts itself automatically after an error (anti-crash) and tells you in its chat.
* Never share your `DATABASE_URL`, `SESSION_ID` or dashboard password.

---

> Coming from the old GitLab / JavaScript PRABATH-MD? Just deploy this one fresh with the buttons above and link WhatsApp again – then delete the old app.
> පරණ GitLab / JS PRABATH-MD එකෙන් එනවා නම්: උඩ button එකෙන් අලුතෙන් deploy කරලා WhatsApp link කරන්න, ඊට පස්සේ පරණ app එක delete කරන්න.
