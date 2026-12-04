#!/bin/bash
set -e

PROM_VERSION="3.16.0"
PROM_ARCH="linux-amd64"
PROM_TAR="prometheus-${PROM_VERSION}.${PROM_ARCH}.tar.gz"
PROM_DIR="prometheus-${PROM_VERSION}.${PROM_ARCH}"

sudo apt-get update -y

if ! id -u prometheus >/dev/null 2>&1; then
    sudo useradd --system --no-create-home --shell /bin/false prometheus
fi

wget -q "https://github.com/prometheus/prometheus/releases/download/v${PROM_VERSION}/${PROM_TAR}"
tar -xzf "${PROM_TAR}"

sudo mkdir -p /data /etc/prometheus
cd "${PROM_DIR}"

sudo mv prometheus promtool /usr/local/bin/
sudo cp -r consoles/ console_libraries/ /etc/prometheus/
sudo cp prometheus.yml /etc/prometheus/prometheus.yml

sudo chown -R prometheus:prometheus /etc/prometheus/ /data/

cd ~
rm -rf "${PROM_DIR}" "${PROM_TAR}"

prometheus --version
