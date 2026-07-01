# MacBook Setup

Ansible playbook that installs all my dev tools, apps, and preferences on a fresh MacBook.

## How It Works

```
┌─────────────────────────────────────────────────────────┐
│  New MacBook                                            │
│                                                         │
│  1. You open Terminal                                   │
│  2. Run ONE command (the bootstrap script)              │
│  3. It installs: Homebrew → Ansible → clones this repo │
│  4. Ansible reads site.yml (the "playbook")            │
│  5. Playbook says "install these apps, set these prefs"│
│  6. Ansible does it all — no manual clicking           │
│                                                         │
│  Everything runs locally on the Mac itself.             │
│  No second laptop needed.                              │
└─────────────────────────────────────────────────────────┘
```

**Ansible** is like a script that installs things — but smarter:
- It's **idempotent**: run it 10 times, same result. Already installed? It skips.
- It's **declarative**: you list WHAT you want, not HOW to install each thing.
- It's **readable**: `site.yml` is plain English YAML.

## Quick Start

On your new MacBook, open **Terminal** and paste:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/skantade/macbook-setup/main/bootstrap.sh)"
```

That's it. Go grab a coffee — it takes 20-30 minutes.

### If the repo is private

The curl won't work for private repos. Instead:

```bash
# First install the basics manually
xcode-select --install    # wait for dialog to finish
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
eval "$(/opt/homebrew/bin/brew shellenv)"
brew install ansible git

# Clone (GitHub will prompt for credentials)
git clone https://github.com/skantade/macbook-setup.git ~/.macbook-setup
cd ~/.macbook-setup

# Run
ansible-galaxy collection install community.general
ansible-playbook site.yml
```

## What Gets Installed

| Category | Tools |
|----------|-------|
| **CLI Essentials** | git, tmux, neovim, jq, yq, ffmpeg, curl, wget |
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
| **Fonts** | Fira Code, JetBrains Mono, Victor Mono, Hack Nerd Font |
| **Shell** | Oh My Zsh + Powerlevel10k + autosuggestions + syntax-highlighting |
| **macOS Prefs** | Fast key repeat, tap to click, Dock auto-hide, show hidden files |

## Re-running After Changes

Edit `vars/packages.yml`, push to GitHub, then on your Mac:

```bash
cd ~/.macbook-setup
git pull
ansible-playbook site.yml
```

Already-installed things are skipped. Only new additions get installed.

## Customization

### Add a new app

Edit `vars/packages.yml` and add it to the right category:

```yaml
# Find the cask name: brew search <app>
cask_dev_apps:
  - visual-studio-code
  - my-new-app          # ← add here
```

### Remove an app you don't want

Comment it out or delete the line in `vars/packages.yml`:

```yaml
cask_browser_apps:
  - arc
  - brave-browser
  # - firefox           # ← commented out, won't install
```

### Change macOS preferences

Edit the `macOS defaults` section in `site.yml`. Example — change Dock icon size:

```yaml
- name: Set Dock icon size
  community.general.osx_defaults:
    domain: com.apple.dock
    key: tilesize
    type: float
    value: 36    # ← smaller icons
```

## File Structure

```
.
├── bootstrap.sh         # The one script you run on a new Mac
├── site.yml             # The playbook — what to install & configure
├── vars/
│   └── packages.yml     # All packages/apps listed by category
├── inventory.yml        # Tells Ansible to run locally
├── ansible.cfg          # Ansible settings
└── requirements.yml     # Ansible plugin dependencies
```

## Key Concepts (for Ansible beginners)

| Term | What it means |
|------|---------------|
| **Playbook** (`site.yml`) | A YAML file listing tasks to execute |
| **Task** | A single action: "install X" or "set preference Y" |
| **Module** | The tool Ansible uses for a task (e.g. `homebrew_cask` for apps) |
| **Inventory** (`inventory.yml`) | Which machine(s) to run on — here it's just `localhost` |
| **Idempotent** | Safe to run multiple times — won't reinstall what's already there |
| **Collection** (`community.general`) | A plugin pack with macOS-specific modules |

## Troubleshooting

| Problem | Fix |
|---------|-----|
| Xcode dialog doesn't appear | Run `xcode-select --install` manually |
| `brew` command not found after install | Run `eval "$(/opt/homebrew/bin/brew shellenv)"` |
| Permission denied on cask install | Ensure your user is a Mac admin |
| App already installed (not via brew) | Run `brew install --cask --force <app>` |
| Playbook times out on big download | Just re-run `ansible-playbook site.yml` |
| Want to skip something | Comment it out in `vars/packages.yml` |

## Post-Setup Checklist

- [ ] Run `p10k configure` for terminal prompt setup
- [ ] Generate SSH keys: `ssh-keygen -t ed25519`
- [ ] GitHub CLI: `gh auth login`
- [ ] AWS CLI: `aws configure`
- [ ] Git identity: `git config --global user.name "..."` / `user.email`
- [ ] Open Rectangle → grant Accessibility permissions
- [ ] Open Karabiner-Elements → approve system extension
- [ ] Sign in to browsers, Slack, Zoom, Spotify
- [ ] Install enterprise apps from company Self Service / JAMF portal

## Enterprise Apps (Manual Install)

These can't be automated — install from your company portal:
- CrowdStrike Falcon
- GlobalProtect VPN
- Cisco Jabber
- Okta Verify
- Microsoft Office
- DisplayLink Manager
- Glean
