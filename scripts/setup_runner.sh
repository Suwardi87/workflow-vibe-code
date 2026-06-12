#!/bin/bash
# Script untuk setup GitHub Actions Self-Hosted Runner di VPS
# Dan menginstall dependensi yang diperlukan untuk CI/CD Pipeline

set -e

# Warna output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0;40m'

echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}   Setup GitHub Self-Hosted Runner & Dependencies untuk VPS  ${NC}"
echo -e "${BLUE}============================================================${NC}"

# 1. Cek User
if [ "$USER" == "root" ]; then
    echo -e "${RED}Error: Jangan jalankan script ini sebagai root!${NC}"
    echo -e "Silakan buat user deploy, masukkan ke grup sudo & docker, lalu jalankan script ini sebagai user deploy."
    echo -e "Contoh:"
    echo -e "  adduser deploy"
    echo -e "  usermod -aG sudo,docker deploy"
    echo -e "  su - deploy"
    exit 1
fi

# 2. Cek Docker & Docker Compose
echo -e "${YELLOW}[1/4] Memeriksa Docker & Docker Compose...${NC}"
if ! command -v docker &> /dev/null; then
    echo -e "${YELLOW}Docker tidak ditemukan. Menginstal Docker...${NC}"
    sudo apt update && sudo apt install -y curl git
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker $USER
    echo -e "${GREEN}✓ Docker terinstal. Silakan log out dan log in kembali jika permission denied.${NC}"
else
    echo -e "${GREEN}✓ Docker sudah terpasang: $(docker --version)${NC}"
fi

# 3. Install Bahasa & Build Tool (Go, Node, Python)
echo -e "${YELLOW}[2/4] Menginstal dependensi build & security scanner...${NC}"
sudo apt update && sudo apt install -y python3 python3-pip make gcc jq

# Install Node.js (v20 LTS) jika belum ada
if ! command -v node &> /dev/null; then
    echo -e "${YELLOW}Menginstal Node.js...${NC}"
    curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
    sudo apt install -y nodejs
else
    echo -e "${GREEN}✓ Node.js sudah terpasang: $(node -v)${NC}"
fi

# Install Go (1.22+) jika belum ada
if ! command -v go &> /dev/null; then
    echo -e "${YELLOW}Menginstal Go...${NC}"
    GO_VERSION="1.22.4"
    curl -OL "https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz"
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf "go${GO_VERSION}.linux-amd64.tar.gz"
    rm "go${GO_VERSION}.linux-amd64.tar.gz"
    
    # Tambahkan Go ke PATH (.profile)
    if ! grep -q "/usr/local/go/bin" ~/.profile; then
        echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> ~/.profile
        export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin
    fi
    source ~/.profile || true
else
    echo -e "${GREEN}✓ Go sudah terpasang: $(go version)${NC}"
fi

# Install Security Scanners (gosec, govulncheck, npm-audit-html)
export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin

echo -e "${YELLOW}Menginstal gosec...${NC}"
if ! command -v gosec &> /dev/null; then
    curl -sfL https://raw.githubusercontent.com/securego/gosec/master/install.sh | sh -s -- -b $(go env GOPATH)/bin v2.20.0
fi
echo -e "${GREEN}✓ gosec terpasang: $(gosec -version 2>&1 | head -n 1)${NC}"

echo -e "${YELLOW}Menginstal govulncheck...${NC}"
if ! command -v govulncheck &> /dev/null; then
    go install golang.org/x/vuln/cmd/govulncheck@latest
fi
echo -e "${GREEN}✓ govulncheck terpasang.${NC}"

echo -e "${YELLOW}Menginstal npm-audit-html...${NC}"
if ! command -v npm-audit-html &> /dev/null; then
    sudo npm install -g npm-audit-html
fi
echo -e "${GREEN}✓ npm-audit-html terpasang.${NC}"

# 4. Buat Directory Kerja & Clone Repositori jika belum ada
echo -e "${YELLOW}[3/4] Menyiapkan folder deployment...${NC}"
DEPLOY_DIR="/opt/frozen-pos"
if [ ! -d "$DEPLOY_DIR" ]; then
    sudo mkdir -p $DEPLOY_DIR
    sudo chown -R $USER:$USER $DEPLOY_DIR
fi
echo -e "${GREEN}✓ Folder deployment siap di: $DEPLOY_DIR${NC}"

# 5. Download & Configure GitHub Runner
echo -e "${YELLOW}[4/4] Menyiapkan GitHub Actions Runner...${NC}"

RUNNER_DIR="$HOME/actions-runner"
if [ -d "$RUNNER_DIR" ]; then
    echo -e "${YELLOW}Folder $RUNNER_DIR sudah ada. Melewati download runner.${NC}"
else
    mkdir -p "$RUNNER_DIR" && cd "$RUNNER_DIR"
    echo -e "Mengunduh GitHub Runner package..."
    # Gunakan versi stable terbaru
    RUNNER_VER="2.319.1"
    curl -o actions-runner-linux-x64-${RUNNER_VER}.tar.gz -L "https://github.com/actions/runner/releases/download/v${RUNNER_VER}/actions-runner-linux-x64-${RUNNER_VER}.tar.gz"
    tar xzf ./actions-runner-linux-x64-${RUNNER_VER}.tar.gz
    rm ./actions-runner-linux-x64-${RUNNER_VER}.tar.gz
    echo -e "${GREEN}✓ GitHub Runner berhasil diunduh dan diekstrak.${NC}"
fi

echo -e ""
echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN}                 SETUP DEPENDENSI SELESAI                   ${NC}"
echo -e "${GREEN}============================================================${NC}"
echo -e ""
echo -e "${YELLOW}Langkah selanjutnya untuk menghubungkan Runner ke GitHub:${NC}"
echo -e "1. Buka repositori GitHub Anda di browser."
echo -e "2. Pergi ke: ${BLUE}Settings -> Actions -> Runners -> New self-hosted runner -> Linux${NC}"
echo -e "3. Copy command configure (dimulai dengan ./config.sh ...) di bawah seksi 'Configure'."
echo -e "4. Jalankan command tersebut di dalam terminal VPS di folder: ${BLUE}$RUNNER_DIR${NC}"
echo -e "   Rekomendasi nama runner: ${GREEN}vps-frozen-pos${NC}"
echo -e "   Tambahkan label: ${GREEN}self-hosted,linux,vps${NC}"
echo -e "5. Setelah sukses konfigurasi, install dan jalankan sebagai daemon service:"
echo -e "   ${BLUE}sudo ./svc.sh install${NC}"
echo -e "   ${BLUE}sudo ./svc.sh start${NC}"
echo -e ""
echo -e "Pipeline Anda akan otomatis mendeteksi runner ini dan proses deployment akan berjalan super cepat!"
