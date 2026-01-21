# Quick Start Guide - Slack Notifier

## 🚀 Rýchly štart (3 kroky)

### 1️⃣ Získaj Slack Webhook URL

1. Otvor: https://api.slack.com/apps
2. Klikni **"Create New App"** → **"From scratch"**
3. Zadaj názov (napr. "Notifier") a vyber workspace
4. V ľavom menu klikni **"Incoming Webhooks"**
5. Aktivuj **"Activate Incoming Webhooks"** (prepni na ON)
6. Klikni **"Add New Webhook to Workspace"**
7. Vyber kanál (napr. #general alebo vytvor nový #notifications)
8. **Skopíruj webhook URL** (začína `https://hooks.slack.com/services/...`)

### 2️⃣ Nakonfiguruj

```bash
~/slack-notifier/slack_notify.py --setup
```

Vlož webhook URL, ktoré si skopíroval.

### 3️⃣ Testuj

```bash
~/slack-notifier/slack_notify.py "Ahoj Sasi! Funguje to! 🎉"
```

Skontroluj Slack - mala by prísť notifikácia!

---

## 📝 Základné použitie

```bash
# Jednoduchá správa
~/slack-notifier/slack_notify.py "Úloha hotová!"

# S titulkom
~/slack-notifier/slack_notify.py "Build dokončený" --title "CI/CD"

# Farebné správy
~/slack-notifier/slack_notify.py "Úspech!" --color good      # zelená
~/slack-notifier/slack_notify.py "Pozor!" --color warning    # žltá
~/slack-notifier/slack_notify.py "Chyba!" --color danger     # červená
```

---

## 🤖 Pre Augment AI

Keď dokončím úlohu, použijem:

```bash
~/slack-notifier/augment_notify.sh completed "Názov úlohy"
```

Alebo:

```bash
~/slack-notifier/augment_notify.sh "Vlastná správa" "Titulok" "good"
```

---

## 🔧 Voliteľné: Vytvor alias

Pridaj do `~/.bashrc`:

```bash
alias slack-notify='~/slack-notifier/slack_notify.py'
```

Potom môžeš používať:

```bash
slack-notify "Správa"
```

---

## 📚 Viac informácií

Pozri `README.md` pre detailnú dokumentáciu a príklady.

---

## ❓ Problémy?

**Notifikácia neprišla?**
- Skontroluj, či si správne zadal webhook URL
- Skontroluj, či máš prístup k internetu
- Skús znova spustiť setup: `~/slack-notifier/slack_notify.py --setup`

**Permission denied?**
```bash
chmod +x ~/slack-notifier/slack_notify.py
```

**Python nenájdený?**
```bash
python3 --version  # Skontroluj, či máš Python 3
```
