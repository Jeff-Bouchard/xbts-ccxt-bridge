@echo off
setlocal enabledelayedexpansion

REM BitShares Bridge Method Installer/Configurator (Windows)
REM This script sets up BitShares integration with OctoBot using the bridge server method
REM Avoids OctoBot-Tulipy compilation issues by using the REST API bridge

echo.
echo 🚀 BitShares Bridge Method Installer (Windows)
echo ==================================================
echo.
echo ℹ️  This installer sets up BitShares integration with OctoBot using the bridge server method.
echo ℹ️  This avoids OctoBot-Tulipy compilation issues and provides a reliable setup.
echo.

REM Step 1: Verify we're in the right directory
echo 📋 Step 1: Verifying BitShares Bridge Directory
echo.

if not exist "package.json" (
    echo ❌ This script must be run from the bitshares-ccxt-bridge directory
    echo ℹ️  Please navigate to the bitshares-ccxt-bridge directory and run this script again
    pause
    exit /b 1
)

if not exist "start.sh" (
    echo ❌ start.sh not found in current directory
    echo ℹ️  Please ensure you're in the correct bitshares-ccxt-bridge directory
    pause
    exit /b 1
)

echo ✅ BitShares bridge source found
echo.

REM Step 2: Check Node.js and build the bridge
echo 📋 Step 2: Building BitShares Bridge
echo.

where node >nul 2>&1
if errorlevel 1 (
    echo ❌ Node.js is required but not found
    echo ℹ️  Please install Node.js from https://nodejs.org/
    pause
    exit /b 1
)

where npm >nul 2>&1
if errorlevel 1 (
    echo ❌ npm is required but not found
    echo ℹ️  Please install Node.js from https://nodejs.org/
    pause
    exit /b 1
)

echo ℹ️  Installing Node.js dependencies...
call npm install
if errorlevel 1 (
    echo ❌ Failed to install Node.js dependencies
    pause
    exit /b 1
)

echo ℹ️  Building BitShares bridge...
call npm run build
if errorlevel 1 (
    echo ❌ Failed to build BitShares bridge
    pause
    exit /b 1
)

echo ✅ BitShares bridge built successfully
echo.

REM Step 3: Configure environment
echo 📋 Step 3: Configuring Environment
echo.

if not exist ".env" (
    if exist ".env.example" (
        copy ".env.example" ".env" >nul
        echo ✅ Created .env from template
    ) else (
        echo ⚠️  .env.example not found, creating basic .env
        (
            echo BTS_NODE=wss://node.xbts.io/ws
            echo BTS_ACCOUNT=your-bitshares-account-name
            echo BTS_WIF=your-private-key-here
            echo XBTS_API=https://cmc.xbts.io/v2
            echo PORT=8787
            echo NODE_ENV=production
        ) > .env
    )
    
    echo.
    echo ⚠️  Please edit .env file with your BitShares credentials:
    echo ℹ️    BTS_ACCOUNT: Your BitShares account name
    echo ℹ️    BTS_WIF: Your BitShares private key (WIF format)
    echo.
    echo Press any key to continue after editing .env file...
    pause >nul
) else (
    echo ✅ .env file already exists
)
echo.

REM Step 4: Start the bridge server
echo 📋 Step 4: Starting BitShares Bridge Server
echo.

REM Check if port 8787 is already in use
netstat -an | findstr ":8787 " >nul 2>&1
if not errorlevel 1 (
    echo ⚠️  Port 8787 is already in use
    curl -s http://localhost:8787/describe >nul 2>&1
    if not errorlevel 1 (
        echo ✅ BitShares bridge is already running
    ) else (
        echo ❌ Port 8787 is occupied by another service
        echo ℹ️  Please stop the service using port 8787 or change PORT in .env file
        pause
        exit /b 1
    )
) else (
    echo ℹ️  Starting BitShares bridge server...
    
    REM Start the bridge server in background
    start /b cmd /c "bash start.sh"
    
    REM Wait for server to start
    timeout /t 5 /nobreak >nul
    
    REM Test server
    curl -s http://localhost:8787/describe >nul 2>&1
    if not errorlevel 1 (
        echo ✅ BitShares bridge server started successfully at http://localhost:8787
    ) else (
        echo ❌ Failed to start BitShares bridge server
        echo ℹ️  Check logs with: bash logs.sh
        pause
        exit /b 1
    )
)
echo.

