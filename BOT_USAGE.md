# Slack Bot - Používanie

Návod ako používať Slack Bot pre obojsmernú komunikáciu.

## 🎯 Základné použitie

### Posielanie otázok

```bash
~/slack-notifier/augment_ask.sh \
  --question "Tvoja otázka?" \
  --buttons "Možnosť1,Možnosť2,Možnosť3" \
  --timeout 300
```

### Čítanie odpovede

Script vráti odpoveď na stdout:

```bash
RESPONSE=$(~/slack-notifier/augment_ask.sh --question "Pokračovať?" --buttons "Áno,Nie")
echo "Odpoveď: $RESPONSE"

if [ "$RESPONSE" = "Áno" ]; then
    echo "Pokračujem..."
else
    echo "Zastavujem..."
fi
```

### Exit kódy

- `0` - Odpoveď prijatá
- `1` - Timeout (žiadna odpoveď)
- `2` - Chyba (nesprávne parametre)

---

## 📝 Typy otázok

### 1. Áno/Nie otázky

Najjednoduchší typ - binárne rozhodnutie.

```bash
~/slack-notifier/augment_ask.sh \
  --question "Pokračovať s refaktoringom?" \
  --buttons "Áno,Nie"
```

**Na Slacku:**
```
🤖 Augment AI - Potrebujem vstup

Pokračovať s refaktoringom?

[Áno] [Nie]
```

### 2. Výber z možností

Viac ako 2 možnosti.

```bash
~/slack-notifier/augment_ask.sh \
  --question "Ktorý súbor upraviť?" \
  --buttons "TestFile1.scala,TestFile2.scala,TestFile3.scala,Žiadny"
```

**Na Slacku:**
```
🤖 Augment AI - Potrebujem vstup

Ktorý súbor upraviť?

[TestFile1.scala] [TestFile2.scala] [TestFile3.scala] [Žiadny]
```

### 3. Textový vstup

Pre voľný text (zatiaľ nie je plne implementované - použije sa modal).

```bash
~/slack-notifier/augment_ask.sh \
  --question "Zadaj názov nového súboru" \
  --type text
```

---

## ⚙️ Parametre

### --question, -q (povinné)

Otázka pre používateľa.

```bash
--question "Moja otázka?"
```

### --buttons, -b

Tlačidlá oddelené čiarkou. Povinné pre `type=buttons`.

```bash
--buttons "Áno,Nie"
--buttons "Option1,Option2,Option3"
```

**Limity:**
- Max 5 tlačidiel (Slack limit)
- Max 75 znakov na tlačidlo
- Použite krátke texty

### --type, -t

Typ vstupu. Default: `buttons`

```bash
--type buttons   # Tlačidlá (default)
--type text      # Textový vstup
--type form      # Formulár (budúce)
```

### --timeout

Timeout v sekundách. Default: 300 (5 minút)

```bash
--timeout 60     # 1 minúta
--timeout 300    # 5 minút
--timeout 600    # 10 minút
```

**Odporúčania:**
- Krátke otázky: 60-120s
- Normálne otázky: 300s (5 min)
- Komplexné otázky: 600s+ (10+ min)

---

## 🔄 Workflow

### 1. Augment AI zavolá augment_ask.sh

```bash
RESPONSE=$(~/slack-notifier/augment_ask.sh \
  --question "Vytvoriť nový test?" \
  --buttons "Áno,Nie" \
  --timeout 120)
```

### 2. Request sa vytvorí

Súbor: `~/.slack-bot/requests/req_XXXXX.json`

```json
{
  "request_id": "req_1699123456_12345",
  "question": "Vytvoriť nový test?",
  "type": "buttons",
  "buttons": "Áno,Nie",
  "timeout": 120,
  "created_at": "2024-11-05T10:30:00+01:00"
}
```

### 3. Request processor ho zachytí

- Číta `~/.slack-bot/requests/` každú sekundu
- Nájde nový request
- Pošle správu na Slack

### 4. Správa príde na Slack

Používateľ vidí interaktívnu správu s tlačidlami.

### 5. Používateľ klikne na tlačidlo

Slack pošle event na bot server.

### 6. Bot server uloží odpoveď

Súbor: `~/.slack-bot/responses/req_XXXXX.json`

```json
{
  "request_id": "req_1699123456_12345",
  "response": "Áno",
  "timestamp": "2024-11-05T10:30:15+01:00",
  "user_id": "U123456",
  "user_name": "sasi"
}
```

### 7. augment_ask.sh detekuje odpoveď

- Polling každú sekundu
- Nájde response súbor
- Vráti odpoveď

### 8. Cleanup

Oba súbory (request + response) sa vymažú.

