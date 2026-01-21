# Slack Bot - Kompletný Setup Návod

Tento návod ťa prevedie celým procesom nastavenia Slack Bot pre obojsmernú komunikáciu s Augment AI.

## 📋 Čo potrebuješ

- Slack workspace (vlastný alebo firemný s admin právami)
- Python 3.6+ nainštalovaný
- ngrok (bezplatný tunel)
- 15-20 minút času

## 🎯 Prehľad

1. Vytvorenie Slack App
2. Konfigurácia Bot permissions
3. Lokálny setup (konfigurácia)
4. Inštalácia ngrok
5. Konfigurácia Slack endpoints
6. Spustenie serverov
7. Testovanie

---

## KROK 1: Vytvorenie Slack App

### 1.1 Choď na Slack API

Otvor: **https://api.slack.com/apps**

### 1.2 Vytvor novú aplikáciu

1. Klikni **"Create New App"**
2. Vyber **"From scratch"**
3. Zadaj:
   - **App Name:** `Augment AI Bot`
   - **Workspace:** Vyber svoj workspace
4. Klikni **"Create App"**

✅ Teraz máš vytvorenú Slack aplikáciu!

---

## KROK 2: Konfigurácia Bot Permissions

### 2.1 OAuth & Permissions

1. V ľavom menu klikni **"OAuth & Permissions"**
2. Scrolluj na **"Scopes"** → **"Bot Token Scopes"**
3. Klikni **"Add an OAuth Scope"** a pridaj:
   - `chat:write` - Posielanie správ
   - `chat:write.public` - Posielanie do verejných kanálov
   - `im:write` - Posielanie DM správ

### 2.2 Inštalácia do workspace

1. Scrolluj hore na **"OAuth Tokens for Your Workspace"**
2. Klikni **"Install to Workspace"**
3. Klikni **"Allow"** na autorizačnej stránke
4. **Skopíruj "Bot User OAuth Token"** (začína `xoxb-...`)
   - Ulož si ho niekam - budeš ho potrebovať!

✅ Bot má teraz potrebné práva!

---

## KROK 3: Lokálny Setup

### 3.1 Spusti setup script

```bash
cd ~/slack-notifier
./setup_bot.sh
```

### 3.2 Zadaj požadované informácie

Script sa ťa opýta na:

1. **Bot User OAuth Token** (z kroku 2.2)
   - Začína `xoxb-...`

2. **Signing Secret**
   - Choď na https://api.slack.com/apps
   - Vyber svoju aplikáciu
   - V ľavom menu: **"Basic Information"**
   - Scrolluj na **"App Credentials"**
   - Skopíruj **"Signing Secret"**

3. **Channel ID**
   - Otvor Slack
   - Choď do kanála kam chceš dostávať notifikácie
   - Klikni na názov kanála hore
   - Scrolluj dole a skopíruj **"Channel ID"**
   
   **Alebo vytvor DM s botom:**
   - V Slacku nájdi "Augment AI Bot" v Apps
   - Otvor DM konverzáciu
   - Channel ID je v URL (začína `D...`)

4. **Server Port** (default: 8080)
   - Stlač Enter pre default

✅ Konfigurácia uložená do `~/.slack-bot/config.json`

---

## KROK 4: Inštalácia ngrok

ngrok vytvorí verejnú URL pre tvoj lokálny server.

### 4.1 Stiahni ngrok

**Možnosť A: Snap (odporúčané)**
```bash
sudo snap install ngrok
```

**Možnosť B: Manuálne**
1. Choď na: https://ngrok.com/download
2. Stiahni pre Linux
3. Rozbaľ: `unzip ngrok-*.zip`
4. Presuň: `sudo mv ngrok /usr/local/bin/`

### 4.2 (Voliteľné) Registrácia

Pre stabilnejšiu URL:
1. Registruj sa na https://ngrok.com
2. Skopíruj authtoken
3. Spusti: `ngrok authtoken YOUR_TOKEN`

### 4.3 Spusti ngrok

```bash
ngrok http 8080
```

Uvidíš niečo ako:
```
Forwarding  https://abc123.ngrok.io -> http://localhost:8080
```

**Skopíruj si túto HTTPS URL!** (napr. `https://abc123.ngrok.io`)

⚠️ **Nechaj ngrok bežať!** Otvor nový terminál pre ďalšie kroky.

✅ Máš verejnú URL pre svoj lokálny server!

---

## KROK 5: Konfigurácia Slack Endpoints

Teraz musíš povedať Slacku, kam má posielať eventy.

### 5.1 Event Subscriptions

1. Choď na https://api.slack.com/apps
2. Vyber svoju aplikáciu
3. V ľavom menu: **"Event Subscriptions"**
4. Zapni **"Enable Events"** → ON
5. **Request URL:** Zadaj:
   ```
   https://YOUR_NGROK_URL/slack/events
   ```
   (nahraď YOUR_NGROK_URL svojou ngrok URL)
   
