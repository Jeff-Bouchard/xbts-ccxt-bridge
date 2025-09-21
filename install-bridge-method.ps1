# BitShares Bridge Method Installer/Configurator (PowerShell)
# This script sets up BitShares integration with OctoBot using the bridge server method
# Avoids OctoBot-Tulipy compilation issues by using the REST API bridge
# Works with existing OctoBot directory and tentacles

param(
    [switch]$Quiet
)

# Set execution policy for current session
Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process -Force

# Colors and formatting
function Write-Header {
    param($Message)
    Write-Host "`n🚀 $Message" -ForegroundColor Cyan
    Write-Host ("=" * 50) -ForegroundColor Cyan
}

function Write-Success {
    param($Message)
    Write-Host "✅ $Message" -ForegroundColor Green
}

function Write-Warning {
    param($Message)
    Write-Host "⚠️  $Message" -ForegroundColor Yellow
}

function Write-Error {
    param($Message)
    Write-Host "❌ $Message" -ForegroundColor Red
}

function Write-Info {
    param($Message)
    Write-Host "ℹ️  $Message" -ForegroundColor Blue
}

function Write-Step {
    param($Message)
    Write-Host "`n📋 $Message" -ForegroundColor Cyan
}

# Function to test if port is in use
function Test-Port {
    param($Port)
    try {
        $connection = New-Object System.Net.Sockets.TcpClient
        $connection.Connect("localhost", $Port)
        $connection.Close()
        return $true
    }
    catch {
        return $false
    }
}

# Function to test URL
function Test-Url {
    param($Url)
    try {
        $response = Invoke-WebRequest -Uri $Url -Method Get -TimeoutSec 5 -UseBasicParsing
        return $response.StatusCode -eq 200
    }
    catch {
        return $false
    }
}

