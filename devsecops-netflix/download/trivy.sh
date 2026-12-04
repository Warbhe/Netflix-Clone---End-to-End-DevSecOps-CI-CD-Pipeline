
#!/bin/bash
set -euo pipefail

echo "======================================"
echo " Installing Trivy Security Scanner"
echo "======================================"

# STEP 1: Update system and install prerequisites

sudo apt-get update -y

sudo apt-get install -y \
    wget \
    curl \
    gnupg \
    ca-certificates \
    apt-transport-https

# STEP 2: Create keyring directory

sudo install -m 0755 -d /usr/share/keyrings

# STEP 3: Download and configure Trivy GPG key

echo "Adding Trivy GPG key..."

curl -fsSL \
https://aquasecurity.github.io/trivy-repo/deb/public.key | \
sudo gpg --dearmor --yes \
-o /usr/share/keyrings/trivy.gpg

sudo chmod 644 /usr/share/keyrings/trivy.gpg

# STEP 4: Add official Trivy repository

echo "Adding Trivy repository..."

sudo rm -f /etc/apt/sources.list.d/trivy.list

echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" | \
sudo tee /etc/apt/sources.list.d/trivy.list > /dev/null

# STEP 5: Update repository and install Trivy

echo "Installing Trivy..."

sudo apt-get update -y

sudo apt-get install -y trivy

# STEP 6: Verify installation

echo ""
echo "======================================"
echo " TRIVY INSTALLATION VERIFICATION"
echo "======================================"

trivy --version

echo ""
echo "Checking Trivy installation..."

if command -v trivy >/dev/null 2>&1; then
    echo "Trivy installed successfully!"
else
    echo "Trivy installation failed!"
    exit 1
fi

echo ""
echo "======================================"
echo " TRIVY SETUP COMPLETED SUCCESSFULLY"
echo "======================================"
