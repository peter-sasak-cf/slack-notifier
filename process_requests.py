#!/usr/bin/env python3
"""
Request Processor - Číta requesty a posiela ich na Slack
"""

import json
import time
import sys
from pathlib import Path
from datetime import datetime
import os

# Slack SDK
try:
    from slack_sdk import WebClient
    from slack_sdk.errors import SlackApiError
except ImportError:
    print("Error: slack_sdk not installed!", file=sys.stderr)
    print("Install with: pip3 install slack-sdk", file=sys.stderr)
    sys.exit(1)

# Konfigurácia
CONFIG_DIR = Path.home() / '.slack-bot'
CONFIG_FILE = CONFIG_DIR / 'config.json'
REQUESTS_DIR = CONFIG_DIR / 'requests'
RESPONSES_DIR = CONFIG_DIR / 'responses'
LOGS_DIR = CONFIG_DIR / 'logs'

def log_message(message, level="INFO"):
    """Loguje správu"""
    timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    log_file = LOGS_DIR / f"processor_{datetime.now().strftime('%Y%m%d')}.log"
    
    with open(log_file, 'a') as f:
        f.write(f"[{timestamp}] [{level}] {message}\n")
    
    print(f"[{timestamp}] [{level}] {message}")

def load_config():
    """Načíta konfiguráciu"""
    if not CONFIG_FILE.exists():
        log_message(f"Config file not found at {CONFIG_FILE}", "ERROR")
        sys.exit(1)
    
    with open(CONFIG_FILE) as f:
        return json.load(f)

def send_interactive_message(slack_client, channel, request_id, question, buttons):
    """Pošle interaktívnu správu s tlačidlami"""
    
    # Vytvor tlačidlá
    button_elements = []
    for i, button_text in enumerate(buttons):
        button_elements.append({
            "type": "button",
            "text": {
                "type": "plain_text",
                "text": button_text,
                "emoji": True
            },
            "value": request_id,
            "action_id": f"response_{request_id}_{i}"
        })
    
    # Vytvor bloky
    blocks = [
        {
            "type": "header",
            "text": {
                "type": "plain_text",
                "text": "🤖 Augment AI - Potrebujem vstup",
                "emoji": True
            }
        },
        {
            "type": "section",
            "text": {
                "type": "mrkdwn",
                "text": f"*{question}*"
            }
        },
        {
            "type": "actions",
            "elements": button_elements
        },
        {
            "type": "context",
            "elements": [
                {
                    "type": "mrkdwn",
                    "text": f"Request ID: `{request_id}` | Timeout: 5 minút"
                }
            ]
        }
    ]
    
    try:
        response = slack_client.chat_postMessage(
            channel=channel,
            blocks=blocks,
            text=f"Augment AI: {question}"  # Fallback text
        )
        
        log_message(f"Message sent for request {request_id}")
        return response
        
    except SlackApiError as e:
        log_message(f"Error sending message: {e.response['error']}", "ERROR")
        return None

def send_text_input_message(slack_client, channel, request_id, question):
    """Pošle správu s možnosťou textového vstupu (cez modal)"""
    
    # Pre textový vstup použijeme tlačidlo, ktoré otvorí modal
    blocks = [
        {
            "type": "header",
            "text": {
                "type": "plain_text",
                "text": "🤖 Augment AI - Potrebujem textový vstup",
                "emoji": True
            }
        },
        {
            "type": "section",
            "text": {
                "type": "mrkdwn",
                "text": f"*{question}*"
            }
        },
        {
            "type": "actions",
            "elements": [
                {
                    "type": "button",
                    "text": {
                        "type": "plain_text",
                        "text": "📝 Zadať odpoveď",
                        "emoji": True
                    },
                    "value": request_id,
                    "action_id": f"open_modal_{request_id}"
                }
            ]
        },
        {
            "type": "context",
            "elements": [
                {
                    "type": "mrkdwn",
                    "text": f"Request ID: `{request_id}`"
                }
            ]
        }
    ]
    
    try:
        response = slack_client.chat_postMessage(
            channel=channel,
            blocks=blocks,
            text=f"Augment AI: {question}"
        )
        
        log_message(f"Text input message sent for request {request_id}")
        return response
        
    except SlackApiError as e:
        log_message(f"Error sending message: {e.response['error']}", "ERROR")
        return None

def process_request_file(slack_client, channel, request_file):
    """Spracuje jeden request súbor"""
    try:
        with open(request_file) as f:
            request_data = json.load(f)
        
        request_id = request_file.stem
        question = request_data.get('question', 'Otázka')
        request_type = request_data.get('type', 'buttons')
        
        log_message(f"Processing request {request_id}: {question}")
        
        if request_type == 'buttons':
            buttons = request_data.get('buttons', '').split(',')
            send_interactive_message(slack_client, channel, request_id, question, buttons)
        elif request_type == 'text':
            send_text_input_message(slack_client, channel, request_id, question)
        else:
            log_message(f"Unknown request type: {request_type}", "WARNING")
        
        # Označ ako spracované (premenuj)
        processed_file = request_file.with_suffix('.processing')
        request_file.rename(processed_file)
        
        log_message(f"Request {request_id} marked as processing")
        
    except Exception as e:
        log_message(f"Error processing request {request_file}: {e}", "ERROR")

def cleanup_old_files():
    """Vyčistí staré spracované súbory"""
    # Vymaž .processing súbory staršie ako 1 hodinu
    cutoff_time = time.time() - 3600
    
    for file in REQUESTS_DIR.glob('*.processing'):
        if file.stat().st_mtime < cutoff_time:
            file.unlink()
            log_message(f"Cleaned up old file: {file.name}")

def main():
    """Hlavná slučka processora"""
    log_message("Request Processor starting...")
    
    # Načítaj config
    config = load_config()
    bot_token = config.get('bot_token')
    channel = config.get('channel_id')
    poll_interval = config.get('poll_interval', 1)
    
    if not bot_token:
        log_message("Bot token not found in config!", "ERROR")
        sys.exit(1)
    
    if not channel:
        log_message("Channel ID not found in config!", "ERROR")
        sys.exit(1)
    
    # Vytvor Slack client
    slack_client = WebClient(token=bot_token)
    
    log_message(f"Watching directory: {REQUESTS_DIR}")
    log_message(f"Sending to channel: {channel}")
    log_message(f"Poll interval: {poll_interval}s")
    
    # Hlavná slučka
    try:
        while True:
            # Nájdi nové requesty
            request_files = list(REQUESTS_DIR.glob('*.json'))
            
            if request_files:
                log_message(f"Found {len(request_files)} new request(s)")
                
                for request_file in request_files:
                    process_request_file(slack_client, channel, request_file)
            
            # Cleanup
            cleanup_old_files()
            
            # Čakaj
            time.sleep(poll_interval)
            
    except KeyboardInterrupt:
        log_message("Request Processor stopped by user")
    except Exception as e:
        log_message(f"Fatal error: {e}", "ERROR")
        raise

if __name__ == '__main__':
    main()
