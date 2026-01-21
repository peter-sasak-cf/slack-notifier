# Slack Notifier

Jednoduchý Python program na posielanie notifikácií na Slack z príkazového riadku.

## Inštalácia

### 1. Vytvor Slack Webhook

1. Choď na https://api.slack.com/apps
2. Vytvor novú aplikáciu alebo vyber existujúcu
3. V sekcii "Incoming Webhooks" aktivuj webhooky
4. Klikni na "Add New Webhook to Workspace"
5. Vyber kanál, kam chceš dostávať notifikácie
6. Skopíruj webhook URL (začína `https://hooks.slack.com/...`)

### 2. Nakonfiguruj program

Spusti setup:

```bash
~/slack-notifier/slack_notify.py --setup
```

Zadaj svoj Slack webhook URL. Konfigurácia sa uloží do `~/.slack-notifier/config.json`.

### 3. (Voliteľné) Pridaj do PATH

Pre jednoduchšie používanie môžeš vytvoriť symlink:

```bash
sudo ln -s ~/slack-notifier/slack_notify.py /usr/local/bin/slack-notify
```

Alebo pridaj do `~/.bashrc` alebo `~/.zshrc`:

```bash
export PATH="$HOME/slack-notifier:$PATH"
alias slack-notify='~/slack-notifier/slack_notify.py'
```

## Použitie

### Základné použitie

```bash
~/slack-notifier/slack_notify.py "Úloha dokončená!"
```

### S titulkom

```bash
~/slack-notifier/slack_notify.py "Build úspešne dokončený" --title "CI/CD Pipeline"
```

### S farbou

```bash
# Zelená (úspech)
~/slack-notifier/slack_notify.py "Všetko OK" --color good

# Žltá (varovanie)
~/slack-notifier/slack_notify.py "Pozor!" --color warning

# Červená (chyba)
~/slack-notifier/slack_notify.py "Chyba!" --color danger

# Vlastná farba (hex)
~/slack-notifier/slack_notify.py "Info" --color "#0000FF"
```

### S dodatočnými poľami

```bash
~/slack-notifier/slack_notify.py "Úloha hotová" \
  --field "Trvanie" "5 minút" \
  --field "Status" "Úspech" \
  --field "Server" "production-01"
```

### Kombinácia všetkého

```bash
~/slack-notifier/slack_notify.py "Deployment dokončený" \
  --title "Production Deployment" \
  --color good \
  --field "Verzia" "v2.3.1" \
  --field "Trvanie" "3m 45s" \
  --field "Autor" "Sasi"
```

## Použitie v skriptoch

### Bash skript

```bash
#!/bin/bash

# Spusti dlhú úlohu
./long_running_task.sh

# Pošli notifikáciu po dokončení
if [ $? -eq 0 ]; then
    ~/slack-notifier/slack_notify.py "Úloha úspešne dokončená" --color good
else
    ~/slack-notifier/slack_notify.py "Úloha zlyhala!" --color danger
fi
```

### Python skript

```python
import subprocess
import sys

def notify_slack(message, **kwargs):
    """Helper funkcia na posielanie Slack notifikácií"""
    cmd = [os.path.expanduser("~/slack-notifier/slack_notify.py"), message]
    
    if 'title' in kwargs:
        cmd.extend(['--title', kwargs['title']])
    if 'color' in kwargs:
        cmd.extend(['--color', kwargs['color']])
    
    subprocess.run(cmd)

# Použitie
try:
    # Tvoja úloha
    do_something()
    notify_slack("Úloha dokončená!", color="good")
except Exception as e:
    notify_slack(f"Chyba: {str(e)}", color="danger")
```

### Notifikácia po dokončení príkazu

```bash
# Spusti príkaz a pošli notifikáciu po dokončení
make build && ~/slack-notifier/slack_notify.py "Build hotový!" --color good || ~/slack-notifier/slack_notify.py "Build zlyhal!" --color danger
```

## Príklady pre Augment AI

Keď Augment AI dokončí úlohu, môže poslať notifikáciu:

```bash
~/slack-notifier/slack_notify.py "Augment AI dokončil úlohu" \
  --title "AI Assistant" \
  --color good \
  --field "Úloha" "Refaktoring kódu" \
  --field "Čas" "$(date '+%H:%M:%S')"
```

## Konfigurácia

Konfiguračný súbor je uložený v `~/.slack-notifier/config.json`:

```json
{
  "webhook_url": "https://hooks.slack.com/services/YOUR/WEBHOOK/URL"
}
```

Pre zmenu webhook URL môžeš buď:
- Spustiť `~/slack-notifier/slack_notify.py --setup` znova
- Editovať súbor `~/.slack-notifier/config.json` manuálne

## Riešenie problémov

### "Config file not found"

Spusti setup:
```bash
~/slack-notifier/slack_notify.py --setup
```

### "Permission denied"

Uisti sa, že skript má execute práva:
```bash
chmod +x ~/slack-notifier/slack_notify.py
```

### Testovanie

Otestuj, či notifikácie fungujú:
```bash
~/slack-notifier/slack_notify.py "Test notifikácia" --title "Test"
```

## Požiadavky

- Python 3.6+
- Žiadne externé závislosti (používa len štandardnú knižnicu)
- Linux/Unix systém

## Licencia

Free to use.
