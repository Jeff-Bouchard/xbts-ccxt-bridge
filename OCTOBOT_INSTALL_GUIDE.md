# OctoBot Installation Guide - Windows Python 3.13 Fix

You're encountering compilation errors because OctoBot's dependencies aren't compatible with Python 3.13 yet. Here are several solutions:

## 🚀 Solution 1: Use Python 3.11 (Recommended)

OctoBot works best with Python 3.11. Install it alongside your current Python:

### Step 1: Install Python 3.11
```bash
# Download Python 3.11 from python.org
# Or use chocolatey:
choco install python311

# Or use pyenv-win:
pyenv install 3.11.9
pyenv local 3.11.9
```

### Step 2: Create Virtual Environment with Python 3.11
```bash
# Create a new virtual environment with Python 3.11
py -3.11 -m venv octobot-env

# Activate it
octobot-env\Scripts\activate

# Verify Python version
python --version  # Should show Python 3.11.x
```

### Step 3: Install OctoBot
```bash
# Install OctoBot in the Python 3.11 environment
pip install OctoBot

# Or install from source for latest version:
git clone https://github.com/Drakkar-Software/OctoBot.git
cd OctoBot
pip install -r requirements.txt
python setup.py install
```

## 🔧 Solution 2: Use Pre-compiled OctoBot Binary

Download the pre-compiled OctoBot binary instead of installing via pip:

### Windows Binary Installation
```bash
# Download OctoBot binary from GitHub releases
# https://github.com/Drakkar-Software/OctoBot/releases

# Extract and run
./OctoBot.exe
```

Then follow the tentacle installation guide to add BitShares support.

## 🐳 Solution 3: Use Docker (Alternative)

If you prefer Docker, you can run OctoBot in a container:

```bash
# Pull OctoBot Docker image
docker pull drakkarsoftware/octobot:stable

# Run OctoBot with volume mounting for configuration
docker run -d \
  --name octobot \
  -p 5001:5001 \
  -v octobot-config:/octobot/user \
  drakkarsoftware/octobot:stable

# Access OctoBot at http://localhost:5001
```

## 🛠️ Solution 4: Fix Current Python 3.13 Environment

If you want to keep Python 3.13, try these workarounds:

### Install Pre-compiled Wheels
```bash
# Try installing pre-compiled wheels
pip install --only-binary=all OctoBot

# If that fails, install dependencies separately
pip install numpy==1.24.3 cython==0.29.36
pip install --no-build-isolation OctoBot-Tulipy
pip install OctoBot
```

### Use Conda Instead of Pip
```bash
# Install Anaconda/Miniconda first, then:
conda create -n octobot python=3.11
conda activate octobot
conda install -c conda-forge numpy cython
pip install OctoBot
```

## 🎯 Recommended Approach for BitShares Integration

**For fastest setup:**

1. **Use Python 3.11** (most compatible)
2. **Install OctoBot binary** (no compilation needed)
3. **Use our tentacle installer** to add BitShares

```bash
# Quick setup commands:
py -3.11 -m venv octobot-env
octobot-env\Scripts\activate
pip install OctoBot

# Then install BitShares tentacle:
./install-octobot-tentacle.sh
```

## 🔍 Verify Installation

Once OctoBot is installed:

```bash
# Test OctoBot installation
python -c "import octobot; print('OctoBot installed successfully!')"

# Start OctoBot
octobot start

# Access web interface at http://localhost:5001
```

## 📋 Next Steps After OctoBot Installation

1. **Start BitShares Bridge:**
   ```bash
   ./setup-octobot.sh
   ```

2. **Install BitShares Tentacle:**
   ```bash
   ./install-octobot-tentacle.sh
   ```

3. **Configure in OctoBot Web Interface:**
   - Go to http://localhost:5001
   - Navigate to Configuration → Exchanges
   - Select "BitShares" from dropdown
   - Enter your BitShares credentials

## 🚨 Troubleshooting

### If you still get compilation errors:
```bash
# Clear pip cache
pip cache purge

# Upgrade build tools
pip install --upgrade pip setuptools wheel cython

# Install with no cache
pip install --no-cache-dir OctoBot
```

### If OctoBot starts but BitShares isn't available:
```bash
# Verify tentacle installation
ls ~/.local/share/OctoBot/tentacles/Trading/Exchange/bitshares_exchange/

# Check OctoBot logs
tail -f ~/.local/share/OctoBot/logs/OctoBot.log
```

## 🎉 Success Indicators

You'll know everything is working when:

✅ OctoBot starts without errors
✅ Web interface loads at http://localhost:5001  
✅ "BitShares" appears in exchange dropdown
✅ BitShares bridge responds at http://localhost:8787
✅ You can configure BitShares credentials in OctoBot

The Python 3.13 compatibility issues should be resolved in future OctoBot releases, but for now, Python 3.11 is your best bet for a smooth experience!
