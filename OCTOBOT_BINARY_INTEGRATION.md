# OctoBot Binary Integration - BitShares Exchange

This guide shows you how to add BitShares as a selectable exchange in your OctoBot binary installation.

## 🎯 What You Need

1. **BitShares CCXT Bridge** (this project) running locally
2. **OctoBot binary** installed on your system
3. **BitShares account** with private key for trading

## 🚀 Step-by-Step Integration

### Step 1: Start BitShares Bridge Server

```bash
# In your bitshares-ccxt-bridge directory
./setup-octobot.sh
```

This will:

- Build the bridge
- Start the server on `http://localhost:8787`
- Verify it's working

### Step 2: Install BitShares Tentacle in OctoBot

#### Method A: Copy Tentacle Files (Recommended)

1. **Locate your OctoBot installation directory:**
   - Windows: Usually in `C:\Users\[username]\AppData\Local\OctoBot\`
   - Linux/Mac: Usually in `~/.local/share/OctoBot/` or `/opt/OctoBot/`

2. **Copy the tentacle to OctoBot:**

   ```bash
   # Copy the entire bitshares_exchange folder to OctoBot's tentacles directory
   cp -r octobot-tentacle/Trading/Exchange/bitshares_exchange /path/to/octobot/tentacles/Trading/Exchange/
   ```

3. **Restart OctoBot** to load the new tentacle

#### Method B: Using OctoBot Tentacle Manager (Advanced)

If you have OctoBot source code or developer environment:

```bash
# In your OctoBot directory
python -m tentacles_manager install_tentacle /path/to/bitshares-ccxt-bridge/octobot-tentacle/Trading/Exchange/bitshares_exchange
```

### Step 3: Configure BitShares in OctoBot

1. **Open OctoBot Web Interface** (usually `http://localhost:5001`)

2. **Go to Configuration → Exchanges**

3. **Add BitShares Exchange:**
   - **Exchange Name**: Select "BitShares" from dropdown (should now be available)
   - **API Key**: Your BitShares account name (e.g., `your-account-name`)
   - **API Secret**: Your BitShares private key (WIF format, starts with 5...)
   - **Sandbox Mode**: Disabled
   - **Additional Settings**:
     - **Bridge URL**: `http://localhost:8787` (if configurable)

4. **Test Connection** - OctoBot should successfully connect to BitShares

5. **Save Configuration**

### Step 4: Verify Integration

1. **Check Exchange Status:**
   - Go to OctoBot Dashboard
   - Verify "BitShares" appears in connected exchanges
   - Check that your account balance is displayed

2. **Test Trading Pairs:**
   - Your BitShares tokens should appear: BTS, NESS, SCH, NCH, etc.
   - Major pairs like BTS/USDT, BTS/USD should be available

3. **Test Basic Operations:**
   - View portfolio/balance
   - Check market data feeds
   - Place a small test order (optional)

## 🔧 Alternative Integration Methods

### Method 1: Configuration File Edit (Advanced)

If OctoBot doesn't show BitShares in the dropdown:

1. **Stop OctoBot**

2. **Edit OctoBot's exchange configuration:**

   ```bash
   # Find OctoBot's config directory
   # Edit the exchanges configuration file
   nano ~/.local/share/OctoBot/config/exchanges.json
   ```

3. **Add BitShares configuration:**

   ```json
   {
     "bitshares": {
       "enabled": true,
       "exchange-type": "spot",
       "api-key": "your-bitshares-account",
       "api-secret": "your-private-key",
       "api-password": "",
       "sandbox-mode": false,
       "custom-url": "http://localhost:8787"
     }
   }
   ```

4. **Restart OctoBot**

### Method 2: Environment Variables

Set environment variables before starting OctoBot:

```bash
export BITSHARES_API_KEY="your-bitshares-account"
export BITSHARES_API_SECRET="your-private-key"
export BITSHARES_BRIDGE_URL="http://localhost:8787"

# Start OctoBot
./OctoBot
```

