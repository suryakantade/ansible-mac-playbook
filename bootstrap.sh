#!/bin/bash
set -e

REPO="skantade/macbook-setup"
CLONE_DIR="$HOME/.macbook-setup"

echo "=========================================="
echo "  MacBook Setup - Bootstrap"
echo "=========================================="

# Install Xcode Command Line Tools
if ! xcode-select -p &>/dev/null; then
  echo "→ Installing Xcode Command Line Tools..."
  xcode-select --install
  echo "  Press any key after the installation completes..."
  read -n 1 -s
fi

# Install Homebrew
if ! command -v brew &>/dev/null; then
  echo "→ Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Install Ansible
if ! command -v ansible-playbook &>/dev/null; then
  echo "→ Installing Ansible..."
  brew install ansible
fi

# Install required Ansible collections
echo "→ Installing Ansible Galaxy collections..."
ansible-galaxy collection install community.general

# Clone the repo
if [ -d "$CLONE_DIR" ]; then
  echo "→ Updating existing repo..."
  git -C "$CLONE_DIR" pull
else
  echo "→ Cloning $REPO..."
  git clone "https://github.com/$REPO.git" "$CLONE_DIR"
fi

# Run the playbook locally
echo "→ Running playbook..."
cd "$CLONE_DIR"
ansible-playbook site.yml \
  -e target_ip=127.0.0.1 \
  -e target_user="$(whoami)" \
  --connection=local

echo ""
echo "=========================================="
echo "  Done! See post-setup checklist in README"
echo "=========================================="
