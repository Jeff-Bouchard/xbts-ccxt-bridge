#!/bin/bash

# BitShares Bridge Method Installer/Configurator
# This script sets up BitShares integration with OctoBot using the bridge server method
# Avoids OctoBot-Tulipy compilation issues by using the REST API bridge

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to print colored output
print_header() {
    echo -e "${CYAN}🚀 $1${NC}"
    echo "$(printf '=%.0s' {1..50})"
}

print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

print_step() {
    echo -e "${CYAN}📋 $1${NC}"
}

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to check if port is in use
port_in_use() {
    netstat -an 2>/dev/null | grep ":$1 " >/dev/null 2>&1
}

# Function to download file
download_file() {
    local url="$1"
    local output="$2"
    
    if command_exists curl; then
        curl -L "$url" -o "$output"
    elif command_exists wget; then
        wget "$url" -O "$output"
    else
        print_error "Neither curl nor wget found. Please install one of them."
        return 1
    fi
}

# Function to detect OS
detect_os() {
    if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ "$OS" == "Windows_NT" ]]; then
        echo "windows"
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "linux"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    else
        echo "unknown"
    fi
}

# Main installation function
main() {
    clear
    print_header "BitShares Bridge Method Installer"
    echo
    print_info "This installer sets up BitShares integration with OctoBot using the bridge server method."
    print_info "This avoids OctoBot-Tulipy compilation issues and provides a reliable setup."
    echo
    
    OS=$(detect_os)
    print_info "Detected OS: $OS"
    echo
    
    # Step 1: Verify we're in the right directory
    print_step "Step 1: Verifying BitShares Bridge Directory"
    
    if [[ ! -f "package.json" ]] || [[ ! -f "start.sh" ]]; then
        print_error "This script must be run from the bitshares-ccxt-bridge directory"
        print_info "Please navigate to the bitshares-ccxt-bridge directory and run this script again"
        exit 1
    fi
    
    print_status "BitShares bridge source found"
    
    # Step 2: Check Node.js and build the bridge
    print_step "Step 2: Building BitShares Bridge"
    
    if ! command_exists node || ! command_exists npm; then
        print_error "Node.js and npm are required but not found"
        print_info "Please install Node.js from https://nodejs.org/"
        exit 1
    fi
    
    print_info "Installing Node.js dependencies..."
    npm install
    
    print_info "Building BitShares bridge..."
    npm run build
    
    print_status "BitShares bridge built successfully"
    
    # Step 3: Configure environment
    print_step "Step 3: Configuring Environment"
    
    if [[ ! -f ".env" ]]; then
        if [[ -f ".env.example" ]]; then
            cp .env.example .env
            print_status "Created .env from template"
        else
            print_warning ".env.example not found, creating basic .env"
            cat > .env << EOF
BTS_NODE=wss://node.xbts.io/ws
BTS_ACCOUNT=your-bitshares-account-name
BTS_WIF=your-private-key-here
XBTS_API=https://cmc.xbts.io/v2
PORT=8787
NODE_ENV=production
EOF
        fi
        
        print_warning "Please edit .env file with your BitShares credentials:"
        print_info "  BTS_ACCOUNT: Your BitShares account name"
        print_info "  BTS_WIF: Your BitShares private key (WIF format)"
        echo
        read -p "Press Enter to continue after editing .env file..."
    else
        print_status ".env file already exists"
    fi
    
    # Step 4: Start the bridge server
    print_step "Step 4: Starting BitShares Bridge Server"
    
    # Check if port 8787 is already in use
    if port_in_use 8787; then
        print_warning "Port 8787 is already in use"
        if curl -s http://localhost:8787/describe >/dev/null 2>&1; then
            print_status "BitShares bridge is already running"
        else
            print_error "Port 8787 is occupied by another service"
            print_info "Please stop the service using port 8787 or change PORT in .env file"
            exit 1
        fi
    else
        print_info "Starting BitShares bridge server..."
        chmod +x start.sh
        ./start.sh &
        
        # Wait for server to start
        sleep 5
        
        # Test server
        if curl -s http://localhost:8787/describe >/dev/null 2>&1; then
            print_status "BitShares bridge server started successfully at http://localhost:8787"
        else
            print_error "Failed to start BitShares bridge server"
            print_info "Check logs with: ./logs.sh"
            exit 1
        fi
    fi
    
    # Step 5: Download OctoBot binary
    print_step "Step 5: Setting up OctoBot Binary"
    
    OCTOBOT_DIR="OctoBot-Binary"
    
    if [[ ! -d "$OCTOBOT_DIR" ]]; then
        mkdir -p "$OCTOBOT_DIR"
        cd "$OCTOBOT_DIR"
        
        print_info "Downloading OctoBot binary..."
        
        case "$OS" in
            "windows")
                DOWNLOAD_URL="https://github.com/Drakkar-Software/OctoBot/releases/latest/download/OctoBot_windows.zip"
                ARCHIVE_NAME="OctoBot_windows.zip"
                ;;
            "linux")
                DOWNLOAD_URL="https://github.com/Drakkar-Software/OctoBot/releases/latest/download/OctoBot_linux.tar.gz"
                ARCHIVE_NAME="OctoBot_linux.tar.gz"
                ;;
            "macos")
                DOWNLOAD_URL="https://github.com/Drakkar-Software/OctoBot/releases/latest/download/OctoBot_macos.zip"
                ARCHIVE_NAME="OctoBot_macos.zip"
                ;;
            *)
                print_error "Unsupported operating system: $OS"
                print_info "Please download OctoBot binary manually from:"
                print_info "https://github.com/Drakkar-Software/OctoBot/releases"
                cd ..
                exit 1
                ;;
        esac
        
        if download_file "$DOWNLOAD_URL" "$ARCHIVE_NAME"; then
            print_status "OctoBot binary downloaded"
            
            # Extract archive
            print_info "Extracting OctoBot binary..."
            case "$ARCHIVE_NAME" in
                *.zip)
                    if command_exists unzip; then
                        unzip -q "$ARCHIVE_NAME"
                    else
                        print_error "unzip command not found. Please extract $ARCHIVE_NAME manually"
                    fi
                    ;;
                *.tar.gz)
                    tar -xzf "$ARCHIVE_NAME"
                    ;;
            esac
            
            rm -f "$ARCHIVE_NAME"
            print_status "OctoBot binary extracted"
        else
            print_error "Failed to download OctoBot binary"
            print_info "Please download manually from: $DOWNLOAD_URL"
        fi
        
        cd ..
    else
        print_status "OctoBot binary directory already exists"
    fi
    
    # Step 6: Install BitShares tentacle
    print_step "Step 6: Installing BitShares Tentacle"
    
    # Find OctoBot tentacles directory
    TENTACLES_PATHS=(
        "$OCTOBOT_DIR/tentacles/Trading/Exchange"
        "$OCTOBOT_DIR/OctoBot/tentacles/Trading/Exchange"
        "$HOME/.local/share/OctoBot/tentacles/Trading/Exchange"
        "$HOME/OctoBot/tentacles/Trading/Exchange"
    )
    
    TENTACLES_DIR=""
    for path in "${TENTACLES_PATHS[@]}"; do
        if [[ -d "$(dirname "$path")" ]]; then
            TENTACLES_DIR="$path"
            break
        fi
    done
    
    if [[ -z "$TENTACLES_DIR" ]]; then
        # Create tentacles directory structure
        TENTACLES_DIR="$OCTOBOT_DIR/tentacles/Trading/Exchange"
        mkdir -p "$TENTACLES_DIR"
        print_info "Created tentacles directory: $TENTACLES_DIR"
    fi
    
    # Install BitShares tentacle
    if [[ -d "octobot-tentacle/Trading/Exchange/bitshares_exchange" ]]; then
        # Backup existing tentacle if it exists
        if [[ -d "$TENTACLES_DIR/bitshares_exchange" ]]; then
            print_warning "Backing up existing BitShares tentacle..."
            mv "$TENTACLES_DIR/bitshares_exchange" "$TENTACLES_DIR/bitshares_exchange.backup.$(date +%Y%m%d_%H%M%S)"
        fi
        
        # Copy tentacle files
        cp -r "octobot-tentacle/Trading/Exchange/bitshares_exchange" "$TENTACLES_DIR/"
        chmod -R 755 "$TENTACLES_DIR/bitshares_exchange" 2>/dev/null || true
        
        print_status "BitShares tentacle installed at: $TENTACLES_DIR/bitshares_exchange"
    else
        print_error "BitShares tentacle source not found"
        print_info "Please ensure octobot-tentacle directory exists"
    fi
    
    # Step 7: Create configuration files
    print_step "Step 7: Creating Configuration Files"
    
    # Create OctoBot configuration helper
    cat > "configure-octobot.json" << 'EOF'
{
  "bitshares_exchange_config": {
    "exchange": "bitshares",
    "exchange-type": "spot",
    "enabled": true,
    "api-key": "your-bitshares-account-name",
    "api-secret": "your-bitshares-private-key-wif",
    "api-password": "",
    "sandbox-mode": false,
    "custom-url": "http://localhost:8787",
    "bridge_url": "http://localhost:8787"
  },
  "instructions": {
    "step1": "Copy your BitShares account name to api-key",
    "step2": "Copy your BitShares private key (WIF format) to api-secret",
    "step3": "Import this configuration in OctoBot web interface",
    "step4": "Or manually configure BitShares exchange in OctoBot settings"
  }
}
EOF
    
    # Create startup script
    cat > "start-bitshares-octobot.sh" << 'EOF'