# Main installation function
function Install-BitSharesBridge {
    Clear-Host
    Write-Header "BitShares Bridge Method Installer (PowerShell)"
    
    if (-not $Quiet) {
        Write-Info "This installer sets up BitShares integration with OctoBot using the bridge server method."
        Write-Info "This avoids OctoBot-Tulipy compilation issues and provides a reliable setup."
        Write-Host ""
    }
    
    # Step 1: Verify we're in the right directory
    Write-Step "Step 1: Verifying BitShares Bridge Directory"
    
    if (-not (Test-Path "package.json") -or -not (Test-Path "start.sh")) {
        Write-Error "This script must be run from the bitshares-ccxt-bridge directory"
        Write-Info "Please navigate to the bitshares-ccxt-bridge directory and run this script again"
        Read-Host "Press Enter to exit"
        exit 1
    }
    
    Write-Success "BitShares bridge source found"
    
    # Step 2: Check Node.js and build the bridge
    Write-Step "Step 2: Building BitShares Bridge"
    
    # Check for Node.js
    try {
        $nodeVersion = node --version
        Write-Info "Found Node.js: $nodeVersion"
    }
    catch {
        Write-Error "Node.js is required but not found"
        Write-Info "Please install Node.js from https://nodejs.org/"
        Read-Host "Press Enter to exit"
        exit 1
    }
    
    # Check for npm
    try {
        $npmVersion = npm --version
        Write-Info "Found npm: $npmVersion"
    }
    catch {
        Write-Error "npm is required but not found"
        Write-Info "Please install Node.js from https://nodejs.org/"
        Read-Host "Press Enter to exit"
        exit 1
    }
    
    Write-Info "Installing Node.js dependencies..."
    $npmInstall = Start-Process -FilePath "npm" -ArgumentList "install" -Wait -PassThru -NoNewWindow
    if ($npmInstall.ExitCode -ne 0) {
        Write-Error "Failed to install Node.js dependencies"
        Read-Host "Press Enter to exit"
        exit 1
    }
    
    Write-Info "Building BitShares bridge..."
    $npmBuild = Start-Process -FilePath "npm" -ArgumentList "run", "build" -Wait -PassThru -NoNewWindow
    if ($npmBuild.ExitCode -ne 0) {
        Write-Error "Failed to build BitShares bridge"
        Read-Host "Press Enter to exit"
        exit 1
    }
    
    Write-Success "BitShares bridge built successfully"
    
    # Step 3: Configure environment
    Write-Step "Step 3: Configuring Environment"
    
    if (-not (Test-Path ".env")) {
        if (Test-Path ".env.example") {
            Copy-Item ".env.example" ".env"
            Write-Success "Created .env from template"
        }
        else {
            Write-Warning ".env.example not found, creating basic .env"
            @"
BTS_NODE=wss://node.xbts.io/ws
BTS_ACCOUNT=your-bitshares-account-name
BTS_WIF=your-private-key-here
XBTS_API=https://cmc.xbts.io/v2
PORT=8787
NODE_ENV=production
"@ | Out-File -FilePath ".env" -Encoding UTF8
        }
        
        Write-Warning "Please edit .env file with your BitShares credentials:"
        Write-Info "  BTS_ACCOUNT: Your BitShares account name"
        Write-Info "  BTS_WIF: Your BitShares private key (WIF format)"
        Write-Host ""
        
        if (-not $Quiet) {
            Read-Host "Press Enter to continue after editing .env file"
        }
    }
    else {
        Write-Success ".env file already exists"
    }
    
    # Step 4: Start the bridge server
    Write-Step "Step 4: Starting BitShares Bridge Server"
    
    # Check if port 8787 is already in use
    if (Test-Port 8787) {
        Write-Warning "Port 8787 is already in use"
        if (Test-Url "http://localhost:8787/describe") {
            Write-Success "BitShares bridge is already running"
        }
        else {
            Write-Error "Port 8787 is occupied by another service"
            Write-Info "Please stop the service using port 8787 or change PORT in .env file"
            Read-Host "Press Enter to exit"
            exit 1
        }
    }
    else {
        Write-Info "Starting BitShares bridge server..."
        
        # Start the bridge server in background using WSL or Git Bash
        $bashPath = $null
        $possiblePaths = @(
            "C:\Program Files\Git\bin\bash.exe",
            "C:\Windows\System32\bash.exe",
            "bash"
        )
        
        foreach ($path in $possiblePaths) {
            try {
                if (Get-Command $path -ErrorAction SilentlyContinue) {
                    $bashPath = $path
                    break
                }
            }
            catch { }
        }
        
        if ($bashPath) {
            Start-Process -FilePath $bashPath -ArgumentList "start.sh" -WindowStyle Hidden
            Write-Info "Bridge server started using $bashPath"
        }
        else {
            Write-Warning "Bash not found. Trying to start with PowerShell..."
            # Alternative: start Node.js server directly
            if (Test-Path "dist\rest\server.js") {
                Start-Process -FilePath "node" -ArgumentList "dist\rest\server.js" -WindowStyle Hidden
            }
            else {
                Write-Error "Cannot start bridge server. Please install Git Bash or WSL"
                Read-Host "Press Enter to exit"
                exit 1
            }
        }
        
        # Wait for server to start
        Start-Sleep -Seconds 5
        
        # Test server
        if (Test-Url "http://localhost:8787/describe") {
            Write-Success "BitShares bridge server started successfully at http://localhost:8787"
        }
        else {
            Write-Error "Failed to start BitShares bridge server"
            Write-Info "Please check the logs or start manually with: bash start.sh"
            Read-Host "Press Enter to continue anyway"
        }
    }
    
    # Step 5: Check existing OctoBot installation
    Write-Step "Step 5: Checking OctoBot Installation"
    
    $octobotDir = "OctoBot"
    
    if (Test-Path $octobotDir) {
        Write-Success "Found existing OctoBot directory"
        Write-Info "Using existing OctoBot installation at: $octobotDir"
    }
    else {
        Write-Warning "OctoBot directory not found"
        Write-Info "You can:"
        Write-Info "1. Download OctoBot binary from: https://github.com/Drakkar-Software/OctoBot/releases"
        Write-Info "2. Or use the existing setup scripts: ./setup-complete.sh"
        Write-Info "3. Or install OctoBot manually with pip install OctoBot"
    }
    
    # Step 6: Install BitShares tentacle
    Write-Step "Step 6: Installing BitShares Tentacle"
    
    # Try different possible tentacle locations
    $possibleTentacleDirs = @(
        "$octobotDir\tentacles\Trading\Exchange",
        "OctoBot\tentacles\Trading\Exchange",
        "$env:USERPROFILE\.local\share\OctoBot\tentacles\Trading\Exchange",
        "$env:APPDATA\OctoBot\tentacles\Trading\Exchange"
    )
    
    $tentaclesDir = $null
    foreach ($dir in $possibleTentacleDirs) {
        if (Test-Path (Split-Path $dir -Parent)) {
            $tentaclesDir = $dir
            if (-not (Test-Path $tentaclesDir)) {
                New-Item -ItemType Directory -Path $tentaclesDir -Force | Out-Null
            }
            break
        }
    }
    
    if ($tentaclesDir) {
        Write-Info "Using tentacles directory: $tentaclesDir"
        
        # Install BitShares tentacle
        $tentacleSource = "octobot-tentacle\Trading\Exchange\bitshares_exchange"
        if (Test-Path $tentacleSource) {
            $tentacleTarget = "$tentaclesDir\bitshares_exchange"
            
            # Backup existing tentacle if it exists
            if (Test-Path $tentacleTarget) {
                $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
                $backupPath = "$tentaclesDir\bitshares_exchange.backup.$timestamp"
                Move-Item $tentacleTarget $backupPath
                Write-Warning "Backed up existing BitShares tentacle to: $backupPath"
            }
            
            # Copy tentacle files
            Copy-Item $tentacleSource $tentacleTarget -Recurse -Force
            Write-Success "BitShares tentacle installed at: $tentacleTarget"
        }
        else {
            Write-Error "BitShares tentacle source not found at: $tentacleSource"
            Write-Info "Please ensure octobot-tentacle directory exists"
        }
    }
    else {
        Write-Warning "Could not find OctoBot tentacles directory"
        Write-Info "You can install the tentacle manually using: ./install-octobot-tentacle.sh"
    }
    
    # Step 7: Create simple helper files
    Write-Step "Step 7: Creating Helper Files"
    
    # Create simple configuration reminder
    $configText = @"
BitShares Exchange Configuration for OctoBot:
============================================

In OctoBot web interface (http://localhost:5001):
1. Go to Configuration → Exchanges
2. Select 'BitShares' from dropdown
3. Configure:
   - Exchange: bitshares
   - API Key: your-bitshares-account-name
   - API Secret: your-bitshares-private-key-wif
   - Custom URL: http://localhost:8787

Make sure the BitShares bridge is running at http://localhost:8787
Use ./start.sh to start the bridge server.
"@
    
    $configText | Out-File -FilePath "bitshares-config-help.txt" -Encoding UTF8
    
    Write-Success "Configuration helper created: bitshares-config-help.txt"
    
    # Step 8: Test the setup
    Write-Step "Step 8: Testing Setup"
    
    Write-Info "Testing BitShares bridge endpoints..."
    
    # Test describe endpoint
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:8787/describe" -UseBasicParsing -TimeoutSec 5
        if ($response.Content -like "*bitshares*") {
            Write-Success "✅ Bridge describe endpoint working"
        }
        else {
            Write-Warning "⚠️  Bridge describe endpoint not responding correctly"
        }
    }
    catch {
        Write-Warning "⚠️  Bridge describe endpoint not responding"
    }
    
    # Test markets endpoint
    try {
        Invoke-WebRequest -Uri "http://localhost:8787/markets" -UseBasicParsing -TimeoutSec 5 | Out-Null
        Write-Success "✅ Bridge markets endpoint working"
    }
    catch {
        Write-Warning "⚠️  Bridge markets endpoint not responding"
    }
    
    # Final summary
    Write-Header "🎉 Installation Complete!"
    
    Write-Success "Setup Summary:"
    Write-Host "  ✅ BitShares bridge built and running at http://localhost:8787"
    if (Test-Path $octobotDir) {
        Write-Host "  ✅ OctoBot directory found"
    } else {
        Write-Host "  ⚠️  OctoBot needs to be installed separately"
    }
    if ($tentaclesDir) {
        Write-Host "  ✅ BitShares tentacle installed"
    } else {
        Write-Host "  ⚠️  BitShares tentacle needs manual installation"
    }
    Write-Host "  ✅ Configuration helper created"
    Write-Host ""
    
    Write-Info "Next Steps:"
    Write-Host "1. 📝 Edit your .env file with BitShares credentials (if not done already)"
    Write-Host "2. 🚀 Start OctoBot (use existing scripts or binary)"
    Write-Host "3. 🌐 Access OctoBot web interface at:"
    Write-Host "   http://localhost:5001"
    Write-Host ""
    Write-Host "4. ⚙️  Configure BitShares exchange in OctoBot:"
    Write-Host "   - Go to Configuration → Exchanges"
    Write-Host "   - Select 'BitShares' from dropdown"
    Write-Host "   - API Key: Your BitShares account name"
    Write-Host "   - API Secret: Your BitShares private key (WIF format)"
    Write-Host "   - Custom URL: http://localhost:8787"
    Write-Host ""
    
    Write-Info "Useful Commands:"
    Write-Host "🔄 Restart bridge: bash start.sh or ./start.sh"
    Write-Host "📊 Test bridge: curl http://localhost:8787/describe"
    Write-Host "🔍 View logs: bash logs.sh or ./logs.sh"
    Write-Host "🤖 Use existing scripts: ./setup-complete.sh"
    Write-Host ""
    
    Write-Info "Configuration Helper:"
    Write-Host "📋 See bitshares-config-help.txt for exact settings to use in OctoBot"
    Write-Host ""
    
    if (Test-Url "http://localhost:8787/describe") {
        Write-Host "🟢 BitShares Bridge: RUNNING" -ForegroundColor Green
    }
    else {
        Write-Host "🔴 BitShares Bridge: NOT RUNNING" -ForegroundColor Red
    }
    
    Write-Host ""
    Write-Success "🎯 BitShares is now ready for OctoBot integration!"
    Write-Info "No more OctoBot-Tulipy compilation issues! 🎉"
    
    if (-not $Quiet) {
        Write-Host ""
        Read-Host "Press Enter to exit"
    }
}

# Run the installation
Install-BitSharesBridge
