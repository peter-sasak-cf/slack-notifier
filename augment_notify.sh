#!/bin/bash
# Helper skript pre Augment AI na posielanie notifikácií

# Farby
COLOR_SUCCESS="good"
COLOR_WARNING="warning"
COLOR_ERROR="danger"
COLOR_INFO="#36a64f"

# Funkcia na posielanie notifikácií
augment_notify() {
    local message="$1"
    local title="${2:-Augment AI}"
    local color="${3:-$COLOR_SUCCESS}"
    
    ~/slack-notifier/slack_notify.py "$message" \
        --title "$title" \
        --color "$color" \
        --field "Čas" "$(date '+%Y-%m-%d %H:%M:%S')" \
        --field "Používateľ" "Sasi"
}

# Notifikácia o dokončení úlohy
task_completed() {
    local task_name="$1"
    augment_notify "Úloha dokončená: $task_name" "Augment AI - Hotovo" "$COLOR_SUCCESS"
}

# Notifikácia o chybe
task_failed() {
    local task_name="$1"
    local error_msg="${2:-Neznáma chyba}"
    augment_notify "Úloha zlyhala: $task_name\nChyba: $error_msg" "Augment AI - Chyba" "$COLOR_ERROR"
}

# Notifikácia o začatí úlohy
task_started() {
    local task_name="$1"
    augment_notify "Začínam úlohu: $task_name" "Augment AI - Štart" "$COLOR_INFO"
}

# Ak je skript spustený priamo
if [ "$1" == "completed" ]; then
    task_completed "${2:-Úloha}"
elif [ "$1" == "failed" ]; then
    task_failed "${2:-Úloha}" "$3"
elif [ "$1" == "started" ]; then
    task_started "${2:-Úloha}"
else
    # Základná notifikácia
    augment_notify "${1:-Augment AI dokončil prácu}" "${2:-Augment AI}" "${3:-$COLOR_SUCCESS}"
fi
