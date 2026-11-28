
#!/bin/bash

set -e

echo "======================================"
echo " Firefox installeren zonder Snap"
echo "======================================"

# Snap-versie verwijderen indien aanwezig
if command -v snap >/dev/null 2>&1; then
    if snap list firefox >/dev/null 2>&1; then
        echo "Bestaande Snap-installatie verwijderen..."
        sudo snap remove firefox
    fi
fi

# Benodigde pakketten installeren
echo "Benodigde pakketten installeren..."
sudo apt update
sudo apt install -y wget gpg

# Mozilla keyring aanmaken
echo "Mozilla signing key installeren..."
sudo install -d -m 0755 /etc/apt/keyrings

wget -q https://packages.mozilla.org/apt/repo-signing-key.gpg \
    -O- | sudo tee /etc/apt/keyrings/packages.mozilla.org.asc > /dev/null

# Mozilla repository toevoegen
echo "Mozilla repository toevoegen..."
echo "deb [signed-by=/etc/apt/keyrings/packages.mozilla.org.asc] https://packages.mozilla.org/apt mozilla main" \
    | sudo tee /etc/apt/sources.list.d/mozilla.list > /dev/null

# Mozilla repository prioriteit geven
echo "Mozilla repository instellen als voorkeursbron..."
cat <<EOF | sudo tee /etc/apt/preferences.d/mozilla > /dev/null
Package: *
Pin: origin packages.mozilla.org
Pin-Priority: 1000
EOF

# Firefox installeren
echo "Firefox installeren..."
sudo apt update
sudo apt install -y firefox

# Installatie controleren
echo ""
echo "======================================"
echo " Installatie afgerond"
echo "======================================"

firefox --version

echo ""
echo "Firefox is geïnstalleerd zonder Snap."
