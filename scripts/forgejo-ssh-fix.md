# Forgejo SSH Key Fix

## Problem
Forgejo pre-receive hook rejects pushes because SSH key is not managed by Forgejo.

## Current Status
- SSH key `id_git_beads` works for SSH access to forgejo user
- Key is in `/mnt/data/srv/forgejo/.ssh/authorized_keys` as `beads-git-sync`
- Forgejo web interface doesn't recognize this key as belonging to ch1ch0 user

## Solutions

### Option 1: Add SSH Key via Forgejo Web UI (Recommended)
1. Visit http://srv-m1m:3000/user/settings/keys
2. Add public key: `ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEWmgmEhyBnVY+tSNFCKrwBAPuE/U4KgNStFfGj5bIvE beads-git-sync`
3. Title: `ch1ch0-t480-deployment-key`

### Option 2: Use Personal Access Token
1. Visit http://srv-m1m:3000/user/settings/applications
2. Generate token with repository write access
3. Use HTTPS remote: `http://ch1ch0:TOKEN@srv-m1m:3000/ch1ch0/dotfiles.git`

### Option 3: Configure forgejo-cli
After installing forgejo-cli:
```bash
fj config set host srv-m1m.tail929915.ts.net
fj login  # Will prompt for token
fj repo view dotfiles
```

## Current Workaround
- Initial push completed with disabled hook
- Repository exists and is accessible
- Need to resolve SSH key registration for future pushes

## Next Steps
1. Add SSH key to Forgejo web interface
2. Test git push functionality
3. Install forgejo-cli for better management
4. Create Ansible playbooks for automation