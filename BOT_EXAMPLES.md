# Slack Bot - Príklady použitia

Praktické príklady použitia Slack Bot v rôznych scenároch.

## 📚 Obsah

1. [Základné príklady](#základné-príklady)
2. [Augment AI scenáre](#augment-ai-scenáre)
3. [Pokročilé príklady](#pokročilé-príklady)
4. [Integrácia do skriptov](#integrácia-do-skriptov)

---

## Základné príklady

### Príklad 1: Jednoduchá Áno/Nie otázka

```bash
#!/bin/bash

RESPONSE=$(~/slack-notifier/augment_ask.sh \
  --question "Pokračovať s deploymentom?" \
  --buttons "Áno,Nie" \
  --timeout 120)

if [ "$RESPONSE" = "Áno" ]; then
    echo "Spúšťam deployment..."
    ./deploy.sh
else
    echo "Deployment zrušený"
fi
```

### Príklad 2: Výber z možností

```bash
#!/bin/bash

ENVIRONMENT=$(~/slack-notifier/augment_ask.sh \
  --question "Do ktorého prostredia deploynuť?" \
  --buttons "Development,Staging,Production" \
  --timeout 180)

echo "Deploying to: $ENVIRONMENT"
./deploy.sh --env "$ENVIRONMENT"
```

### Príklad 3: Timeout handling

```bash
#!/bin/bash

RESPONSE=$(~/slack-notifier/augment_ask.sh \
  --question "Schváliť zmeny?" \
  --buttons "Schváliť,Zamietnuť" \
  --timeout 60)

EXIT_CODE=$?

if [ $EXIT_CODE -eq 1 ]; then
    echo "Timeout - používam default: Zamietnuť"
    RESPONSE="Zamietnuť"
fi

echo "Rozhodnutie: $RESPONSE"
```

---

## Augment AI scenáre

### Scenár 1: Výber súboru na úpravu

```bash
#!/bin/bash

# Nájdi existujúce test súbory
TEST_FILES=$(find . -name "*Test.scala" | head -5 | tr '\n' ',' | sed 's/,$//')

SELECTED_FILE=$(~/slack-notifier/augment_ask.sh \
  --question "Ktorý test súbor upraviť?" \
  --buttons "$TEST_FILES,Vytvoriť nový" \
  --timeout 300)

if [ "$SELECTED_FILE" = "Vytvoriť nový" ]; then
    echo "Vytváram nový test súbor..."
else
    echo "Upravujem: $SELECTED_FILE"
fi
```

### Scenár 2: Potvrdenie refaktoringu

```bash
#!/bin/bash

echo "Analyzujem kód..."
# ... analýza ...

RESPONSE=$(~/slack-notifier/augment_ask.sh \
  --question "Našiel som 15 duplicitných funkcií. Refaktorovať?" \
  --buttons "Áno,Nie,Ukáž detaily" \
  --timeout 300)

case "$RESPONSE" in
    "Áno")
        echo "Spúšťam refaktoring..."
        ;;
    "Nie")
        echo "Refaktoring preskočený"
        ;;
    "Ukáž detaily")
        echo "Detaily duplicít:"
        # ... zobraz detaily ...
        ;;
esac
```

### Scenár 3: Výber stratégie testovania

```bash
#!/bin/bash

TEST_STRATEGY=$(~/slack-notifier/augment_ask.sh \
  --question "Aký typ testov vytvoriť?" \
  --buttons "Unit testy,Integration testy,Oba,Žiadne" \
  --timeout 180)

case "$TEST_STRATEGY" in
    "Unit testy")
        echo "Vytváram unit testy..."
        create_unit_tests
        ;;
    "Integration testy")
        echo "Vytváram integration testy..."
        create_integration_tests
        ;;
    "Oba")
        echo "Vytváram oba typy testov..."
        create_unit_tests
        create_integration_tests
        ;;
    "Žiadne")
        echo "Testy sa nevytvárajú"
        ;;
esac
```

### Scenár 4: Riešenie konfliktov

```bash
#!/bin/bash

# Detekuj konflikt
if git_has_conflicts; then
    RESOLUTION=$(~/slack-notifier/augment_ask.sh \
      --question "Git konflikt detekovaný! Ako vyriešiť?" \
      --buttons "Použiť moje zmeny,Použiť ich zmeny,Manuálne vyriešiť,Zrušiť" \
      --timeout 600)
    
    case "$RESOLUTION" in
        "Použiť moje zmeny")
            git checkout --ours .
            ;;
        "Použiť ich zmeny")
            git checkout --theirs .
            ;;
        "Manuálne vyriešiť")
            echo "Otváram editor..."
            # Počkaj na manuálne vyriešenie
            ;;
        "Zrušiť")
            git merge --abort
            ;;
    esac
fi
```

---

## Pokročilé príklady

### Príklad 1: Viacstupňový workflow

```bash
#!/bin/bash

# Krok 1: Typ úlohy
TASK_TYPE=$(~/slack-notifier/augment_ask.sh \
  --question "Aký typ úlohy?" \
  --buttons "Bug fix,Feature,Refactoring" \
  --timeout 120)

# Krok 2: Priorita
PRIORITY=$(~/slack-notifier/augment_ask.sh \
  --question "Priorita úlohy?" \
  --buttons "Vysoká,Stredná,Nízka" \
  --timeout 120)

# Krok 3: Potvrdenie
CONFIRM=$(~/slack-notifier/augment_ask.sh \
  --question "Začať prácu na: $TASK_TYPE (priorita: $PRIORITY)?" \
  --buttons "Áno,Nie" \
  --timeout 60)

if [ "$CONFIRM" = "Áno" ]; then
    echo "Začínam prácu..."
    start_work "$TASK_TYPE" "$PRIORITY"
fi
```

### Príklad 2: Retry s exponenciálnym backoff

```bash
#!/bin/bash

ask_with_retry() {
    local question="$1"
    local buttons="$2"
    local max_retries=3
    local timeout=60
    
    for i in $(seq 1 $max_retries); do
        RESPONSE=$(~/slack-notifier/augment_ask.sh \
          --question "$question (pokus $i/$max_retries)" \
          --buttons "$buttons" \
          --timeout $timeout)
        
        if [ $? -eq 0 ]; then
            echo "$RESPONSE"
            return 0
        fi
        
        # Exponenciálny backoff
        timeout=$((timeout * 2))
        echo "Timeout, zvyšujem timeout na ${timeout}s..." >&2
    done
    
    echo "FAILED"
    return 1
}

# Použitie
RESPONSE=$(ask_with_retry "Pokračovať?" "Áno,Nie")
echo "Finálna odpoveď: $RESPONSE"
```

### Príklad 3: Podmienené otázky

```bash
#!/bin/bash

# Prvá otázka
CREATE_TESTS=$(~/slack-notifier/augment_ask.sh \
  --question "Vytvoriť testy?" \
  --buttons "Áno,Nie")

if [ "$CREATE_TESTS" = "Áno" ]; then
    # Druhá otázka (len ak prvá bola Áno)
    TEST_TYPE=$(~/slack-notifier/augment_ask.sh \
      --question "Aký typ testov?" \
      --buttons "Unit,Integration,E2E")
    
    # Tretia otázka
    TEST_COVERAGE=$(~/slack-notifier/augment_ask.sh \
      --question "Požadované pokrytie?" \
      --buttons "80%,90%,100%")
    
    echo "Vytváram $TEST_TYPE testy s pokrytím $TEST_COVERAGE"
else
    echo "Testy sa nevytvárajú"
fi
```

### Príklad 4: Dynamické tlačidlá

```bash
#!/bin/bash

# Získaj zoznam vetiev
BRANCHES=$(git branch -r | grep -v HEAD | sed 's/origin\///' | head -5 | tr '\n' ',' | sed 's/,$//')

# Pridaj možnosť "Iná"
BRANCHES="$BRANCHES,Iná vetva"

SELECTED_BRANCH=$(~/slack-notifier/augment_ask.sh \
  --question "Do ktorej vetvy mergnúť?" \
  --buttons "$BRANCHES" \
  --timeout 180)

if [ "$SELECTED_BRANCH" = "Iná vetva" ]; then
    echo "Zadaj názov vetvy manuálne..."
else
    echo "Merging do: $SELECTED_BRANCH"
    git merge "origin/$SELECTED_BRANCH"
fi
```

---

## Integrácia do skriptov

### Príklad 1: CI/CD pipeline

```bash
#!/bin/bash
# deploy.sh

set -e

echo "Building application..."
./build.sh

echo "Running tests..."
./test.sh

# Pýtaj sa pred deploymentom
DEPLOY=$(~/slack-notifier/augment_ask.sh \
  --question "Build a testy úspešné. Deploynuť do production?" \
  --buttons "Áno,Nie,Staging najprv" \
  --timeout 300)

case "$DEPLOY" in
    "Áno")
        echo "Deploying to production..."
        ./deploy-prod.sh
        ;;
    "Staging najprv")
        echo "Deploying to staging..."
        ./deploy-staging.sh
        
        # Pýtaj sa znova po stagingu
        DEPLOY_PROD=$(~/slack-notifier/augment_ask.sh \
          --question "Staging deployment OK. Deploynuť do production?" \
          --buttons "Áno,Nie" \
          --timeout 300)
        
        if [ "$DEPLOY_PROD" = "Áno" ]; then
            ./deploy-prod.sh
        fi
        ;;
    "Nie")
        echo "Deployment cancelled"
        ;;
esac
```

### Príklad 2: Backup script

```bash
#!/bin/bash
# backup.sh

BACKUP_TYPE=$(~/slack-notifier/augment_ask.sh \
  --question "Aký typ zálohy vytvoriť?" \
  --buttons "Full,Incremental,Differential" \
  --timeout 120)

BACKUP_LOCATION=$(~/slack-notifier/augment_ask.sh \
  --question "Kam uložiť zálohu?" \
  --buttons "Local,S3,Both" \
  --timeout 120)

echo "Vytváram $BACKUP_TYPE backup do $BACKUP_LOCATION..."

case "$BACKUP_TYPE" in
    "Full")
        create_full_backup "$BACKUP_LOCATION"
        ;;
    "Incremental")
        create_incremental_backup "$BACKUP_LOCATION"
        ;;
    "Differential")
        create_differential_backup "$BACKUP_LOCATION"
        ;;
esac

# Notifikuj o dokončení
~/slack-notifier/augment_notify.sh completed "Backup dokončený: $BACKUP_TYPE -> $BACKUP_LOCATION"
```

### Príklad 3: Database migration

```bash
#!/bin/bash
# migrate.sh

echo "Analyzing migrations..."
PENDING_MIGRATIONS=$(count_pending_migrations)

if [ $PENDING_MIGRATIONS -gt 0 ]; then
    MIGRATE=$(~/slack-notifier/augment_ask.sh \
      --question "Našiel som $PENDING_MIGRATIONS pending migrácií. Spustiť?" \
      --buttons "Áno,Nie,Ukáž zoznam" \
      --timeout 300)
    
    if [ "$MIGRATE" = "Ukáž zoznam" ]; then
        list_migrations
        
        # Pýtaj sa znova
        MIGRATE=$(~/slack-notifier/augment_ask.sh \
          --question "Spustiť migrácie?" \
          --buttons "Áno,Nie" \
          --timeout 300)
    fi
    
    if [ "$MIGRATE" = "Áno" ]; then
        echo "Running migrations..."
        run_migrations
        
        ~/slack-notifier/augment_notify.sh completed "Database migrations dokončené ($PENDING_MIGRATIONS migrácií)"
    fi
fi
```

---

## 🎨 Formátovanie otázok

### Krátke a jasné

✅ **Dobre:**
```bash
--question "Pokračovať?"
--question "Ktorý súbor?"
--question "Vytvoriť test?"
```

❌ **Zle:**
```bash
--question "Chceš aby som pokračoval s touto úlohou alebo mám zastaviť?"
```

### Kontextové informácie

```bash
# Pridaj kontext do otázky
FILES_COUNT=15
--question "Našiel som $FILES_COUNT duplicitných súborov. Vymazať?"

ERRORS=5
--question "Build zlyhal s $ERRORS chybami. Opraviť automaticky?"
```

### Emoji v otázkach

```bash
--question "✅ Build úspešný! Deploynuť?"
--question "⚠️ Našiel som 10 warningov. Pokračovať?"
--question "❌ Testy zlyhali. Čo robiť?"
```

---

**Vytvoril:** Augment AI  
**Pre:** Sasi  
**Dátum:** 2024-11-05