## 🛠️ Troubleshooting

### Issue: "BitShares not found in exchange list"

#### Solution 1: Manual Tentacle Installation

```bash
# Ensure tentacle is in correct location
ls /path/to/octobot/tentacles/Trading/Exchange/bitshares_exchange/

# Should show:
# __init__.py
# bitshares_exchange.py
# metadata.json
```

#### Solution 2: Check OctoBot Logs

```bash
# Check OctoBot logs for tentacle loading errors
tail -f ~/.local/share/OctoBot/logs/OctoBot.log
```

#### Solution 3: Force Tentacle Reload

```bash
# In OctoBot directory
python -m tentacles_manager reload_tentacle bitshares_exchange
```

### Issue: "Connection failed to BitShares"

**Check Bridge Server:**

```bash
# Test if bridge is running
curl http://localhost:8787/describe

# Should return: {"id":"bitshares-dex","name":"BitShares DEX (CCXT bridge)"}
```

**Check Bridge Logs:**

```bash
# In bitshares-ccxt-bridge directory
./logs.sh
```

### Issue: "Authentication failed"

1. **Verify Credentials:**
   - Account name is correct (case-sensitive)
   - Private key is in WIF format (starts with 5...)
   - Account has necessary permissions

2. **Test Authentication:**

   ```bash
   # Test login via bridge API
   curl -X POST http://localhost:8787/login \
     -H "Content-Type: application/json" \
     -d '{"account":"your-account","keyOrPassword":"your-key","isPassword":false}'
   ```

### Issue: "No trading pairs available"

1. **Check Market Data:**

   ```bash
   curl http://localhost:8787/markets
   ```

2. **Verify Bridge Configuration:**

   ```bash
   # Check .env file
   cat .env
   
   # Should have:
   # BTS_NODE=wss://node.xbts.io/ws
   # XBTS_API=https://cmc.xbts.io/v2
   ```

## 📋 Configuration Reference

### BitShares Bridge Settings (.env)

```env
# BitShares Network
BTS_NODE=wss://node.xbts.io/ws
BTS_ACCOUNT=your-bitshares-account
BTS_WIF=your-private-key-here

# API Settings
XBTS_API=https://cmc.xbts.io/v2
PORT=8787
NODE_ENV=production
```

### OctoBot Exchange Settings

```json
{
  "exchange": "bitshares",
  "api_key": "your-bitshares-account",
  "api_secret": "your-private-key-wif",
  "sandbox": false,
  "custom_url": "http://localhost:8787"
}
```

## 🎉 Success Indicators

When properly integrated, you should see:

✅ **In OctoBot Dashboard:**

- BitShares listed as connected exchange
- Your BTS balance displayed
- Available trading pairs (BTS/USDT, BTS/CNY, etc.)
- Your custom tokens (NESS, SCH, NCH) available

✅ **In OctoBot Logs:**

```log
[INFO] BitShares exchange initialized successfully
[INFO] Connected to BitShares DEX via http://localhost:8787
[INFO] Loaded 150+ trading pairs from BitShares
```

✅ **Trading Capabilities:**

- Place buy/sell orders
- Cancel orders
- View order history
- Monitor portfolio performance
- Execute automated strategies

## 🔒 Security Notes

1. **Keep Bridge Local:** The bridge server should only run on localhost for security
2. **Secure Credentials:** Store BitShares private keys securely
3. **Dedicated Account:** Use a separate BitShares account for trading
4. **Monitor Activity:** Regularly check your BitShares account for unauthorized activity

## 📞 Support

If you encounter issues:

1. **Check Bridge Status:** `./test-ccxt-simple.sh`
2. **View Bridge Logs:** `./logs.sh`
3. **Test API Endpoints:** `curl http://localhost:8787/describe`
4. **Check OctoBot Logs:** Look for BitShares-related errors

The integration should now allow you to select "BitShares" as an exchange in your OctoBot binary and trade all your BitShares tokens seamlessly! 🚀
