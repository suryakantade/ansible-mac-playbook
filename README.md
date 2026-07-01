# MacBook Setup Playbook

Ansible playbook to provision a new MacBook with development tools, applications, and system preferences. Designed to run remotely from another laptop over SSH.

## What Gets Installed

| Category | Examples |
|----------|----------|
| **CLI Tools** | git, tmux, neovim, jq, yq, ffmpeg, curl, wget |
| **Modern CLI** | bat, ripgrep, fd, fzf, eza, zoxide, lazygit, htop, btop |
| **DevOps** | terraform, helm, k9s, kind, kubectx, stern, gh, docker, trivy |
| **Languages** | Go, Python (pyenv), Node.js (fnm), Rust, Java 21, Java 8 |
| **IDEs** | VS Code, IntelliJ IDEA, GoLand, PyCharm, Sublime Text |
| **Terminals** | iTerm2, Warp |
| **Browsers** | Arc, Brave, Chrome, Firefox |
| **Productivity** | Raycast, Rectangle, Obsidian, Notion, Figma, Krita |
| **System Utils** | Stats, HiddenBar, MonitorControl, Alt-Tab, Karabiner |
| **Communication** | Slack, Zoom, Discord |
| **Media** | VLC, Spotify, IINA |
| **Fonts** | Fira Code, JetBrains Mono, Victor Mono, Hack Nerd Font, etc. |
| **Shell** | Oh My Zsh + Powerlevel10k + zsh-autosuggestions + syntax-highlighting |
| **macOS Prefs** | Fast key repeat, tap to click, Dock auto-hide, show hidden files |

## Prerequisites

### On the controller laptop (where you run Ansible)

```bash
# Install Ansible
pip install ansible

# Install required collections
ansible-galaxy collection install -r requirements.yml
```

### On the new MacBook (target)

1. Complete the initial macOS setup wizard
2. Enable Remote Login:
   - **System Settings → General → Sharing → Remote Login → ON**
3. Note the IP address:
   - **System Settings → Network** (or run `ipconfig getifaddr en0`)

## Usage

### Basic run

```bash
ansible-playbook site.yml \
  -e target_ip=192.168.1.100 \
  -e target_user=skantade \
  --ask-pass
```

### With sudo password (for system-level changes)

```bash
ansible-playbook site.yml \
  -e target_ip=192.168.1.100 \
  -e target_user=skantade \
  --ask-pass \
  --ask-become-pass
```

### Using SSH key instead of password

```bash
# First copy your SSH key to the new Mac
ssh-copy-id skantade@192.168.1.100

# Then run without --ask-pass
ansible-playbook site.yml \
  -e target_ip=192.168.1.100 \
  -e target_user=skantade
```

### Run specific sections only (using tags)

```bash
# Only install CLI tools
ansible-playbook site.yml \
  -e target_ip=192.168.1.100 \
  -e target_user=skantade \
  --tags cli

# Only configure macOS defaults
ansible-playbook site.yml \
  -e target_ip=192.168.1.100 \
  -e target_user=skantade \
  --tags macos
```

### Dry run (check what would change)

```bash
ansible-playbook site.yml \
  -e target_ip=192.168.1.100 \
  -e target_user=skantade \
  --check --diff
```

### Run locally on the same machine

```bash
ansible-playbook site.yml \
  -e target_ip=127.0.0.1 \
  -e target_user=$(whoami) \
  --connection=local
```

## Customization

### Add or remove packages

Edit `vars/packages.yml` — packages are organized by category. Comment out or remove any you don't need.

### Skip enterprise apps

The playbook does NOT install enterprise/managed apps (CrowdStrike, GlobalProtect, Okta Verify, Microsoft Office, etc.). These must be installed through your company's JAMF/Self Service portal.

### macOS preferences

System preferences are set in the `macOS defaults` section of `site.yml`. Common tweaks:
- Key repeat speed
- Dock behavior (auto-hide, icon size)
- Finder settings (hidden files, path bar)
- Trackpad (tap to click, three-finger drag)
- Screenshots (format, location)

## Project Structure

```
.
├── README.md
├── ansible.cfg          # Ansible configuration (SSH pipelining, timeouts)
├── inventory.yml        # Target host definition
├── requirements.yml     # Ansible Galaxy dependencies
├── site.yml             # Main playbook
└── vars/
    └── packages.yml     # All packages and apps organized by category
```

## Troubleshooting

### "Permission denied" errors

Homebrew on macOS doesn't need sudo. If you get permission errors for cask installs, the target user may need to be an admin on the Mac.

### Slow cask installs

Large apps (Android Studio, Docker) download directly — this can take time on slow connections. The playbook is idempotent, so you can safely re-run if it times out.

### App already exists

If an app was already installed manually (not via Homebrew), the cask install may skip it. Use `brew install --cask --force <app>` to override.

### SSH connection refused

Make sure Remote Login is enabled on the target Mac and that you can `ssh user@ip` manually first.

## Post-Setup Checklist

After the playbook completes:

- [ ] Run `p10k configure` to set up your terminal prompt
- [ ] Generate SSH keys: `ssh-keygen -t ed25519`
- [ ] Authenticate GitHub CLI: `gh auth login`
- [ ] Configure AWS CLI: `aws configure`
- [ ] Set git identity: `git config --global user.name "Your Name"` / `user.email`
- [ ] Open Rectangle → grant Accessibility permissions
- [ ] Open Karabiner-Elements → approve system extension
- [ ] Sign in to browsers, Slack, Zoom, Spotify, etc.
- [ ] Install enterprise apps from Self Service / JAMF portal
- [ ] Restore dotfiles (`.zshrc`, `.p10k.zsh`, `.gitconfig`) from backup if available