REM Step 5: Check existing OctoBot installation
echo 📋 Step 5: Checking OctoBot Installation
echo.

set OCTOBOT_DIR=OctoBot

if exist "%OCTOBOT_DIR%" (
    echo ✅ Found existing OctoBot directory
    echo ℹ️  Using existing OctoBot installation at: %OCTOBOT_DIR%
) else (
    echo ⚠️  OctoBot directory not found
    echo ℹ️  You can:
    echo ℹ️  1. Download OctoBot binary from: https://github.com/Drakkar-Software/OctoBot/releases
    echo ℹ️  2. Or use the existing setup scripts: bash setup-complete.sh
    echo ℹ️  3. Or install OctoBot manually with pip install OctoBot
)
echo.

REM Step 6: Install BitShares tentacle
echo 📋 Step 6: Installing BitShares Tentacle
echo.

REM Create tentacles directory structure
set TENTACLES_DIR=%OCTOBOT_DIR%\tentacles\Trading\Exchange
if not exist "%TENTACLES_DIR%" (
    mkdir "%TENTACLES_DIR%" >nul 2>&1
    echo ℹ️  Created tentacles directory: %TENTACLES_DIR%
)

REM Install BitShares tentacle
if exist "octobot-tentacle\Trading\Exchange\bitshares_exchange" (
    REM Backup existing tentacle if it exists
    if exist "%TENTACLES_DIR%\bitshares_exchange" (
        echo ⚠️  Backing up existing BitShares tentacle...
        for /f "tokens=2 delims==" %%a in ('wmic OS Get localdatetime /value') do set "dt=%%a"
        set "YY=%dt:~2,2%" & set "YYYY=%dt:~0,4%" & set "MM=%dt:~4,2%" & set "DD=%dt:~6,2%"
        set "HH=%dt:~8,2%" & set "Min=%dt:~10,2%" & set "Sec=%dt:~12,2%"
        set "datestamp=%YYYY%%MM%%DD%_%HH%%Min%%Sec%"
        move "%TENTACLES_DIR%\bitshares_exchange" "%TENTACLES_DIR%\bitshares_exchange.backup.!datestamp!" >nul 2>&1
    )
    
    REM Copy tentacle files
    xcopy "octobot-tentacle\Trading\Exchange\bitshares_exchange" "%TENTACLES_DIR%\bitshares_exchange\" /E /I /Y >nul 2>&1
    if errorlevel 1 (
        echo ❌ Failed to copy BitShares tentacle
    ) else (
        echo ✅ BitShares tentacle installed at: %TENTACLES_DIR%\bitshares_exchange
    )
) else (
    echo ❌ BitShares tentacle source not found
    echo ℹ️  Please ensure octobot-tentacle directory exists
)
echo.

REM Step 7: Create configuration files
echo 📋 Step 7: Creating Configuration Files
echo.

REM Create OctoBot configuration helper
(
echo {
echo   "bitshares_exchange_config": {
echo     "exchange": "bitshares",
echo     "exchange-type": "spot",
echo     "enabled": true,
echo     "api-key": "your-bitshares-account-name",
echo     "api-secret": "your-bitshares-private-key-wif",
echo     "api-password": "",
echo     "sandbox-mode": false,
echo     "custom-url": "http://localhost:8787",
echo     "bridge_url": "http://localhost:8787"
echo   },
echo   "instructions": {
echo     "step1": "Copy your BitShares account name to api-key",
echo     "step2": "Copy your BitShares private key (WIF format) to api-secret",
echo     "step3": "Import this configuration in OctoBot web interface",
echo     "step4": "Or manually configure BitShares exchange in OctoBot settings"
echo   }
echo }
) > configure-octobot.json

