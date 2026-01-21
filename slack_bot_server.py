#!/usr/bin/env python3
"""
Slack Bot Server - Prijíma Slack events a interactions
"""

from flask import Flask, request, jsonify
import json
import os
import sys
from pathlib import Path
from datetime import datetime
import hmac
import hashlib

app = Flask(__name__)

# Konfigurácia
CONFIG_DIR = Path.home() / '.slack-bot'
CONFIG_FILE = CONFIG_DIR / 'config.json'
REQUESTS_DIR = CONFIG_DIR / 'requests'
RESPONSES_DIR = CONFIG_DIR / 'responses'
LOGS_DIR = CONFIG_DIR / 'logs'

# Vytvor adresáre ak neexistujú
for dir_path in [CONFIG_DIR, REQUESTS_DIR, RESPONSES_DIR, LOGS_DIR]:
    dir_path.mkdir(parents=True, exist_ok=True)

# Načítaj konfiguráciu
def load_config():
    """Načíta konfiguráciu"""
    if not CONFIG_FILE.exists():
        print(f"Error: Config file not found at {CONFIG_FILE}", file=sys.stderr)
        print("Run setup_bot.sh first!", file=sys.stderr)
        sys.exit(1)
    
    with open(CONFIG_FILE) as f:
        return json.load(f)

config = load_config()
SLACK_SIGNING_SECRET = config.get('signing_secret', '')

def log_message(message, level="INFO"):
    """Loguje správu do súboru"""
    timestamp = datetime.now().strftime('%Y-%m-%d %H:%M:%S')
    log_file = LOGS_DIR / f"bot_server_{datetime.now().strftime('%Y%m%d')}.log"
    
    with open(log_file, 'a') as f:
        f.write(f"[{timestamp}] [{level}] {message}\n")
    
    print(f"[{timestamp}] [{level}] {message}")

def verify_slack_signature(request):
    """Overí Slack signature pre bezpečnosť"""
    if not SLACK_SIGNING_SECRET:
        return True  # Skip verification if no secret
    
    timestamp = request.headers.get('X-Slack-Request-Timestamp', '')
    signature = request.headers.get('X-Slack-Signature', '')
    
    if not timestamp or not signature:
        return False
    
    # Vytvor signature
    sig_basestring = f"v0:{timestamp}:{request.get_data().decode('utf-8')}"
    my_signature = 'v0=' + hmac.new(
        SLACK_SIGNING_SECRET.encode(),
        sig_basestring.encode(),
        hashlib.sha256
    ).hexdigest()
    
    return hmac.compare_digest(my_signature, signature)

@app.route('/health', methods=['GET'])
def health_check():
    """Health check endpoint"""
    return jsonify({
        "status": "ok",
        "timestamp": datetime.now().isoformat()
    })

@app.route('/slack/events', methods=['POST'])
def slack_events():
    """Prijíma Slack events"""
    data = request.json
    
    # URL verification challenge
    if data.get('type') == 'url_verification':
        log_message("URL verification challenge received")
        return jsonify({"challenge": data.get('challenge')})
    
    # Spracuj event
    event = data.get('event', {})
    event_type = event.get('type')
    
    log_message(f"Received event: {event_type}")
    
    # Tu môžeš pridať spracovanie rôznych eventov
    # Napríklad: message.im, app_mention, atď.
    
    return jsonify({"ok": True})

@app.route('/slack/interactions', methods=['POST'])
def slack_interactions():
    """Prijíma Slack interactions (kliknutia na tlačidlá)"""
    
    # Verify signature
    if not verify_slack_signature(request):
        log_message("Invalid signature!", "ERROR")
        return jsonify({"error": "Invalid signature"}), 403
    
    # Parse payload
    payload_str = request.form.get('payload')
    if not payload_str:
        log_message("No payload in request", "ERROR")
        return jsonify({"error": "No payload"}), 400
    
    payload = json.loads(payload_str)
    
    # Log interaction
    interaction_type = payload.get('type')
    log_message(f"Received interaction: {interaction_type}")
    
    # Spracuj podľa typu
    if interaction_type == 'block_actions':
        return handle_block_actions(payload)
    elif interaction_type == 'view_submission':
        return handle_view_submission(payload)
    else:
        log_message(f"Unknown interaction type: {interaction_type}", "WARNING")
        return jsonify({"ok": True})

