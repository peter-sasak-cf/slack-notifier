# Integračný návod - Slack Notifier s Augment AI

Tento dokument popisuje, ako môže Augment AI automaticky posielať notifikácie na Slack.

## 🤖 Pre Augment AI

### Základné použitie

Keď dokončím úlohu pre Sasiho, môžem poslať notifikáciu:

```bash
~/slack-notifier/augment_notify.sh completed "Refaktoring KPI modulu"
```

### Typy notifikácií

#### 1. Úloha dokončená (zelená)
```bash
~/slack-notifier/augment_notify.sh completed "Názov úlohy"
```

#### 2. Úloha začatá (modrá)
```bash
~/slack-notifier/augment_notify.sh started "Názov úlohy"
```

#### 3. Úloha zlyhala (červená)
```bash
~/slack-notifier/augment_notify.sh failed "Názov úlohy" "Popis chyby"
```

#### 4. Vlastná notifikácia
```bash
~/slack-notifier/augment_notify.sh "Vlastná správa" "Titulok" "good"
```

### Príklady pre rôzne scenáre

#### Build a testy
```bash
# Začiatok
~/slack-notifier/augment_notify.sh started "SBT build a testy"

# Po úspechu
~/slack-notifier/augment_notify.sh completed "SBT build - všetky testy prešli"

# Po chybe
~/slack-notifier/augment_notify.sh failed "SBT build" "3 testy zlyhali"
```

#### Refaktoring
```bash
~/slack-notifier/augment_notify.sh completed "Refaktoring KpiDataSource - 15 súborov upravených"
```

#### Analýza kódu
```bash
~/slack-notifier/augment_notify.sh completed "Analýza breed KPI - report vytvorený v augment/002_breed_analysis/"
```

#### Dlhé úlohy
```bash
# Na začiatku
~/slack-notifier/augment_notify.sh started "Migrácia databázy"

# Priebežný update
~/slack-notifier/slack_notify.py "Migrácia: 50% hotovo" \
  --title "Augment AI - Progress" \
  --color warning \
  --field "Spracované" "500/1000 záznamov"

# Na konci
~/slack-notifier/augment_notify.sh completed "Migrácia databázy - 1000 záznamov"
```

### Integrácia s bash skriptami

```bash
#!/bin/bash

# Notifikuj začiatok
~/slack-notifier/augment_notify.sh started "Automatický build"

# Spusti úlohu
if sbt test; then
    # Úspech
    ~/slack-notifier/augment_notify.sh completed "Build a testy úspešné"
else
    # Chyba
    ~/slack-notifier/augment_notify.sh failed "Build" "Pozri logy pre detaily"
fi
```

### Pokročilé použitie

#### S dodatočnými informáciami
```bash
~/slack-notifier/slack_notify.py "Deployment dokončený" \
  --title "Augment AI - Production Deploy" \
  --color good \
  --field "Verzia" "v2.3.1" \
  --field "Trvanie" "5m 30s" \
  --field "Zmeny" "15 súborov" \
  --field "Testy" "✓ 127 passed" \
  --field "Používateľ" "Sasi"
```

#### Podmienené notifikácie
```bash
# Pošli notifikáciu len ak trvalo dlhšie ako 5 minút
START_TIME=$(date +%s)
# ... vykonaj úlohu ...
END_TIME=$(date +%s)
DURATION=$((END_TIME - START_TIME))

if [ $DURATION -gt 300 ]; then
    ~/slack-notifier/augment_notify.sh completed "Dlhá úloha dokončená (${DURATION}s)"
fi
```

## 👤 Pre Sasiho

### Ako to nastaviť

1. **Získaj Slack Webhook URL**
   - Choď na https://api.slack.com/apps
   - Vytvor novú aplikáciu
   - Aktivuj "Incoming Webhooks"
   - Pridaj webhook do workspace
   - Skopíruj URL

2. **Nakonfiguruj**
   ```bash
   ~/slack-notifier/slack_notify.py --setup
   ```

