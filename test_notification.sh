#!/bin/bash
# Test skript - pošle testovaciu notifikáciu na Slack

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║           SLACK NOTIFIER - TEST                              ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Skontroluj, či je nakonfigurovaný
if [ ! -f ~/.slack-notifier/config.json ]; then
    echo "❌ Konfigurácia nenájdená!"
    echo ""
    echo "Najprv spusti setup:"
    echo "  ~/slack-notifier/slack_notify.py --setup"
    echo ""
    exit 1
fi

echo "✓ Konfigurácia nájdená"
echo ""
echo "Posielam testovacie notifikácie..."
echo ""

# Test 1: Základná notifikácia
echo "📤 Test 1: Základná notifikácia"
~/slack-notifier/slack_notify.py "Test notifikácia zo Slack Notifier! 🎉"
echo ""

# Test 2: S titulkom a farbou
echo "📤 Test 2: S titulkom (zelená)"
~/slack-notifier/slack_notify.py "Všetko funguje správne!" \
  --title "Test - Úspech" \
  --color good
echo ""

# Test 3: Varovanie
echo "📤 Test 3: Varovanie (žltá)"
~/slack-notifier/slack_notify.py "Toto je testovacia varovná správa" \
  --title "Test - Varovanie" \
  --color warning
echo ""

# Test 4: S poľami
echo "📤 Test 4: S dodatočnými poľami"
~/slack-notifier/slack_notify.py "Test s dodatočnými informáciami" \
  --title "Test - Detaily" \
  --color good \
  --field "Používateľ" "Sasi" \
  --field "Čas" "$(date '+%H:%M:%S')" \
  --field "Systém" "$(uname -s)" \
  --field "Status" "✓ OK"
echo ""

echo "═══════════════════════════════════════════════════════════════"
echo "✅ Testy dokončené!"
echo ""
echo "Skontroluj Slack - mali by prísť 4 notifikácie."
echo "═══════════════════════════════════════════════════════════════"
