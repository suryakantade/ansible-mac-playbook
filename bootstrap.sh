#!/bin/bash
set -e

REPO="skantade/macbook-setup"
CLONE_DIR="$HOME/.macbook-setup"

echo "=========================================="
echo "  MacBook Setup - Bootstrap"
echo "=========================================="
echo ""

# Step 1: Xcode Command Line Tools
if ! xcode-select -p &>/dev/null; then
  echo "→ Step 1/5: Installing Xcode Command Line Tools..."
  xcode-select --install
  echo ""
  echo "  A dialog box will appear. Click 'Install' and wait."
  echo "  Press any key here AFTER it finishes..."
  read -n 1 -s
else
  echo "→ Step 1/5: Xcode Command Line Tools ✓ (already installed)"
fi

# Step 2: Homebrew
if ! command -v brew &>/dev/null; then
  echo "→ Step 2/5: Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv)"
else
  echo "→ Step 2/5: Homebrew ✓ (already installed)"
fi

# Step 3: Ansible
if ! command -v ansible-playbook &>/dev/null; then
  echo "→ Step 3/5: Installing Ansible..."
  brew install ansible
else
  echo "→ Step 3/5: Ansible ✓ (already installed)"
fi

# Install required Ansible collection
ansible-galaxy collection install community.general --force-with-deps 2>/dev/null

# Step 4: Clone repo
if [ -d "$CLONE_DIR" ]; then
  echo "→ Step 4/5: Updating repo..."
  git -C "$CLONE_DIR" pull
else
  echo "→ Step 4/5: Cloning repo..."
  git clone "https://github.com/$REPO.git" "$CLONE_DIR"
fi

# Step 5: Run Ansible
echo "→ Step 5/5: Running playbook (this will take a while)..."
echo ""
cd "$CLONE_DIR"
ansible-playbook site.yml

echo ""
echo "=========================================="
echo "  All done! Check the post-setup steps"
echo "  in the README for what to do next."
echo "=========================================="