3. **Otestuj**
   ```bash
   ~/slack-notifier/test_notification.sh
   ```

### Ako to vypnúť/zapnúť

#### Dočasne vypnúť
Premenuj konfiguračný súbor:
```bash
mv ~/.slack-notifier/config.json ~/.slack-notifier/config.json.disabled
```

#### Zapnúť späť
```bash
mv ~/.slack-notifier/config.json.disabled ~/.slack-notifier/config.json
```

### Zmena kanála

Ak chceš posielať notifikácie do iného kanála:
1. Vytvor nový webhook pre iný kanál
2. Spusti setup znova: `~/slack-notifier/slack_notify.py --setup`

### Viacero kanálov

Môžeš mať rôzne konfigurácie:
```bash
# Vytvor konfiguráciu pre production
~/slack-notifier/slack_notify.py --setup
# Ulož do ~/.slack-notifier/config-prod.json

# Použitie
~/slack-notifier/slack_notify.py "Správa" --config ~/.slack-notifier/config-prod.json
```

## 🔔 Príklady notifikácií

### Ako to vyzerá v Slacku

```
┌─────────────────────────────────────────┐
│ 🤖 Augment AI - Hotovo                  │
├─────────────────────────────────────────┤
│ Úloha dokončená: Refaktoring KPI modulu │
│                                         │
│ Čas: 2024-11-04 18:15:30               │
│ Používateľ: Sasi                       │
│                                         │
│ Slack Notifier • 18:15                 │
└─────────────────────────────────────────┘
```

### S dodatočnými poľami

```
┌─────────────────────────────────────────┐
│ 🤖 Augment AI - Production Deploy       │
├─────────────────────────────────────────┤
│ Deployment dokončený                    │
│                                         │
│ Verzia: v2.3.1    Trvanie: 5m 30s     │
│ Zmeny: 15 súborov Testy: ✓ 127 passed │
│ Používateľ: Sasi                       │
│                                         │
│ Slack Notifier • 18:20                 │
└─────────────────────────────────────────┘
```

## 🛠️ Riešenie problémov

### Notifikácia neprišla

1. Skontroluj konfiguráciu:
   ```bash
   cat ~/.slack-notifier/config.json
   ```

2. Skontroluj webhook URL:
   - Musí začínať `https://hooks.slack.com/`
   - Musí byť platný

3. Skontroluj pripojenie:
   ```bash
   curl -X POST -H 'Content-type: application/json' \
     --data '{"text":"Test"}' \
     YOUR_WEBHOOK_URL
   ```

### Permission denied

```bash
chmod +x ~/slack-notifier/slack_notify.py
chmod +x ~/slack-notifier/augment_notify.sh
```

### Python nenájdený

Skontroluj Python 3:
```bash
python3 --version
which python3
```

## 📊 Štatistiky a monitoring

Môžeš sledovať, koľko notifikácií bolo odoslaných:

```bash
# Vytvor log súbor
echo "$(date): Notifikácia odoslaná" >> ~/.slack-notifier/notifications.log
```

Alebo upraviť `augment_notify.sh` aby logoval:

```bash
# Pridaj do augment_notify.sh
echo "$(date '+%Y-%m-%d %H:%M:%S') - $1 - $2" >> ~/.slack-notifier/notifications.log
```

## 🎯 Best Practices

1. **Neposielaj príliš veľa notifikácií** - len dôležité udalosti
2. **Používaj správne farby** - good (zelená), warning (žltá), danger (červená)
3. **Pridávaj kontext** - používaj polia pre dodatočné informácie
4. **Testuj najprv** - pred produkčným použitím otestuj
5. **Loguj** - veď si záznamy o odoslaných notifikáciách

## 📝 Poznámky

- Program používa len Python 3 štandardnú knižnicu
- Žiadne externé závislosti
- Webhook URL je uložené bezpečne (práva 600)
- Funguje na všetkých Linux/Unix systémoch
- Môže byť použitý v CI/CD pipeline

---

**Vytvorené:** 2024-11-04  
**Autor:** Augment AI  
**Pre:** Sasi
