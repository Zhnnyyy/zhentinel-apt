#!/usr/bin/env bash
set -euo pipefail

# Zhentinel APT Repository Setup & Installer
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/Zhnnyyy/zhentinel-apt/gh-pages/install.sh | sudo bash

DEFAULT_APT_URL="https://raw.githubusercontent.com/Zhnnyyy/zhentinel-apt/gh-pages"
if [[ "$DEFAULT_APT_URL" != http* ]]; then
    DEFAULT_APT_URL="https://raw.githubusercontent.com/Zhnnyyy/zhentinel-apt/gh-pages"
fi
APT_REPO_URL="${ZHENTINEL_APT_URL:-$DEFAULT_APT_URL}"
APT_REPO_URL="${APT_REPO_URL%/}"

if [ "$(id -u)" -ne 0 ]; then
    echo "Error: Please run this installer as root (e.g., curl -fsSL ${APT_REPO_URL}/install.sh | sudo bash)." >&2
    exit 1
fi

if ! command -v apt-get >/dev/null 2>&1; then
    echo "Error: apt-get not found. This installer supports Debian and Ubuntu systems." >&2
    exit 1
fi

echo "==> Installing prerequisites (curl, gnupg, ca-certificates)..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq curl gnupg ca-certificates

echo "==> Adding Zhentinel APT GPG signing key..."
mkdir -p /usr/share/keyrings
curl -fsSL "${APT_REPO_URL}/zhentinel.gpg" | gpg --dearmor --yes -o /usr/share/keyrings/zhentinel.gpg
chmod 644 /usr/share/keyrings/zhentinel.gpg

ARCH=$(dpkg --print-architecture)
echo "==> Adding Zhentinel APT source (${ARCH})..."
echo "deb [arch=${ARCH} signed-by=/usr/share/keyrings/zhentinel.gpg] ${APT_REPO_URL} stable main" > /etc/apt/sources.list.d/zhentinel.list

echo "==> Installing zhentinel via apt..."
apt-get update
apt-get install -y zhentinel
