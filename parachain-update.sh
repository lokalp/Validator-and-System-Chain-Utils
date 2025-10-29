#!/usr/bin/env bash

OWNER="paritytech"
REPO="polkadot-sdk"
BIN_NAME="polkadot-parachain"

# Requires sudo
if [ "$(sudo id -u)" != "0" ]; then
    echo "Please run as root or user with sudo privileges."
    exit 1
fi

# Fetch the latest release JSON
RESPONSE=$(curl -s -f https://api.github.com/repos/$OWNER/$REPO/releases/latest)

# Check if curl succeeded (HTTP 200 or no errors)
if [ $? -ne 0 ]; then
    echo "Error: Failed to fetch latest release. Check your internet or API access."
    exit 1
fi

# Extract tag_name
LATEST_TAG=$(echo "$RESPONSE" | grep -oP '"tag_name":\s*"\K[^"]+' | sed 's/,$//')
if [ -z "$LATEST_TAG" ]; then
    echo "Error: Could not parse tag_name from response."
    exit 1
fi

echo -e "\nLatest Polkadot SDK Release: $LATEST_TAG\n"

# Download Binary
URL="https://github.com/$OWNER/$REPO/releases/download/$LATEST_TAG/$BIN_NAME"
TMP=$(mktemp -d)
curl -L "$URL" -o "$TMP/$BIN_NAME"

# Install to correct location
sudo install -m 0755 "$TMP/$BIN_NAME" /usr/local/bin/$BIN_NAME

# Cleanup
rm -rf "$TMP"


