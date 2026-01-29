# Dotfiles

GNU Stow configuration management for T480 and MacMini Asahi.

## Structure

- `bash/` - Bash shell configurations (.bashrc, .bash_profile, .inputrc)
- `git/` - Git configuration files
- `tmux/` - Tmux configuration
- `vim/` - Vim configuration
- `foot/` - Foot terminal configuration  
- `nb/` - nb CLI configuration
- `scripts/` - Installation and maintenance scripts

## Usage

### Install all packages
```bash
cd ~/dotfiles
stow bash git tmux vim foot nb
```

### Install individual packages
```bash
stow bash        # Install bash configs only
stow git tmux    # Install git and tmux configs
```

### Remove packages
```bash
stow -D bash     # Remove bash symlinks
```

## Git Workflow

### Commit changes
```bash
git add .
git commit -m "Update configurations"
git push
```

### Sync on new machine
```bash
git clone git@srv-m1m:3000:ch1ch0/dotfiles.git ~/dotfiles
cd ~/dotfiles
stow bash git tmux vim foot nb
```

## Machines

- **T480**: Primary development machine (Fedora Linux)
- **MacMini Asahi**: Headless server (Fedora Asahi Linux)

## Repository

- **Source**: Forgejo at http://srv-m1m:3000/ch1ch0/dotfiles
- **Remote**: git@srv-m1m:3000:ch1ch0/dotfiles.git

## Notes

- Uses GNU Stow for symlink management
- Platform-agnostic configurations where possible
- Version-controlled for cross-machine consistency