#!/bin/bash
# Spustenie Slack Bot servera a request processora

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

SCRIPT_DIR="$HOME/slack-notifier"
PID_DIR="$HOME/.slack-bot"
SERVER_PID_FILE="$PID_DIR/server.pid"
PROCESSOR_PID_FILE="$PID_DIR/processor.pid"

mkdir -p "$PID_DIR"

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║           SLACK BOT - SPUSTENIE SERVEROV                     ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Skontroluj či už beží
if [ -f "$SERVER_PID_FILE" ]; then
    PID=$(cat "$SERVER_PID_FILE")
    if ps -p "$PID" > /dev/null 2>&1; then
        echo -e "${YELLOW}⚠${NC} Bot server už beží (PID: $PID)"
        echo "Ak chceš reštartovať, najprv zavolaj: ~/slack-notifier/stop_server.sh"
        exit 1
    else
        rm -f "$SERVER_PID_FILE"
    fi
fi

# Spusti bot server
echo -e "${GREEN}▶${NC} Spúšťam bot server..."
nohup python3 "$SCRIPT_DIR/slack_bot_server.py" > "$PID_DIR/logs/server.log" 2>&1 &
SERVER_PID=$!
echo $SERVER_PID > "$SERVER_PID_FILE"
echo -e "${GREEN}✓${NC} Bot server spustený (PID: $SERVER_PID)"
echo ""

# Počkaj chvíľu
sleep 2

# Skontroluj či beží
if ! ps -p "$SERVER_PID" > /dev/null 2>&1; then
    echo -e "${RED}✗${NC} Bot server zlyhal pri štarte!"
    echo "Pozri log: $PID_DIR/logs/server.log"
    rm -f "$SERVER_PID_FILE"
    exit 1
fi

# Spusti request processor
echo -e "${GREEN}▶${NC} Spúšťam request processor..."
nohup python3 "$SCRIPT_DIR/process_requests.py" > "$PID_DIR/logs/processor.log" 2>&1 &
PROCESSOR_PID=$!
echo $PROCESSOR_PID > "$PROCESSOR_PID_FILE"
echo -e "${GREEN}✓${NC} Request processor spustený (PID: $PROCESSOR_PID)"
echo ""

# Počkaj chvíľu
sleep 2

# Skontroluj či beží
if ! ps -p "$PROCESSOR_PID" > /dev/null 2>&1; then
    echo -e "${RED}✗${NC} Request processor zlyhal pri štarte!"
    echo "Pozri log: $PID_DIR/logs/processor.log"
    rm -f "$PROCESSOR_PID_FILE"
    # Zastav aj server
    kill "$SERVER_PID" 2>/dev/null || true
    rm -f "$SERVER_PID_FILE"
    exit 1
fi

echo "═══════════════════════════════════════════════════════════════"
echo ""
echo -e "${GREEN}✅ Servery úspešne spustené!${NC}"
echo ""
echo "Bot server PID:       $SERVER_PID"
echo "Request processor PID: $PROCESSOR_PID"
echo ""
echo "Logy:"
echo "  Server:    $PID_DIR/logs/server.log"
echo "  Processor: $PID_DIR/logs/processor.log"
echo ""
echo "Zastavenie:"
echo "  ~/slack-notifier/stop_server.sh"
echo ""
echo "Status:"
echo "  ps -p $SERVER_PID $PROCESSOR_PID"
echo ""
echo "═══════════════════════════════════════════════════════════════"