6. Počkaj na ✅ **Verified** (môže trvať pár sekúnd)
   
   ⚠️ Ak vidíš chybu:
   - Skontroluj, či ngrok beží
   - Skontroluj, či URL je správna
   - Skúsi znova o chvíľu

7. Scrolluj na **"Subscribe to bot events"**
8. Klikni **"Add Bot User Event"** a pridaj:
   - `message.im` - DM správy
   - `app_mention` - Mentions

9. Klikni **"Save Changes"** dole

### 5.2 Interactivity & Shortcuts

1. V ľavom menu: **"Interactivity & Shortcuts"**
2. Zapni **"Interactivity"** → ON
3. **Request URL:** Zadaj:
   ```
   https://YOUR_NGROK_URL/slack/interactions
   ```
4. Klikni **"Save Changes"**

✅ Slack teraz vie, kam posielať eventy!

---

## KROK 6: Spustenie Serverov

### 6.1 Spusti bot servery

V novom termináli:

```bash
~/slack-notifier/start_server.sh
```

Uvidíš:
```
✅ Servery úspešne spustené!

Bot server PID:       12345
Request processor PID: 12346
```

### 6.2 Skontroluj logy

```bash
# Server log
tail -f ~/.slack-bot/logs/server.log

# Processor log
tail -f ~/.slack-bot/logs/processor.log
```

✅ Servery bežia!

---

## KROK 7: Testovanie

### 7.1 Test 1: Jednoduchá otázka

```bash
~/slack-notifier/augment_ask.sh \
  --question "Funguje to?" \
  --buttons "Áno,Nie" \
  --timeout 60
```

**Čo sa stane:**
1. V termináli uvidíš: `⏳ Waiting for response...`
2. Na Slacku príde správa s tlačidlami
3. Klikni na tlačidlo
4. V termináli uvidíš odpoveď!

### 7.2 Test 2: Výber z možností

```bash
~/slack-notifier/augment_ask.sh \
  --question "Ktorý súbor?" \
  --buttons "file1.scala,file2.scala,file3.scala" \
  --timeout 60
```

### 7.3 Test 3: Timeout

```bash
~/slack-notifier/augment_ask.sh \
  --question "Rýchla otázka?" \
  --buttons "Áno,Nie" \
  --timeout 10
```

Nereaguj - po 10 sekundách uvidíš `TIMEOUT`.

✅ Všetko funguje!

---

## 🎉 Hotovo!

Teraz môžeš používať obojsmernú komunikáciu so Slackom!

### Ďalšie kroky

1. Prečítaj si: `~/slack-notifier/BOT_USAGE.md`
2. Pozri príklady: `~/slack-notifier/BOT_EXAMPLES.md`
3. Ak máš problémy: `~/slack-notifier/TROUBLESHOOTING.md`

### Užitočné príkazy

```bash
# Zastavenie serverov
~/slack-notifier/stop_server.sh

# Reštart serverov
~/slack-notifier/stop_server.sh
~/slack-notifier/start_server.sh

# Kontrola statusu
ps aux | grep -E "(slack_bot_server|process_requests)"

# Logy
tail -f ~/.slack-bot/logs/*.log
```

---

## 📊 Architektúra

```
┌─────────────┐
│   Slack     │
│  (tlačidlá) │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│   ngrok     │  https://abc123.ngrok.io
│  (tunel)    │
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ Bot Server  │  localhost:8080
│  (Flask)    │  • /slack/events
└──────┬──────┘  • /slack/interactions
       │
       ▼
┌─────────────┐
│  Request/   │  ~/.slack-bot/
│  Response   │  • requests/
│  Queue      │  • responses/
└──────┬──────┘
       │
       ▼
┌─────────────┐
│ Augment AI  │
│ (číta/píše) │
└─────────────┘
```

---

## ⚙️ Konfiguračné súbory

### ~/.slack-bot/config.json
```json
{
  "bot_token": "xoxb-...",
  "signing_secret": "...",
  "channel_id": "C123456",
  "server_port": 8080,
  "request_timeout": 300,
  "poll_interval": 1
}
```

### Adresárová štruktúra
```
~/.slack-bot/
├── config.json          # Konfigurácia
├── server.pid           # PID bot servera
├── processor.pid        # PID processora
├── requests/            # Čakajúce requesty
├── responses/           # Prijaté odpovede
└── logs/                # Log súbory
    ├── server.log
    └── processor.log
```

---

## 🔒 Bezpečnosť

- Config súbor má práva 600 (len ty ho môžeš čítať)
- Signing secret overuje, že requesty sú naozaj zo Slacku
- ngrok URL je dočasná (zmení sa po reštarte)
- Pre produkciu použi statickú URL alebo ngrok paid plan

---

**Vytvoril:** Augment AI  
**Pre:** Sasi  
**Dátum:** 2024-11-05
