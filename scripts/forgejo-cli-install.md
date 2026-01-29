# Forgejo CLI Installation Plan

## Repository: https://codeberg.org/forgejo-contrib/forgejo-cli

## Installation Steps
1. Download latest binary for Linux x86_64
2. Install to /usr/local/bin/fj
3. Configure for srv-m1m.tail929915.ts.net
4. Set up authentication (personal access token or SSH)

## Commands to Execute
```bash
# Download latest release
wget https://codeberg.org/forgejo-contrib/forgejo-cli/releases/download/v0.4.0/forgejo-cli-linux-x86_64

# Install binary
sudo mv forgejo-cli-linux-x86_64 /usr/local/bin/fj
sudo chmod +x /usr/local/bin/fj

# Configure Forgejo instance
fj config set host srv-m1m.tail929915.ts.net

# Login (will prompt for token or credentials)
fj login

# Test basic functionality
fj repo view dotfiles
```

## Required Items
- Personal access token from Forgejo web UI
- Or resolve SSH key authentication issue

## Benefits
- CLI-based repository management
- Better integration than manual curl/API calls
- Automation capabilities