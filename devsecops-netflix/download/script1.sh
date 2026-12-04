
#!/bin/bash
set -euo pipefail

echo "=========================================="
echo " Installing DevOps Tools on Ubuntu EC2"
echo " Terraform | kubectl | AWS CLI"
echo "=========================================="

# STEP 1: Update system and install prerequisites
sudo apt-get update -y

sudo apt-get install -y \
wget curl gnupg ca-certificates \
lsb-release unzip apt-transport-https

sudo install -m 0755 -d /etc/apt/keyrings
sudo install -m 0755 -d /usr/share/keyrings

# ==========================================
# STEP 2: INSTALL TERRAFORM
# ==========================================

echo "Installing Terraform..."

wget -O- https://apt.releases.hashicorp.com/gpg | \
sudo gpg --dearmor --yes \
-o /usr/share/keyrings/hashicorp-archive-keyring.gpg

sudo chmod 644 /usr/share/keyrings/hashicorp-archive-keyring.gpg

ARCH=$(dpkg --print-architecture)
CODENAME=$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")

echo "deb [arch=${ARCH} signed-by=/usr/share/keyrings/hashicorp-archive-keyring.gpg] https://apt.releases.hashicorp.com ${CODENAME} main" | \
sudo tee /etc/apt/sources.list.d/hashicorp.list > /dev/null

sudo apt-get update -y
sudo apt-get install -y terraform

# ==========================================
# STEP 3: INSTALL KUBECTL
# ==========================================

echo "Installing kubectl..."

# Kubernetes stable v1.37 repository
K8S_VERSION="v1.37"

curl -fsSL \
"https://pkgs.k8s.io/core:/stable:/${K8S_VERSION}/deb/Release.key" | \
sudo gpg --dearmor --yes \
-o /etc/apt/keyrings/kubernetes-apt-keyring.gpg

sudo chmod 644 /etc/apt/keyrings/kubernetes-apt-keyring.gpg

echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/${K8S_VERSION}/deb/ /" | \
sudo tee /etc/apt/sources.list.d/kubernetes.list > /dev/null

sudo apt-get update -y
sudo apt-get install -y kubectl

# ==========================================
# STEP 4: INSTALL AWS CLI V2
# ==========================================

echo "Installing AWS CLI v2..."

case "$(uname -m)" in
    x86_64)
        AWS_ARCH="x86_64"
        ;;
    aarch64)
        AWS_ARCH="aarch64"
        ;;
    *)
        echo "Unsupported architecture"
        exit 1
        ;;
esac

cd /tmp

curl -fL \
"https://awscli.amazonaws.com/awscli-exe-linux-${AWS_ARCH}.zip" \
-o awscliv2.zip

unzip -oq awscliv2.zip

if [ -x /usr/local/aws-cli/v2/current/bin/aws ]; then
    sudo ./aws/install --update
else
    sudo ./aws/install
fi

# ==========================================
# STEP 5: FINAL VERIFICATION
# ==========================================

echo ""
echo "=========================================="
echo " INSTALLATION VERIFICATION"
echo "=========================================="

echo "Terraform Version:"
terraform --version

echo ""
echo "Kubectl Version:"
kubectl version --client

echo ""
echo "AWS CLI Version:"
aws --version

echo ""
echo "=========================================="
echo " ALL TOOLS INSTALLED SUCCESSFULLY!"
echo "=========================================="

# Cleanup
rm -rf /tmp/aws /tmp/awscliv2.zip
