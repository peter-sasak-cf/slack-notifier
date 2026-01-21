#!/usr/bin/env python3
"""
Slack Notifier - Simple script to send notifications to Slack
"""

import json
import sys
import os
import argparse
from urllib import request, error
from datetime import datetime
from pathlib import Path


class SlackNotifier:
    def __init__(self, config_path=None):
        """Initialize Slack notifier with config file path"""
        if config_path is None:
            config_path = Path.home() / '.slack-notifier' / 'config.json'
        else:
            config_path = Path(config_path)
        
        self.config_path = config_path
        self.webhook_url = self._load_config()
    
    def _load_config(self):
        """Load webhook URL from config file"""
        if not self.config_path.exists():
            print(f"Error: Config file not found at {self.config_path}", file=sys.stderr)
            print("Run 'slack_notify.py --setup' to create configuration", file=sys.stderr)
            sys.exit(1)
        
        try:
            with open(self.config_path, 'r') as f:
                config = json.load(f)
                return config.get('webhook_url')
        except Exception as e:
            print(f"Error reading config file: {e}", file=sys.stderr)
            sys.exit(1)
    
    def send_notification(self, message, title=None, color="good", fields=None):
        """
        Send notification to Slack
        
        Args:
            message: Main message text
            title: Optional title for the message
            color: Color of the message bar (good, warning, danger, or hex color)
            fields: Optional list of dicts with 'title' and 'value' keys
        """
        # Build the payload
        attachment = {
            "color": color,
            "text": message,
            "footer": "Slack Notifier",
            "ts": int(datetime.now().timestamp())
        }
        
        if title:
            attachment["title"] = title
        
        if fields:
            attachment["fields"] = fields
        
        payload = {
            "attachments": [attachment]
        }
        
        # Send the request
        try:
            req = request.Request(
                self.webhook_url,
                data=json.dumps(payload).encode('utf-8'),
                headers={'Content-Type': 'application/json'}
            )
            
            with request.urlopen(req) as response:
                if response.status == 200:
                    print("✓ Notification sent successfully!")
                    return True
                else:
                    print(f"✗ Failed to send notification. Status: {response.status}", file=sys.stderr)
                    return False
                    
        except error.URLError as e:
            print(f"✗ Error sending notification: {e}", file=sys.stderr)
            return False
        except Exception as e:
            print(f"✗ Unexpected error: {e}", file=sys.stderr)
            return False


def setup_config():
    """Interactive setup for configuration"""
    config_dir = Path.home() / '.slack-notifier'
    config_file = config_dir / 'config.json'
    
    print("=== Slack Notifier Setup ===\n")
    print("To get your Slack Webhook URL:")
    print("1. Go to https://api.slack.com/apps")
    print("2. Create a new app or select existing one")
    print("3. Go to 'Incoming Webhooks' and activate it")
    print("4. Click 'Add New Webhook to Workspace'")
    print("5. Select the channel and copy the webhook URL\n")
    
    webhook_url = input("Enter your Slack Webhook URL: ").strip()
    
    if not webhook_url.startswith('https://hooks.slack.com/'):
        print("Warning: URL doesn't look like a valid Slack webhook URL", file=sys.stderr)
        confirm = input("Continue anyway? (y/n): ").strip().lower()
        if confirm != 'y':
            print("Setup cancelled")
            return
    
    # Create config directory if it doesn't exist
    config_dir.mkdir(parents=True, exist_ok=True)
    
    # Save config
    config = {
        'webhook_url': webhook_url
    }
    
    with open(config_file, 'w') as f:
        json.dump(config, f, indent=2)
    
    # Set permissions to user-only
    config_file.chmod(0o600)
    
    print(f"\n✓ Configuration saved to {config_file}")
    print("You can now use slack_notify.py to send notifications!")


def main():
    parser = argparse.ArgumentParser(
        description='Send notifications to Slack',
        formatter_class=argparse.RawDescriptionHelpFormatter,
        epilog="""
Examples:
  %(prog)s "Task completed!"
  %(prog)s "Build finished" --title "CI/CD Pipeline"
  %(prog)s "Error occurred" --color danger
  %(prog)s "Task done" --field "Duration" "5 minutes" --field "Status" "Success"
        """
    )
    
    parser.add_argument('message', nargs='?', help='Message to send')
    parser.add_argument('--title', '-t', help='Message title')
    parser.add_argument('--color', '-c', default='good', 
                       help='Message color (good, warning, danger, or hex color)')
    parser.add_argument('--field', '-f', action='append', nargs=2, metavar=('TITLE', 'VALUE'),
                       help='Add a field to the message (can be used multiple times)')
    parser.add_argument('--config', help='Path to config file')
    parser.add_argument('--setup', action='store_true', help='Run interactive setup')
    
    args = parser.parse_args()
    
    # Handle setup
    if args.setup:
        setup_config()
        return
    
    # Require message if not setup
    if not args.message:
        parser.print_help()
        sys.exit(1)
    
    # Prepare fields
    fields = None
    if args.field:
        fields = [{"title": title, "value": value, "short": True} 
                 for title, value in args.field]
    
    # Send notification
    notifier = SlackNotifier(args.config)
    success = notifier.send_notification(
        message=args.message,
        title=args.title,
        color=args.color,
        fields=fields
    )
    
    sys.exit(0 if success else 1)


if __name__ == '__main__':
    main()
