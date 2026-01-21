#!/bin/bash
"""
Augment Ask - Wrapper pre posielanie otázok na Slack a čakanie na odpoveď
"""

# Farby
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Konfigurácia
CONFIG_DIR="$HOME/.slack-bot"
REQUESTS_DIR="$CONFIG_DIR/requests"
RESPONSES_DIR="$CONFIG_DIR/responses"

# Vytvor adresáre ak neexistujú
mkdir -p "$REQUESTS_DIR" "$RESPONSES_DIR"

# Defaultné hodnoty
QUESTION=""
BUTTONS=""
TYPE="buttons"
TIMEOUT=300
FIELDS=""

# Parse argumenty
while [[ $# -gt 0 ]]; do
    case $1 in
        --question|-q)
            QUESTION="$2"
            shift 2
            ;;
        --buttons|-b)
            BUTTONS="$2"
            shift 2
            ;;
        --type|-t)
            TYPE="$2"
            shift 2
            ;;
        --timeout)
            TIMEOUT="$2"
            shift 2
            ;;
        --fields|-f)
            FIELDS="$2"
            shift 2
            ;;
        --help|-h)
            cat << EOF
Usage: augment_ask.sh [OPTIONS]

Pošle otázku na Slack a čaká na odpoveď od používateľa.

Options:
  --question, -q TEXT     Otázka pre používateľa (povinné)
  --buttons, -b TEXT      Tlačidlá oddelené čiarkou (napr. "Áno,Nie")
  --type, -t TYPE         Typ vstupu: buttons, text, form (default: buttons)
  --timeout SECONDS       Timeout v sekundách (default: 300)
  --fields, -f TEXT       Polia pre formulár (len pre type=form)
  --help, -h              Zobraz túto nápovedu

Examples:
  # Áno/Nie otázka
  augment_ask.sh --question "Pokračovať?" --buttons "Áno,Nie"
  
  # Výber z možností
  augment_ask.sh --question "Ktorý súbor?" --buttons "file1.scala,file2.scala,file3.scala"
  
  # Textový vstup
  augment_ask.sh --question "Zadaj názov súboru" --type text
  
  # S timeoutom
  augment_ask.sh --question "Rýchle rozhodnutie?" --buttons "Áno,Nie" --timeout 60

Exit codes:
  0 - Odpoveď prijatá
  1 - Timeout
  2 - Chyba
EOF
            exit 0
            ;;
        *)
            echo -e "${RED}Error: Unknown option $1${NC}" >&2
            echo "Use --help for usage information" >&2
            exit 2
            ;;
    esac
done

# Validácia
if [ -z "$QUESTION" ]; then
    echo -e "${RED}Error: --question is required${NC}" >&2
    echo "Use --help for usage information" >&2
    exit 2
fi

if [ "$TYPE" = "buttons" ] && [ -z "$BUTTONS" ]; then
    echo -e "${RED}Error: --buttons is required for type=buttons${NC}" >&2
    exit 2
fi

# Vytvor request ID
REQUEST_ID="req_$(date +%s)_$$"

# Vytvor request súbor
REQUEST_FILE="$REQUESTS_DIR/${REQUEST_ID}.json"

cat > "$REQUEST_FILE" << EOF
{
  "request_id": "$REQUEST_ID",
  "question": "$QUESTION",
  "type": "$TYPE",
  "buttons": "$BUTTONS",
  "fields": "$FIELDS",
  "timeout": $TIMEOUT,
  "created_at": "$(date -Iseconds)",
  "pid": $$
}
EOF

echo -e "${GREEN}✓${NC} Request created: $REQUEST_ID" >&2
echo -e "${YELLOW}⏳${NC} Waiting for response (timeout: ${TIMEOUT}s)..." >&2

# Čakaj na odpoveď
RESPONSE_FILE="$RESPONSES_DIR/${REQUEST_ID}.json"
START_TIME=$(date +%s)

while true; do
    # Skontroluj či existuje odpoveď
    if [ -f "$RESPONSE_FILE" ]; then
        # Prečítaj odpoveď
        if command -v jq &> /dev/null; then
            RESPONSE=$(jq -r '.response' "$RESPONSE_FILE" 2>/dev/null)
        else
            # Fallback bez jq
            RESPONSE=$(grep -o '"response"[[:space:]]*:[[:space:]]*"[^"]*"' "$RESPONSE_FILE" | cut -d'"' -f4)
        fi
        
        echo -e "${GREEN}✓${NC} Response received: $RESPONSE" >&2
        
        # Vyčisti súbory
        rm -f "$REQUEST_FILE" "$RESPONSE_FILE"
        rm -f "$REQUESTS_DIR/${REQUEST_ID}.processing"
        
        # Vráť odpoveď
        echo "$RESPONSE"
        exit 0
    fi
    
    # Skontroluj timeout
    CURRENT_TIME=$(date +%s)
    ELAPSED=$((CURRENT_TIME - START_TIME))
    
    if [ $ELAPSED -ge $TIMEOUT ]; then
        echo -e "${RED}✗${NC} Timeout! No response received after ${TIMEOUT}s" >&2
        
        # Vyčisti súbory
        rm -f "$REQUEST_FILE"
        rm -f "$REQUESTS_DIR/${REQUEST_ID}.processing"
        
        echo "TIMEOUT"
        exit 1
    fi
    
    # Zobraz progress každých 10 sekúnd
    if [ $((ELAPSED % 10)) -eq 0 ] && [ $ELAPSED -gt 0 ]; then
        REMAINING=$((TIMEOUT - ELAPSED))
        echo -e "${YELLOW}⏳${NC} Still waiting... (${REMAINING}s remaining)" >&2
    fi
    
    # Čakaj 1 sekundu
    sleep 1
done
