
#!/bin/bash
set -euo pipefail

echo "========================================="
echo " Installing Java, Jenkins and Docker"
echo "========================================="

# STEP 1: Update system and install prerequisites

sudo apt-get update -y

sudo apt-get install -y \
    wget curl gnupg ca-certificates \
    apt-transport-https fontconfig

sudo install -m 0755 -d /etc/apt/keyrings
sudo install -m 0755 -d /usr/share/keyrings

# =========================================
# STEP 2: INSTALL JAVA (TEMURIN 21 JDK)
# =========================================

echo "Installing Java 21..."

wget -qO - https://packages.adoptium.net/artifactory/api/gpg/key/public | \
sudo gpg --dearmor --yes \
-o /etc/apt/keyrings/adoptium.gpg

sudo chmod 644 /etc/apt/keyrings/adoptium.gpg

CODENAME=$(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")

echo "deb [signed-by=/etc/apt/keyrings/adoptium.gpg] https://packages.adoptium.net/artifactory/deb ${CODENAME} main" | \
sudo tee /etc/apt/sources.list.d/adoptium.list > /dev/null

sudo apt-get update -y
sudo apt-get install -y temurin-21-jdk

java --version

# =========================================
# STEP 3: INSTALL JENKINS LTS
# =========================================

echo "Installing Jenkins LTS..."

sudo curl -fsSL \
https://pkg.jenkins.io/debian-stable/jenkins.io-2026.key \
-o /usr/share/keyrings/jenkins-keyring.asc

sudo chmod 644 /usr/share/keyrings/jenkins-keyring.asc

echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/" | \
sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

sudo apt-get update -y

sudo apt-get install -y jenkins

sudo systemctl enable --now jenkins

# =========================================
# STEP 4: INSTALL DOCKER
# =========================================

echo "Installing Docker..."

sudo curl -fsSL \
https://download.docker.com/linux/ubuntu/gpg \
-o /etc/apt/keyrings/docker.asc

sudo chmod 644 /etc/apt/keyrings/docker.asc

sudo tee /etc/apt/sources.list.d/docker.sources > /dev/null <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: ${CODENAME}
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt-get update -y

sudo apt-get install -y \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin

# =========================================
# STEP 5: CONFIGURE DOCKER PERMISSIONS
# =========================================

echo "Configuring Docker permissions..."

sudo systemctl enable --now docker

# Add Ubuntu user to Docker group
if id ubuntu >/dev/null 2>&1; then
    sudo usermod -aG docker ubuntu
fi

# Add Jenkins user to Docker group
if id jenkins >/dev/null 2>&1; then
    sudo usermod -aG docker jenkins
fi

# Restart Jenkins
sudo systemctl restart jenkins

# =========================================
# STEP 6: VERIFY INSTALLATIONS
# =========================================

echo ""
echo "========================================="
echo " INSTALLATION VERIFICATION"
echo "========================================="

echo "Java Version:"
java --version

echo ""
echo "Jenkins Version:"
jenkins --version

echo ""
echo "Docker Version:"
docker --version

echo ""
echo "Docker Compose Version:"
docker compose version

echo ""
echo "Jenkins Service:"
sudo systemctl is-active jenkins

echo ""
echo "Docker Service:"
sudo systemctl is-active docker

echo ""
echo "========================================="
echo " JAVA, JENKINS AND DOCKER INSTALLED!"
echo "========================================="

echo "Jenkins Initial Admin Password:"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
