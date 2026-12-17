# Lavalink for Ane (Render free web service)

Lavalink is the music server. The bot sends it commands; Lavalink finds the audio, encodes it and streams it to Discord.
Deploy it as its **own** Render service, ideally in a **different Render workspace** from the bot. A workspace has a
shared pool of free instance hours, and two services running 24/7 would not both fit in one.

## Be realistic first

* **Memory:** the Lavalink JVM idles at roughly 200 MB. Render's free instance has 512 MB. One or two players should fit,
  but this is tight and Render will restart the service if it goes out of memory.
* **CPU:** the free instance has very little CPU. Audio can stutter, especially with several players.
* **YouTube:** Render's IP addresses are often blocked by YouTube. **SoundCloud works without any account** and is the
  reliable source here. If the YouTube plugin cannot load, Lavalink still starts and SoundCloud keeps working.
* **Sleeping:** a free web service sleeps after about 15 minutes without requests. The bot pings Lavalink every ~4 minutes
  (`LAVALINK_KEEPALIVE=1`), so it stays awake as long as the bot is running.

## Deploy

1. Push this repo to GitHub (the `lavalink/` folder is already in it). You may also use a separate repo containing only this folder.
2. Render dashboard → **New → Web Service** → pick the repo.
3. Settings:

| Field | Value |
|---|---|
| Language / Runtime | **Docker** |
| Root Directory | `lavalink` (leave empty if `Dockerfile` is at the repo root) |
| Instance Type | **Free** |
| Health Check Path | leave empty (Lavalink answers 401 without the password, which would count as unhealthy) |

4. **Environment** tab → add `LAVALINK_PASSWORD` = a long random string (for example 32+ characters). Keep it secret.
5. Deploy. In the logs, wait for `Lavalink is ready to accept connections.`
   You may also see a warning about the YouTube plugin if it cannot be downloaded. That is not fatal.
6. Copy the service URL, for example `https://ane-lavalink.onrender.com`.

## Connect the bot

In the **bot's** Render service (Environment tab), add:

```
LAVALINK_URI=https://ane-lavalink.onrender.com
LAVALINK_PASSWORD=<exactly the same password>
```

No trailing slash. Redeploy the bot, then in your dev server run `/dev music`.
You should see `connected`, memory and CPU. Then try `/play query:<song> source:SoundCloud`.

## Test it from your own PC (optional)

```powershell
curl.exe -i https://ane-lavalink.onrender.com/version
curl.exe -i -H "Authorization: YOUR_PASSWORD" https://ane-lavalink.onrender.com/version
```

The first should return `401`, the second `200` with a version like `4.3.0`.
(The first request after a sleep can take a minute.)

## Optional: YouTube

The config loads the official `youtube-source` plugin (version pinned in `application.yml`). If YouTube still shows
"Sign in to confirm you're not a bot", the plugin supports OAuth with a **throwaway** Google account. Instructions are
in the comment inside `application.yml` and in the plugin's README:
https://github.com/lavalink-devs/youtube-source#using-oauth-tokens
Never use your main Google account for this.

## Troubleshooting

| Symptom | What to check |
|---|---|
| `/dev music` says not connected | Is `LAVALINK_URI` correct (https, no trailing slash)? Open the Lavalink logs: is it running or asleep? Wait a minute and retry. |
| Authentication error in the bot logs | `LAVALINK_PASSWORD` differs between the two services. |
| Lavalink keeps restarting | Out of memory. Look for `Out of memory` / `Killed` in the logs. Lower `-Xmx` in the Dockerfile to `200m`, or use a paid instance. |
| Audio stutters | Not enough CPU on the free plan. Try fewer players, or move Lavalink to a paid instance or a VPS. |
| `Failed to download plugin` | The YouTube plugin could not be fetched. SoundCloud still works. Retry the deploy later. |

## Updating

The Dockerfile uses `lavalink:4`, which is the newest v4 release. DAVE (Discord's voice encryption) requires Lavalink
4.2.0 or newer, so do not pin an older version. Redeploy to pick up a new image.
