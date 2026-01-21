#!/bin/bash
# Zastavenie Slack Bot servera a request processora

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

PID_DIR="$HOME/.slack-bot"
SERVER_PID_FILE="$PID_DIR/server.pid"
PROCESSOR_PID_FILE="$PID_DIR/processor.pid"

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║           SLACK BOT - ZASTAVENIE SERVEROV                    ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

STOPPED=0

# Zastav bot server
if [ -f "$SERVER_PID_FILE" ]; then
    PID=$(cat "$SERVER_PID_FILE")
    if ps -p "$PID" > /dev/null 2>&1; then
        echo -e "${YELLOW}⏹${NC} Zastavujem bot server (PID: $PID)..."
        kill "$PID"
        sleep 1
        
        # Force kill ak stále beží
        if ps -p "$PID" > /dev/null 2>&1; then
            echo -e "${YELLOW}⚠${NC} Force killing..."
            kill -9 "$PID" 2>/dev/null || true
        fi
        
        echo -e "${GREEN}✓${NC} Bot server zastavený"
        STOPPED=1
    else
        echo -e "${YELLOW}⚠${NC} Bot server nebeží"
    fi
    rm -f "$SERVER_PID_FILE"
else
    echo -e "${YELLOW}⚠${NC} Bot server PID súbor nenájdený"
fi

echo ""

# Zastav request processor
if [ -f "$PROCESSOR_PID_FILE" ]; then
    PID=$(cat "$PROCESSOR_PID_FILE")
    if ps -p "$PID" > /dev/null 2>&1; then
        echo -e "${YELLOW}⏹${NC} Zastavujem request processor (PID: $PID)..."
        kill "$PID"
        sleep 1
        
        # Force kill ak stále beží
        if ps -p "$PID" > /dev/null 2>&1; then
            echo -e "${YELLOW}⚠${NC} Force killing..."
            kill -9 "$PID" 2>/dev/null || true
        fi
        
        echo -e "${GREEN}✓${NC} Request processor zastavený"
        STOPPED=1
    else
        echo -e "${YELLOW}⚠${NC} Request processor nebeží"
    fi
    rm -f "$PROCESSOR_PID_FILE"
else
    echo -e "${YELLOW}⚠${NC} Request processor PID súbor nenájdený"
fi

echo ""

if [ $STOPPED -eq 1 ]; then
    echo -e "${GREEN}✅ Servery zastavené${NC}"
else
    echo -e "${YELLOW}ℹ️  Žiadne servery nebežali${NC}"
fi

echo ""