def handle_block_actions(payload):
    """Spracuje kliknutie na tlačidlo"""
    actions = payload.get('actions', [])
    
    if not actions:
        return jsonify({"ok": True})
    
    action = actions[0]
    action_id = action.get('action_id', '')
    
    # Extrahuj request_id z action_id
    # Format: response_{request_id}_{button_index}
    parts = action_id.split('_')
    if len(parts) >= 3 and parts[0] == 'response':
        request_id = parts[1]
        button_text = action.get('text', {}).get('text', '')
        
        log_message(f"Button clicked: {button_text} for request {request_id}")
        
        # Ulož odpoveď
        save_response(request_id, button_text, payload)
        
        # Aktualizuj správu
        update_message_with_response(payload, button_text)
    
    return jsonify({"ok": True})

def handle_view_submission(payload):
    """Spracuje odoslanie formulára (modal)"""
    view = payload.get('view', {})
    private_metadata = view.get('private_metadata', '')
    
    # private_metadata obsahuje request_id
    request_id = private_metadata
    
    # Extrahuj hodnoty z formulára
    values = view.get('state', {}).get('values', {})
    
    # Spracuj hodnoty
    response_data = {}
    for block_id, block_values in values.items():
        for action_id, action_value in block_values.items():
            # Získaj hodnotu podľa typu
            if 'selected_option' in action_value:
                response_data[block_id] = action_value['selected_option']['value']
            elif 'value' in action_value:
                response_data[block_id] = action_value['value']
    
    log_message(f"Form submitted for request {request_id}: {response_data}")
    
    # Ulož odpoveď
    save_response(request_id, json.dumps(response_data), payload)
    
    return jsonify({"response_action": "clear"})

def save_response(request_id, response_text, full_payload):
    """Uloží odpoveď do súboru"""
    response_file = RESPONSES_DIR / f"{request_id}.json"
    
    response_data = {
        "request_id": request_id,
        "response": response_text,
        "timestamp": datetime.now().isoformat(),
        "user_id": full_payload.get('user', {}).get('id'),
        "user_name": full_payload.get('user', {}).get('name'),
        "full_payload": full_payload
    }
    
    with open(response_file, 'w') as f:
        json.dump(response_data, f, indent=2)
    
    log_message(f"Response saved: {request_id} -> {response_text}")

def update_message_with_response(payload, response_text):
    """Aktualizuje správu na Slacku s potvrdením odpovede"""
    # Tu by sme použili Slack SDK na aktualizáciu správy
    # Pre jednoduchosť teraz len logujeme
    log_message(f"Message would be updated with response: {response_text}")
    
    # TODO: Implementovať pomocou slack_sdk.WebClient.chat_update()
    # Potrebuje bot_token z configu

@app.route('/test', methods=['GET'])
def test_endpoint():
    """Test endpoint pre overenie, že server beží"""
    return jsonify({
        "status": "Server is running!",
        "config_loaded": bool(config),
        "directories": {
            "requests": str(REQUESTS_DIR),
            "responses": str(RESPONSES_DIR),
            "logs": str(LOGS_DIR)
        }
    })

if __name__ == '__main__':
    port = config.get('server_port', 8080)
    log_message(f"Starting Slack Bot Server on port {port}")
    log_message(f"Requests dir: {REQUESTS_DIR}")
    log_message(f"Responses dir: {RESPONSES_DIR}")
    
    app.run(
        host='0.0.0.0',
        port=port,
        debug=config.get('debug', False)
    )
