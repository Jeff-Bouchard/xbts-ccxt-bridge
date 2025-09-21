# OctoBot Integration Guide - BitShares CCXT Bridge

This guide explains how to integrate the BitShares CCXT Bridge with OctoBot so you can select "BitShares" as an exchange in OctoBot's interface.

## 🚀 Quick Setup

### Method 1: Local Bridge Server (Recommended)

1. **Start the BitShares Bridge Server:**

   ```bash
   cd bitshares-ccxt-bridge
   ./start.sh
   ```

   Server will run at `http://localhost:8787`

2. **Configure OctoBot:**
   - In OctoBot, go to **Configuration** → **Exchanges**
   - Add a new exchange with these settings:
     - **Exchange Name**: `bitshares`
     - **API Key**: Your BitShares account name (e.g., `your-account-name`)
     - **API Secret**: Your BitShares private key (WIF format)
     - **Sandbox Mode**: Disabled
     - **Exchange URL**: `http://localhost:8787` (if OctoBot supports custom URLs)

### Method 2: Custom CCXT Exchange (Advanced)

If OctoBot supports custom CCXT exchanges, you can install the BitShares bridge as a CCXT exchange:

1. **Install the Bridge as NPM Package:**

   ```bash
   cd bitshares-ccxt-bridge
   npm pack
   # This creates bitshares-ccxt-bridge-0.2.0.tgz
   ```

2. **Install in OctoBot's Environment:**

   ```bash
   # Navigate to OctoBot's directory
   cd /path/to/octobot
   
   # Install the BitShares bridge
   npm install /path/to/bitshares-ccxt-bridge-0.2.0.tgz
   ```

3. **Use in OctoBot Configuration:**

   ```python
   # In OctoBot's exchange configuration
   import ccxt
   from bitshares_ccxt_bridge import bitshares
   
   exchange = bitshares({
       'apiKey': 'your-bitshares-account',
       'secret': 'your-private-key-wif',
       'sandbox': False,
       'urls': {
           'api': {
               'public': 'http://localhost:8787',
               'private': 'http://localhost:8787'
           }
       }
   })
   ```

## 🔧 Configuration Details

### BitShares Bridge Configuration

1. **Create `.env` file:**

   ```bash
   cp .env.example .env
   ```

2. **Edit `.env` with your credentials:**

   ```env
   BTS_NODE=wss://node.xbts.io/ws
   BTS_ACCOUNT=your-bitshares-account-name
   BTS_WIF=your-private-key-here
   XBTS_API=https://cmc.xbts.io/v2
   PORT=8787
   NODE_ENV=production
   ```

### OctoBot Exchange Settings

When configuring BitShares in OctoBot:

- **Exchange ID**: `bitshares`
- **API Key**: Your BitShares account name
- **API Secret**: Your BitShares private key (WIF format starting with 5...)
- **Base URL**: `http://localhost:8787` (if supported)
- **Rate Limit**: 1000ms (1 request per second)

## 📊 Available Trading Pairs

The bridge supports all BitShares DEX pairs available through XBTS, including:

**Major Pairs:**

- BTS/USDT, BTS/USD, BTS/CNY, BTS/RUB
- BTC/USDT, ETH/USDT, LTC/USDT
- USDT/USDC, USD/CNY

**Your Custom Tokens:**

- BTS/NESS, BTS/SCH, BTS/NCH
- USDT/NESS, USDT/SCH, USDT/NCH
- And many more...

## 🎯 OctoBot Features Supported

✅ **Market Data:**

- Real-time price feeds
- Order book data
- Trade history
- OHLCV candlestick data

✅ **Trading:**

- Limit orders (buy/sell)
- Order cancellation
- Order modification
- Portfolio management

✅ **Account Management:**

- Balance checking
- Open orders tracking
- Trade history
- Fee information

## 🔒 Security Best Practices

1. **Use Dedicated Trading Account:**
   - Create a separate BitShares account for trading
   - Only fund it with amounts you're comfortable trading

2. **Secure Private Key Storage:**
   - Store private keys in `.env` file with restricted permissions
   - Never share or commit private keys to version control
   - Consider using BitShares account passwords instead of private keys

3. **Network Security:**
   - Run the bridge server on localhost only
   - Use firewall rules to restrict access
   - Consider VPN for remote access

## 🚨 Troubleshooting

### Common Issues

1. **"Exchange not found" in OctoBot:**
   - Ensure the bridge server is running (`./start.sh`)
   - Check that OctoBot can reach `http://localhost:8787`
   - Verify the exchange ID is exactly `bitshares`

2. **Authentication Errors:**
   - Verify your BitShares account name is correct
   - Check that your private key is in WIF format (starts with 5)
   - Ensure your account has the necessary permissions

3. **Connection Issues:**
   - Check BitShares node connectivity: `wss://node.xbts.io/ws`
   - Verify XBTS API is accessible: `https://cmc.xbts.io/v2`
   - Test the bridge endpoints manually

### Testing the Bridge

```bash
# Test basic connectivity
curl http://localhost:8787/describe

# Test market data
curl http://localhost:8787/markets

# Test ticker data
curl "http://localhost:8787/ticker?symbol=BTS/USDT"
```

## 📞 Support

If you encounter issues:

1. **Check Logs:**

   ```bash
   ./logs.sh
   ```

2. **Test API Endpoints:**

   ```bash
   ./test-ccxt-simple.sh
   ```

3. **Verify CCXT Compliance:**

   ```bash
   ./test-ccxt-compliance.sh
   ```

## 🎉 Success

Once configured, you should be able to:

- Select "BitShares" as an exchange in OctoBot
- See all your BitShares tokens and trading pairs
- Execute automated trading strategies
- Monitor your BitShares portfolio through OctoBot's interface

The bridge provides full CCXT compliance, making it seamlessly compatible with OctoBot's trading algorithms and portfolio management features.
