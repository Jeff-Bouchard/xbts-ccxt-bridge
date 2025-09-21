#!/bin/bash

# OctoBot Tentacle Installation Script for BitShares Exchange
# This script installs the BitShares exchange tentacle into OctoBot

set -e

echo "🤖 BitShares Exchange Tentacle Installer for OctoBot"
echo "=================================================="
echo

# Function to find OctoBot installation
find_octobot_path() {
    local paths=(
        "$HOME/.local/share/OctoBot"
        "$HOME/OctoBot"
        "/opt/OctoBot"
        "$HOME/AppData/Local/OctoBot"
        "C:/Users/$USER/AppData/Local/OctoBot"
        "/Applications/OctoBot.app/Contents/Resources"
    )
    
    for path in "${paths[@]}"; do
        if [ -d "$path" ]; then
            echo "$path"
            return 0
        fi
    done
    
    return 1
}

# Check if tentacle source exists
if [ ! -d "octobot-tentacle/Trading/Exchange/bitshares_exchange" ]; then
    echo "❌ BitShares tentacle source not found!"
    echo "Please ensure you're in the bitshares-ccxt-bridge directory."
    exit 1
fi

# Find OctoBot installation
echo "🔍 Looking for OctoBot installation..."
OCTOBOT_PATH=$(find_octobot_path)

if [ -z "$OCTOBOT_PATH" ]; then
    echo "❌ OctoBot installation not found automatically."
    echo
    echo "Please provide the path to your OctoBot installation:"
    read -p "OctoBot path: " OCTOBOT_PATH
    
    if [ ! -d "$OCTOBOT_PATH" ]; then
        echo "❌ Invalid OctoBot path: $OCTOBOT_PATH"
        exit 1
    fi
fi

echo "✅ Found OctoBot at: $OCTOBOT_PATH"

# Check for tentacles directory
TENTACLES_DIR="$OCTOBOT_PATH/tentacles/Trading/Exchange"

if [ ! -d "$TENTACLES_DIR" ]; then
    echo "❌ OctoBot tentacles directory not found: $TENTACLES_DIR"
    echo "This might not be a valid OctoBot installation."
    exit 1
fi

echo "✅ Found tentacles directory: $TENTACLES_DIR"

# Install the tentacle
echo
echo "📦 Installing BitShares exchange tentacle..."

# Create backup if tentacle already exists
if [ -d "$TENTACLES_DIR/bitshares_exchange" ]; then
    echo "⚠️  BitShares tentacle already exists. Creating backup..."
    mv "$TENTACLES_DIR/bitshares_exchange" "$TENTACLES_DIR/bitshares_exchange.backup.$(date +%Y%m%d_%H%M%S)"
fi

# Copy tentacle files
cp -r "octobot-tentacle/Trading/Exchange/bitshares_exchange" "$TENTACLES_DIR/"

if [ $? -eq 0 ]; then
    echo "✅ BitShares tentacle installed successfully!"
else
    echo "❌ Failed to install BitShares tentacle."
    exit 1
fi

# Set proper permissions
chmod -R 755 "$TENTACLES_DIR/bitshares_exchange"

echo
echo "🚀 Starting BitShares bridge server..."

# Start the bridge server if not running
if ! curl -s http://localhost:8787/describe >/dev/null 2>&1; then
    if [ -f "./start.sh" ]; then
        ./start.sh &
        sleep 3
        
        if curl -s http://localhost:8787/describe >/dev/null 2>&1; then
            echo "✅ BitShares bridge server started successfully"
        else
            echo "⚠️  Failed to start bridge server. Please start it manually with ./start.sh"
        fi
    else
        echo "⚠️  Bridge start script not found. Please start the bridge manually."
    fi
else
    echo "✅ BitShares bridge server is already running"
fi

echo
echo "🎉 Installation Complete!"
echo "======================="
echo
echo "📍 Tentacle installed at: $TENTACLES_DIR/bitshares_exchange"
echo "🌐 Bridge server running at: http://localhost:8787"
echo
echo "📋 Next Steps:"
echo "1. Restart OctoBot to load the new tentacle"
echo "2. In OctoBot web interface, go to Configuration → Exchanges"
echo "3. Select 'BitShares' from the exchange dropdown"
echo "4. Configure with your BitShares credentials:"
echo "   - API Key: Your BitShares account name"
echo "   - API Secret: Your BitShares private key (WIF format)"
echo "   - Bridge URL: http://localhost:8787"
echo
echo "📖 For detailed setup instructions, see: OCTOBOT_BINARY_INTEGRATION.md"
echo
echo "🧪 Test the installation:"
echo "   curl http://localhost:8787/describe"
echo
echo "🎯 You should now be able to select 'BitShares' as an exchange in OctoBot!"