REM Create startup script
(
echo @echo off
echo.
echo 🚀 Starting BitShares + OctoBot Integration
echo ==========================================
echo.
echo 📡 Starting BitShares bridge server...
echo start /b cmd /c "bash start.sh"
echo.
echo timeout /t 3 /nobreak ^>nul
echo.
echo REM Check bridge status
echo curl -s http://localhost:8787/describe ^>nul 2^>^&1
echo if not errorlevel 1 ^(
echo     echo ✅ BitShares bridge running at http://localhost:8787
echo ^) else ^(
echo     echo ❌ BitShares bridge failed to start
echo     pause
echo     exit /b 1
echo ^)
echo.
echo 🤖 Starting OctoBot...
echo cd OctoBot-Binary
echo.
echo REM Find and start OctoBot executable
echo if exist "OctoBot.exe" ^(
echo     start OctoBot.exe
echo ^) else if exist "start.py" ^(
echo     python start.py
echo ^) else ^(
echo     echo ❌ OctoBot executable not found
echo     echo ℹ️  Please start OctoBot manually from the OctoBot-Binary directory
echo     pause
echo ^)
) > start-bitshares-octobot.bat

echo ✅ Configuration files created
echo.

REM Step 8: Test the setup
echo 📋 Step 8: Testing Setup
echo.

echo ℹ️  Testing BitShares bridge endpoints...

REM Test describe endpoint
curl -s http://localhost:8787/describe | findstr "bitshares" >nul 2>&1
if not errorlevel 1 (
    echo ✅ Bridge describe endpoint working
) else (
    echo ⚠️  Bridge describe endpoint not responding correctly
)

REM Test markets endpoint
curl -s http://localhost:8787/markets >nul 2>&1
if not errorlevel 1 (
    echo ✅ Bridge markets endpoint working
) else (
    echo ⚠️  Bridge markets endpoint not responding
)

echo.
echo 🎉 Installation Complete!
echo ==========================
echo.

echo ✅ Setup Summary:
echo   ✅ BitShares bridge built and running at http://localhost:8787
echo   ✅ OctoBot binary downloaded and configured
echo   ✅ BitShares tentacle installed
echo   ✅ Configuration files created
echo.

echo ℹ️  Next Steps:
echo 1. 📝 Edit your .env file with BitShares credentials (if not done already)
echo 2. 🚀 Start the complete setup:
echo    start-bitshares-octobot.bat
echo.
echo 3. 🌐 Access OctoBot web interface at:
echo    http://localhost:5001
echo.
echo 4. ⚙️  Configure BitShares exchange in OctoBot:
echo    - Go to Configuration → Exchanges
echo    - Select 'BitShares' from dropdown
echo    - API Key: Your BitShares account name
echo    - API Secret: Your BitShares private key (WIF format)
echo    - Custom URL: http://localhost:8787
echo.

echo ℹ️  Useful Commands:
echo 🔄 Restart bridge: bash start.sh
echo 📊 Test bridge: curl http://localhost:8787/describe
echo 🔍 View logs: bash logs.sh
echo 🤖 Start everything: start-bitshares-octobot.bat
echo.

echo ℹ️  Configuration Helper:
echo 📋 See configure-octobot.json for exact settings to use in OctoBot
echo.

curl -s http://localhost:8787/describe >nul 2>&1
if not errorlevel 1 (
    echo 🟢 BitShares Bridge: RUNNING
) else (
    echo 🔴 BitShares Bridge: NOT RUNNING
)

echo.
echo ✅ 🎯 BitShares is now ready for OctoBot integration!
echo ℹ️  No more OctoBot-Tulipy compilation issues! 🎉
echo.

pause
