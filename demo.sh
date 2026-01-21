#!/bin/bash
# Demo skript - ukazuje ako používať Slack Notifier

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║           SLACK NOTIFIER - DEMO                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Farby pre výstup
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}ℹ️  Toto je demo - ukazuje príkazy, ale neposiela skutočné notifikácie${NC}"
echo -e "${YELLOW}⚠️  Najprv musíš spustiť: ~/slack-notifier/slack_notify.py --setup${NC}"
echo ""
echo "═══════════════════════════════════════════════════════════════"
echo ""

# Príklad 1
echo -e "${GREEN}📝 Príklad 1: Jednoduchá notifikácia${NC}"
echo "Príkaz:"
echo "  ~/slack-notifier/slack_notify.py \"Úloha dokončená!\""
echo ""

# Príklad 2
echo -e "${GREEN}📝 Príklad 2: S titulkom${NC}"
echo "Príkaz:"
echo "  ~/slack-notifier/slack_notify.py \"Build úspešne dokončený\" --title \"CI/CD Pipeline\""
echo ""

# Príklad 3
echo -e "${GREEN}📝 Príklad 3: Farebné notifikácie${NC}"
echo "Príkazy:"
echo "  ~/slack-notifier/slack_notify.py \"Všetko OK\" --color good"
echo "  ~/slack-notifier/slack_notify.py \"Pozor!\" --color warning"
echo "  ~/slack-notifier/slack_notify.py \"Chyba!\" --color danger"
echo ""

# Príklad 4
echo -e "${GREEN}📝 Príklad 4: S dodatočnými poľami${NC}"
echo "Príkaz:"
cat << 'EOF'
  ~/slack-notifier/slack_notify.py "Deployment dokončený" \
    --title "Production" \
    --color good \
    --field "Verzia" "v2.0.0" \
    --field "Trvanie" "5m 30s" \
    --field "Server" "prod-01"
EOF
echo ""

# Príklad 5
echo -e "${GREEN}📝 Príklad 5: Použitie v skripte${NC}"
echo "Príkaz:"
cat << 'EOF'
  # Spusti príkaz a pošli notifikáciu podľa výsledku
  if make build; then
    ~/slack-notifier/slack_notify.py "Build úspešný" --color good
  else
    ~/slack-notifier/slack_notify.py "Build zlyhal" --color danger
  fi
EOF
echo ""

# Príklad 6
echo -e "${GREEN}📝 Príklad 6: Augment AI helper${NC}"
echo "Príkazy:"
echo "  ~/slack-notifier/augment_notify.sh completed \"Refaktoring kódu\""
echo "  ~/slack-notifier/augment_notify.sh started \"Nová feature\""
echo "  ~/slack-notifier/augment_notify.sh failed \"Build\" \"Syntax error\""
echo ""

echo "═══════════════════════════════════════════════════════════════"
echo ""
echo -e "${BLUE}🚀 Ďalšie kroky:${NC}"
echo ""
echo "1. Získaj Slack Webhook URL:"
echo "   https://api.slack.com/apps"
echo ""
echo "2. Spusti setup:"
echo "   ~/slack-notifier/slack_notify.py --setup"
echo ""
echo "3. Testuj:"
echo "   ~/slack-notifier/slack_notify.py \"Test správa! 🎉\""
echo ""
echo "4. Pozri dokumentáciu:"
echo "   cat ~/slack-notifier/QUICKSTART.md"
echo ""
echo "═══════════════════════════════════════════════════════════════"
