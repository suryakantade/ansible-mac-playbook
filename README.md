# MacBook Setup

Ansible playbook to provision a new MacBook with development tools, applications, and system preferences. Run it directly on the new machine with a single command.

## Quick Start

On your new MacBook, open Terminal and run:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/skantade/macbook-setup/main/bootstrap.sh)"
```

That's it. The bootstrap script handles everything:
1. Installs Xcode Command Line Tools
2. Installs Homebrew
3. Installs Ansible
4. Clones this repo to `~/.macbook-setup`
5. Runs the full playbook locally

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

## Usage

### Run locally (recommended)

If you already have the repo cloned:

```bash
cd ~/.macbook-setup
ansible-playbook site.yml \
  -e target_ip=127.0.0.1 \
  -e target_user=$(whoami) \
  --connection=local
```

### Run remotely from another laptop

If you prefer to provision from a different machine over SSH:

```bash
# On the new MacBook: enable Remote Login
#   System Settings → General → Sharing → Remote Login → ON

# On the controller laptop:
ansible-playbook site.yml \
  -e target_ip=192.168.1.100 \
  -e target_user=skantade \
  --ask-pass
```

### Dry run (check what would change)

```bash
ansible-playbook site.yml \
  -e target_ip=127.0.0.1 \
  -e target_user=$(whoami) \
  --connection=local \
  --check --diff
```

### Re-run after updating the repo

The playbook is idempotent — safe to re-run anytime. Pull the latest changes and run again:

```bash
cd ~/.macbook-setup
git pull
ansible-playbook site.yml \
  -e target_ip=127.0.0.1 \
  -e target_user=$(whoami) \
  --connection=local
```

## Customization

### Add or remove packages

Edit `vars/packages.yml` — packages are organized by category. Comment out or remove anything you don't need, or add new ones.

### Skip enterprise apps

The playbook does NOT install enterprise/managed apps (CrowdStrike, GlobalProtect, Okta Verify, Microsoft Office, etc.). Install these through your company's JAMF/Self Service portal after the playbook runs.

### macOS preferences

System preferences are configured in the `macOS defaults` section of `site.yml`:
- Key repeat speed
- Dock behavior (auto-hide, icon size, no bounce)
- Finder settings (hidden files, path bar, extensions)
- Trackpad (tap to click, three-finger drag)
- Screenshots (PNG format, save to Desktop)

## Project Structure

```
.
├── README.md
├── bootstrap.sh         # One-liner setup script for new Macs
├── ansible.cfg          # Ansible configuration (SSH pipelining, timeouts)
├── inventory.yml        # Target host definition (for remote execution)
├── requirements.yml     # Ansible Galaxy dependencies
├── site.yml             # Main playbook
└── vars/
    └── packages.yml     # All packages and apps organized by category
```

## Troubleshooting

### Bootstrap fails at Xcode CLI Tools

The Xcode installer opens a GUI dialog. Wait for it to complete, then press any key in Terminal to continue.

### "Permission denied" errors

Homebrew doesn't need sudo on macOS. If you get permission errors on cask installs, ensure your user is an admin on the Mac.

### Slow cask installs

Large apps (Android Studio, Docker) download directly — this can be slow. The playbook is idempotent, so re-run safely if it times out.

### App already exists

If an app was installed manually (not via Homebrew), the cask install may skip it. To force: `brew install --cask --force <app>`.

### Bootstrap script can't be fetched (private repo)

If the repo is private, you need to authenticate first:

```bash
# Install Xcode CLI tools and Homebrew manually, then:
brew install git
git clone https://github.com/skantade/macbook-setup.git ~/.macbook-setup
cd ~/.macbook-setup
./bootstrap.sh
```

Or use a GitHub PAT:

```bash
/bin/bash -c "$(curl -fsSL https://<PAT>@raw.githubusercontent.com/skantade/macbook-setup/main/bootstrap.sh)"
```

## Post-Setup Checklist

After the playbook completes:

- [ ] Run `p10k configure` to set up your terminal prompt
- [ ] Generate SSH keys: `ssh-keygen -t ed25519`
- [ ] Authenticate GitHub CLI: `gh auth login`
- [ ] Configure AWS CLI: `aws configure`
- [ ] Set git identity: `git config --global user.name "Your Name"` and `user.email`
- [ ] Open Rectangle → grant Accessibility permissions
- [ ] Open Karabiner-Elements → approve system extension
- [ ] Sign in to browsers, Slack, Zoom, Spotify, etc.
- [ ] Install enterprise apps from Self Service / JAMF portal
- [ ] Restore dotfiles (`.zshrc`, `.p10k.zsh`, `.gitconfig`) from backup if available