---

## 💡 Best Practices

### 1. Krátke otázky

✅ **Dobre:**
```bash
--question "Pokračovať?"
--question "Vytvoriť test?"
--question "Ktorý súbor?"
```

❌ **Zle:**
```bash
--question "Chceš aby som vytvoril nový test súbor alebo upravil existujúci test súbor ktorý už existuje v projekte?"
```

### 2. Jasné tlačidlá

✅ **Dobre:**
```bash
--buttons "Áno,Nie"
--buttons "Pokračovať,Zastaviť"
--buttons "Nový,Existujúci,Zrušiť"
```

❌ **Zle:**
```bash
--buttons "Áno pokračuj,Nie nezačínaj,Možno neskôr"
```

### 3. Vhodný timeout

```bash
# Rýchle rozhodnutie
--timeout 60

# Normálne rozhodnutie
--timeout 300

# Potrebuje premyslieť
--timeout 600
```

### 4. Error handling

```bash
RESPONSE=$(~/slack-notifier/augment_ask.sh \
  --question "Pokračovať?" \
  --buttons "Áno,Nie" \
  --timeout 120)

EXIT_CODE=$?

if [ $EXIT_CODE -eq 0 ]; then
    echo "Odpoveď: $RESPONSE"
    if [ "$RESPONSE" = "Áno" ]; then
        # Pokračuj
    fi
elif [ $EXIT_CODE -eq 1 ]; then
    echo "Timeout - žiadna odpoveď"
    # Default akcia
elif [ $EXIT_CODE -eq 2 ]; then
    echo "Chyba v parametroch"
    exit 1
fi
```

---

## 🔍 Debugging

### Kontrola requestov

```bash
ls -la ~/.slack-bot/requests/
cat ~/.slack-bot/requests/req_*.json
```

### Kontrola responses

```bash
ls -la ~/.slack-bot/responses/
cat ~/.slack-bot/responses/req_*.json
```

### Logy

```bash
# Server log
tail -f ~/.slack-bot/logs/server.log

# Processor log
tail -f ~/.slack-bot/logs/processor.log

# Všetky logy
tail -f ~/.slack-bot/logs/*.log
```

### Test bez čakania

```bash
# Spusti v pozadí
~/slack-notifier/augment_ask.sh \
  --question "Test?" \
  --buttons "Áno,Nie" \
  --timeout 300 &

# Pozri request
cat ~/.slack-bot/requests/req_*.json

# Simuluj odpoveď (manuálne vytvor response)
REQUEST_ID=$(ls ~/.slack-bot/requests/ | grep req_ | sed 's/.json//')
cat > ~/.slack-bot/responses/${REQUEST_ID}.json << EOF
{
  "request_id": "$REQUEST_ID",
  "response": "Áno",
  "timestamp": "$(date -Iseconds)"
}
EOF
```

---

## 📊 Štatistiky

### Počet requestov

```bash
ls ~/.slack-bot/requests/ | wc -l
```

### Priemerný čas odpovede

Pozri logy:
```bash
grep "Response saved" ~/.slack-bot/logs/server.log
```

---

## 🚀 Pokročilé použitie

### Podmienené otázky

```bash
# Prvá otázka
RESPONSE1=$(~/slack-notifier/augment_ask.sh \
  --question "Vytvoriť test?" \
  --buttons "Áno,Nie")

if [ "$RESPONSE1" = "Áno" ]; then
    # Druhá otázka
    RESPONSE2=$(~/slack-notifier/augment_ask.sh \
      --question "Ktorý typ?" \
      --buttons "Unit,Integration,E2E")
    
    echo "Vytváram $RESPONSE2 test..."
fi
```

### Retry pri timeout

```bash
MAX_RETRIES=3
RETRY=0

while [ $RETRY -lt $MAX_RETRIES ]; do
    RESPONSE=$(~/slack-notifier/augment_ask.sh \
      --question "Pokračovať?" \
      --buttons "Áno,Nie" \
      --timeout 60)
    
    if [ $? -eq 0 ]; then
        echo "Odpoveď: $RESPONSE"
        break
    else
        RETRY=$((RETRY + 1))
        echo "Timeout, retry $RETRY/$MAX_RETRIES..."
    fi
done
```

### Paralelné otázky (NEODPORÚČANÉ)

```bash
# Môže spôsobiť zmätok!
~/slack-notifier/augment_ask.sh --question "Q1?" --buttons "A,B" &
~/slack-notifier/augment_ask.sh --question "Q2?" --buttons "C,D" &
wait
```

---

**Vytvoril:** Augment AI  
**Pre:** Sasi  
**Dátum:** 2024-11-05