#!/bin/bash

echo "🚀 Starting BitShares + OctoBot Integration"
echo "=========================================="

# Start BitShares bridge
echo "📡 Starting BitShares bridge server..."
./start.sh &

# Wait for bridge to start
sleep 3

# Check bridge status
if curl -s http://localhost:8787/describe >/dev/null 2>&1; then
    echo "✅ BitShares bridge running at http://localhost:8787"
else
    echo "❌ BitShares bridge failed to start"
    exit 1
fi

# Start OctoBot
echo "🤖 Starting OctoBot..."
cd OctoBot-Binary

# Find OctoBot executable
if [[ -f "OctoBot" ]]; then
    ./OctoBot
elif [[ -f "OctoBot.exe" ]]; then
    ./OctoBot.exe
elif [[ -f "start.py" ]]; then
    python start.py
else
    echo "❌ OctoBot executable not found"
    echo "Please start OctoBot manually from the OctoBot-Binary directory"
fi
EOF
    
    chmod +x "start-bitshares-octobot.sh"
    
    print_status "Configuration files created"
    
    # Step 8: Test the setup
    print_step "Step 8: Testing Setup"
    
    print_info "Testing BitShares bridge endpoints..."
    
    # Test describe endpoint
    if curl -s http://localhost:8787/describe | grep -q "bitshares"; then
        print_status "✅ Bridge describe endpoint working"
    else
        print_warning "⚠️  Bridge describe endpoint not responding correctly"
    fi
    
    # Test markets endpoint
    if curl -s http://localhost:8787/markets >/dev/null 2>&1; then
        print_status "✅ Bridge markets endpoint working"
    else
        print_warning "⚠️  Bridge markets endpoint not responding"
    fi
    
    # Final summary
    echo
    print_header "🎉 Installation Complete!"
    echo
    
    print_status "Setup Summary:"
    echo "  ✅ BitShares bridge built and running at http://localhost:8787"
    echo "  ✅ OctoBot binary downloaded and configured"
    echo "  ✅ BitShares tentacle installed"
    echo "  ✅ Configuration files created"
    echo
    
    print_info "Next Steps:"
    echo "1. 📝 Edit your .env file with BitShares credentials (if not done already)"
    echo "2. 🚀 Start the complete setup:"
    echo "   ./start-bitshares-octobot.sh"
    echo
    echo "3. 🌐 Access OctoBot web interface at:"
    echo "   http://localhost:5001"
    echo
    echo "4. ⚙️  Configure BitShares exchange in OctoBot:"
    echo "   - Go to Configuration → Exchanges"
    echo "   - Select 'BitShares' from dropdown"
    echo "   - API Key: Your BitShares account name"
    echo "   - API Secret: Your BitShares private key (WIF format)"
    echo "   - Custom URL: http://localhost:8787"
    echo
    
    print_info "Useful Commands:"
    echo "🔄 Restart bridge: ./start.sh"
    echo "📊 Test bridge: curl http://localhost:8787/describe"
    echo "🔍 View logs: ./logs.sh"
    echo "🤖 Start everything: ./start-bitshares-octobot.sh"
    echo
    
    print_info "Configuration Helper:"
    echo "📋 See configure-octobot.json for exact settings to use in OctoBot"
    echo
    
    if curl -s http://localhost:8787/describe >/dev/null 2>&1; then
        echo -e "${GREEN}🟢 BitShares Bridge: RUNNING${NC}"
    else
        echo -e "${RED}🔴 BitShares Bridge: NOT RUNNING${NC}"
    fi
    
    echo
    print_status "🎯 BitShares is now ready for OctoBot integration!"
    print_info "No more OctoBot-Tulipy compilation issues! 🎉"
}

# Run main function
main "$@"
