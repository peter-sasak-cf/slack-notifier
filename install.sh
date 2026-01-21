#!/bin/bash
# Inštalačný skript pre Slack Notifier

set -e

echo "=== Slack Notifier - Inštalácia ==="
echo ""

# Skontroluj Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 nie je nainštalovaný!"
    echo "Nainštaluj Python 3 a skús znova."
    exit 1
fi

PYTHON_VERSION=$(python3 --version | cut -d' ' -f2 | cut -d'.' -f1,2)
echo "✓ Python 3 nájdený (verzia: $PYTHON_VERSION)"

# Nastav execute práva
chmod +x ~/slack-notifier/slack_notify.py
echo "✓ Execute práva nastavené"

# Ponúkni vytvorenie aliasu
echo ""
echo "Chceš pridať alias 'slack-notify' do ~/.bashrc? (y/n)"
read -r response

if [[ "$response" =~ ^[Yy]$ ]]; then
    # Skontroluj, či alias už existuje
    if grep -q "alias slack-notify=" ~/.bashrc; then
        echo "⚠ Alias už existuje v ~/.bashrc"
    else
        echo "" >> ~/.bashrc
        echo "# Slack Notifier alias" >> ~/.bashrc
        echo "alias slack-notify='~/slack-notifier/slack_notify.py'" >> ~/.bashrc
        echo "✓ Alias pridaný do ~/.bashrc"
        echo "  Spusti: source ~/.bashrc"
    fi
fi

echo ""
echo "=== Inštalácia dokončená! ==="
echo ""
echo "Ďalšie kroky:"
echo "1. Spusti setup: ~/slack-notifier/slack_notify.py --setup"
echo "2. Zadaj svoj Slack webhook URL"
echo "3. Testuj: ~/slack-notifier/slack_notify.py 'Test správa'"
echo ""
echo "Pre viac informácií pozri: ~/slack-notifier/README.md"
