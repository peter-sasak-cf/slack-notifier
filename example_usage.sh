#!/bin/bash
# Príklady použitia Slack Notifier

# Základná notifikácia
~/slack-notifier/slack_notify.py "Ahoj zo Slack Notifier!"

# S titulkom
~/slack-notifier/slack_notify.py "Úloha dokončená" --title "Moja úloha"

# S farbou
~/slack-notifier/slack_notify.py "Úspech!" --color good
~/slack-notifier/slack_notify.py "Varovanie!" --color warning
~/slack-notifier/slack_notify.py "Chyba!" --color danger

# S poľami
~/slack-notifier/slack_notify.py "Build dokončený" \
  --title "CI/CD Pipeline" \
  --color good \
  --field "Verzia" "v1.0.0" \
  --field "Trvanie" "5m 30s" \
  --field "Status" "Success"

# Notifikácia po dokončení príkazu
echo "Spúšťam dlhú úlohu..."
sleep 3
~/slack-notifier/slack_notify.py "Dlhá úloha dokončená!" --color good

# Podmienená notifikácia
if [ $? -eq 0 ]; then
    ~/slack-notifier/slack_notify.py "Príkaz úspešný" --color good
else
    ~/slack-notifier/slack_notify.py "Príkaz zlyhal" --color danger
fi
