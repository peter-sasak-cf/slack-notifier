#!/bin/bash
# Setup script pre Slack Bot

set -e

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║           SLACK BOT - INTERAKTÍVNY SETUP                     ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Farby
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

CONFIG_DIR="$HOME/.slack-bot"
CONFIG_FILE="$CONFIG_DIR/config.json"

# Vytvor adresáre
mkdir -p "$CONFIG_DIR"/{requests,responses,logs}

echo -e "${BLUE}ℹ️  Tento setup ťa prevedie vytvorením Slack Bot aplikácie.${NC}"
echo ""
echo "═══════════════════════════════════════════════════════════════"
echo ""
echo -e "${YELLOW}KROK 1: Vytvorenie Slack App${NC}"
echo ""
echo "1. Otvor: https://api.slack.com/apps"
echo "2. Klikni 'Create New App' → 'From scratch'"
echo "3. Názov: 'Augment AI Bot'"
echo "4. Vyber workspace"
echo "5. Klikni 'Create App'"
echo ""
read -p "Stlač Enter keď máš vytvorenú aplikáciu..."
echo ""

echo "═══════════════════════════════════════════════════════════════"
echo ""
echo -e "${YELLOW}KROK 2: OAuth & Permissions${NC}"
echo ""
echo "1. V ľavom menu klikni 'OAuth & Permissions'"
echo "2. Scrolluj na 'Scopes' → 'Bot Token Scopes'"
echo "3. Pridaj tieto scopes:"
echo "   - chat:write"
echo "   - chat:write.public"
echo "   - im:write"
echo "4. Scrolluj hore a klikni 'Install to Workspace'"
echo "5. Autorizuj aplikáciu"
echo "6. Skopíruj 'Bot User OAuth Token' (začína xoxb-)"
echo ""
read -p "Zadaj Bot User OAuth Token: " BOT_TOKEN
echo ""

if [ -z "$BOT_TOKEN" ]; then
    echo -e "${RED}Error: Bot token je povinný!${NC}"
    exit 1
fi

if [[ ! "$BOT_TOKEN" =~ ^xoxb- ]]; then
    echo -e "${YELLOW}Warning: Token nevyzerá ako Bot User OAuth Token (mal by začínať xoxb-)${NC}"
    read -p "Pokračovať? (y/n): " confirm
    if [[ ! "$confirm" =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

echo "═══════════════════════════════════════════════════════════════"
echo ""
echo -e "${YELLOW}KROK 3: Signing Secret${NC}"
echo ""
echo "1. V ľavom menu klikni 'Basic Information'"
echo "2. Scrolluj na 'App Credentials'"
echo "3. Skopíruj 'Signing Secret'"
echo ""
read -p "Zadaj Signing Secret: " SIGNING_SECRET
echo ""

echo "═══════════════════════════════════════════════════════════════"
echo ""
echo -e "${YELLOW}KROK 4: Channel ID${NC}"
echo ""
echo "1. Otvor Slack"
echo "2. Choď do kanála kam chceš dostávať notifikácie"
echo "3. Klikni na názov kanála hore"
echo "4. Scrolluj dole a skopíruj 'Channel ID'"
echo ""
echo "Alebo vytvor DM s botom:"
echo "1. V Slacku nájdi 'Augment AI Bot' v Apps"
echo "2. Otvor DM konverzáciu"
echo "3. Channel ID je v URL (začína D...)"
echo ""
read -p "Zadaj Channel ID: " CHANNEL_ID
echo ""

if [ -z "$CHANNEL_ID" ]; then
    echo -e "${RED}Error: Channel ID je povinný!${NC}"
    exit 1
fi

echo "═══════════════════════════════════════════════════════════════"
echo ""
echo -e "${YELLOW}KROK 5: Konfigurácia servera${NC}"
echo ""
read -p "Port pre bot server (default: 8080): " SERVER_PORT
SERVER_PORT=${SERVER_PORT:-8080}
echo ""

# Ulož konfiguráciu
cat > "$CONFIG_FILE" << EOF
{
  "bot_token": "$BOT_TOKEN",
  "signing_secret": "$SIGNING_SECRET",
  "channel_id": "$CHANNEL_ID",
  "server_port": $SERVER_PORT,
  "request_timeout": 300,
  "poll_interval": 1,
  "debug": false
}
EOF

chmod 600 "$CONFIG_FILE"

echo -e "${GREEN}✓${NC} Konfigurácia uložená do $CONFIG_FILE"
echo ""

echo "═══════════════════════════════════════════════════════════════"
echo ""
echo -e "${YELLOW}KROK 6: Inštalácia závislostí${NC}"
echo ""
echo "Inštalujem Python závislosti..."

if command -v pip3 &> /dev/null; then
    pip3 install --user flask slack-sdk 2>&1 | grep -E "(Successfully|already satisfied)" || true
    echo -e "${GREEN}✓${NC} Závislosti nainštalované"
else
    echo -e "${RED}Error: pip3 nie je nainštalovaný!${NC}"
    echo "Nainštaluj manuálne: pip3 install flask slack-sdk"
fi
echo ""

echo "═══════════════════════════════════════════════════════════════"
echo ""
echo -e "${YELLOW}KROK 7: ngrok setup${NC}"
echo ""
echo "Pre Slack Bot potrebuješ verejnú URL. Použijeme ngrok."
echo ""

if command -v ngrok &> /dev/null; then
    echo -e "${GREEN}✓${NC} ngrok je už nainštalovaný"
else
    echo -e "${YELLOW}⚠${NC} ngrok nie je nainštalovaný"
    echo ""
    echo "Inštalácia ngrok:"
    echo "1. Choď na: https://ngrok.com/download"
    echo "2. Stiahni ngrok pre Linux"
    echo "3. Rozbaľ: unzip ngrok-*.zip"
    echo "4. Presuň: sudo mv ngrok /usr/local/bin/"
    echo ""
    echo "Alebo použi snap:"
    echo "  sudo snap install ngrok"
    echo ""
    read -p "Stlač Enter keď máš ngrok nainštalovaný..."
fi
echo ""

echo "═══════════════════════════════════════════════════════════════"
echo ""
echo -e "${GREEN}✅ SETUP DOKONČENÝ!${NC}"
echo ""
echo "Ďalšie kroky:"
echo ""
echo "1. Spusti ngrok v novom termináli:"
echo -e "   ${BLUE}ngrok http $SERVER_PORT${NC}"
echo ""
echo "2. Skopíruj ngrok URL (https://xxxx.ngrok.io)"
echo ""
echo "3. Choď späť na https://api.slack.com/apps"
echo "   a nakonfiguruj:"
echo ""
echo "   a) Event Subscriptions:"
echo "      - Enable Events: ON"
echo "      - Request URL: https://YOUR_NGROK_URL/slack/events"
echo "      - Subscribe to bot events: message.im, app_mention"
echo ""
echo "   b) Interactivity & Shortcuts:"
echo "      - Interactivity: ON"
echo "      - Request URL: https://YOUR_NGROK_URL/slack/interactions"
echo ""
echo "4. Spusti bot server:"
echo -e "   ${BLUE}~/slack-notifier/start_server.sh${NC}"
echo ""
echo "5. Testuj:"
echo -e "   ${BLUE}~/slack-notifier/augment_ask.sh --question \"Test?\" --buttons \"Áno,Nie\"${NC}"
echo ""
echo "═══════════════════════════════════════════════════════════════"
echo ""
echo "Dokumentácia: ~/slack-notifier/BOT_SETUP_GUIDE.md"
echo ""
