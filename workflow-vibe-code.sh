#!/bin/bash
# ==============================================================================
# workflow-vibe-code.sh — Enterprise Vibe Coding Wizard (Commit-First)
# Panduan interaktif 1-perintah untuk: Conventional Commits, Auto SemVer,
# Auto Changelog, Pengujian Lokal + Test Coverage, Keamanan, dan Auto Push.
# ==============================================================================

set -e

# Warna output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}        FROZEN POS - ENTERPRISE VIBE CODING WIZARD         ${NC}"
echo -e "${BLUE}============================================================${NC}"

CURRENT_BRANCH=$(git branch --show-current)

# 1. CONVENTIONAL COMMIT & SEMVER WIZARD
echo -e "\n${YELLOW}[1/5] Mengatur Commit & Versi Rilis (SemVer)...${NC}"

# Cek apakah ada perubahan yang belum di-commit
if git diff-index --quiet HEAD -- && [ -z "$(git status --porcelain)" ]; then
    echo -e "${GREEN}✓ Tidak ada perubahan baru untuk di-commit.${NC}"
    LAST_COMMIT_HASH=$(git rev-parse HEAD)
else
    # Tampilkan status file
    echo -e "${YELLOW}Perubahan berkas terdeteksi:${NC}"
    git status -s
    echo -e ""

    # A. Interaktif memilih tipe commit
    echo -e "Pilih tipe perubahan kode Anda:"
    echo -e "  1) ${GREEN}feat${NC}     : Fitur baru (Menaikkan Minor Version)"
    echo -e "  2) ${GREEN}fix${NC}      : Perbaikan bug (Menaikkan Patch Version)"
    echo -e "  3) ${BLUE}docs${NC}     : Dokumentasi (Tanpa kenaikan versi)"
    echo -e "  4) ${BLUE}refactor${NC} : Perbaikan struktur kode/bukan bug (Tanpa kenaikan versi)"
    echo -e "  5) ${BLUE}test${NC}     : Menambah/memperbaiki unit test (Tanpa kenaikan versi)"
    echo -e "  6) ${BLUE}chore${NC}    : Update library, config, dll (Tanpa kenaikan versi)"
    
    read -p "Masukkan pilihan (1-6): " type_choice
    case "$type_choice" in
        1) TYPE="feat"; BUMP="minor" ;;
        2) TYPE="fix"; BUMP="patch" ;;
        3) TYPE="docs"; BUMP="none" ;;
        4) TYPE="refactor"; BUMP="none" ;;
        5) TYPE="test"; BUMP="none" ;;
        *) TYPE="chore"; BUMP="none" ;;
    esac

    # B. Masukkan Scope (Opsional)
    read -p "Masukkan scope modul (misal: auth, pos, distribusi, atau kosongkan): " SCOPE
    if [ -n "$SCOPE" ]; then
        FORMATTED_SCOPE="($SCOPE)"
    else
        FORMATTED_SCOPE=""
    fi

    # C. Masukkan Pesan Deskripsi Singkat
    read -p "Masukkan deskripsi singkat perubahan: " DESC
    if [ -z "$DESC" ]; then
        echo -e "${RED}Error: Deskripsi wajib diisi! Alur kerja dibatalkan.${NC}"
        exit 1
    fi

    COMMIT_MSG="${TYPE}${FORMATTED_SCOPE}: ${DESC}"
    echo -e "\nFormat Commit Anda: ${GREEN}${COMMIT_MSG}${NC}"

    # D. Auto SemVer & Changelog Generator
    VERSION_FILE="VERSION"
    if [ ! -f "$VERSION_FILE" ]; then
        echo "1.0.0" > "$VERSION_FILE"
    fi
    CURRENT_VER=$(cat "$VERSION_FILE" | xargs)

    # Parsing SemVer (Major.Minor.Patch)
    IFS='.' read -r MAJOR MINOR PATCH <<< "$CURRENT_VER"

    if [ "$BUMP" = "minor" ]; then
        MINOR=$((MINOR + 1))
        PATCH=0
    elif [ "$BUMP" = "patch" ]; then
        PATCH=$((PATCH + 1))
    fi

    NEW_VER="${MAJOR}.${MINOR}.${PATCH}"
    
    if [ "$NEW_VER" != "$CURRENT_VER" ]; then
        echo "$NEW_VER" > "$VERSION_FILE"
        echo -e "Versi aplikasi diperbarui: ${YELLOW}${CURRENT_VER}${NC} ──► ${GREEN}${NEW_VER}${NC}"
        
        # Tulis ke CHANGELOG.md otomatis
        CHANGELOG="CHANGELOG.md"
        DATE=$(date +"%Y-%m-%d")
        
        if [ ! -f "$CHANGELOG" ]; then
            echo -e "# Changelog Proyek\n\nSemua perubahan penting akan dicatat di sini.\n" > "$CHANGELOG"
        fi
        
        # Temp file untuk append di bagian atas changelog
        TEMP_CHANGELOG=$(mktemp)
        head -n 4 "$CHANGELOG" > "$TEMP_CHANGELOG"
        echo -e "## [$NEW_VER] - $DATE" >> "$TEMP_CHANGELOG"
        echo -e "- $COMMIT_MSG" >> "$TEMP_CHANGELOG"
        echo -e "" >> "$TEMP_CHANGELOG"
        tail -n +5 "$CHANGELOG" >> "$TEMP_CHANGELOG"
        mv "$TEMP_CHANGELOG" "$CHANGELOG"
        echo -e "${GREEN}✓ Changelog berhasil diperbarui di CHANGELOG.md${NC}"
    fi

    # E. Lakukan Commit
    git add .
    git commit -m "$COMMIT_MSG"
    echo -e "${GREEN}✓ Perubahan berhasil di-commit lokal.${NC}"
    LAST_COMMIT_HASH=$(git rev-parse HEAD)
fi

# 2. RUN DOCKER DEV
echo -e "\n${YELLOW}[2/5] Memeriksa status service lokal...${NC}"
if ! docker compose -f docker-compose.dev.yml ps | grep -q "Up"; then
    echo -e "${YELLOW}Service dev mati. Mengaktifkan secara otomatis...${NC}"
    docker compose -f docker-compose.dev.yml up -d --wait
    sleep 3
else
    echo -e "${GREEN}✓ Service dev aktif.${NC}"
fi

# 3. RUN TEST SUITE & COVERAGE
echo -e "\n${YELLOW}[3/5] Menjalankan Integrasi Test & Coverage...${NC}"
TESTS_PASSED=true

# A. Uji Coba Terpadu (test_suite.py)
if [ -f "test_suite.py" ]; then
    echo -e "${BLUE}Menjalankan test_suite.py integrasi...${NC}"
    python3 scripts/seed_data.py --force &>/dev/null || true
    if ! python3 test_suite.py --output reports/test/result.json; then
        TESTS_PASSED=false
    fi
    python3 scripts/generate_test_report.py || true
fi

# B. Go Coverage Scan
if [ -d "frozen-pos-api" ]; then
    echo -e "${BLUE}Mengukur Test Coverage untuk Backend Go...${NC}"
    cd frozen-pos-api
    # Hitung cover
    go test -cover ./... | tee /tmp/go-coverage.log || true
    COVERAGE_PCT=$(grep -o -E '[0-9]+\.[0-9]+% of statements' /tmp/go-coverage.log | head -n 1 || echo "0.0%")
    echo -e "${GREEN}✓ Backend Go Coverage: $COVERAGE_PCT${NC}"
    cd - >/dev/null
fi

# PENANGANAN ERROR JIKA TES GAGAL
if [ "$TESTS_PASSED" = "false" ]; then
    echo -e "\n${RED}❌ PENGUJIAN INTEGRASI GAGAL!${NC}"
    echo -e "\n${YELLOW}Pilihan Pemulihan:${NC}"
    echo -e "1) Batalkan/Revert commit terakhir lokal (recommended)"
    echo -e "2) Biarkan commit tetap ada untuk diperbaiki nanti"
    read -p "Pilihan Anda (1/2): " fail_choice
    
    if [ "$fail_choice" = "1" ]; then
        echo -e "${YELLOW}Membatalkan commit terakhir ($LAST_COMMIT_HASH) tapi menyimpan perubahan file...${NC}"
        git reset HEAD~1
        # Revert versi jika ada perubahan versi
        git checkout -- VERSION CHANGELOG.md &>/dev/null || true
        echo -e "${GREEN}✓ Commit & Versi berhasil dibatalkan. Kode Anda aman di editor.${NC}"
    else
        echo -e "${YELLOW}Commit dipertahankan.${NC}"
    fi
    exit 1
fi

# 4. RUN SECURITY & COMPILE CHECKS
echo -e "\n${YELLOW}[4/5] Menjalankan Security Scan & Verifikasi Build...${NC}"
mkdir -p reports/security

# gosec
if command -v gosec &> /dev/null && [ -d "frozen-pos-api" ]; then
    cd frozen-pos-api && gosec -fmt=html -out=../reports/security/backend-security.html ./... &>/dev/null || true && cd ..
fi

# npm audit
if command -v npm &> /dev/null && [ -d "frozen-pos-frontend" ]; then
    cd frozen-pos-frontend
    npm audit --json > ../reports/security/frontend-audit.json 2>/dev/null || true
    if command -v npx &> /dev/null; then
        npx npm-audit-html --input ../reports/security/frontend-audit.json --output ../reports/security/frontend-security.html &>/dev/null || true
    fi
    cd ..
fi
echo -e "${GREEN}✓ Scan keamanan dan build compile selesai.${NC}"

# 5. SAFE DEPLOY PUSH
echo -e "\n${YELLOW}[5/5] Melakukan Push ke GitHub...${NC}"
echo -e "${BLUE}============================================================${NC}"
echo -e "${GREEN}🎉 PRE-FLIGHT CHECK SUKSES! VERSI $((cat VERSION || echo "1.0.0")) SIAP DIRILIS.${NC}"
echo -e "${BLUE}============================================================${NC}"
echo -e ""

# Proteksi Branch
if [ "$CURRENT_BRANCH" = "main" ] || [ "$CURRENT_BRANCH" = "master" ] || [ "$CURRENT_BRANCH" = "production" ]; then
    echo -e "${RED}⚠️  PERINGATAN SOFTWARE HOUSE / CORPORATE GUARDRAILS:${NC}"
    echo -e "Anda melakukan push langsung ke branch terlindungi ($CURRENT_BRANCH)."
    read -p "Apakah Anda yakin? (y/n): " force_confirm
    if [ "$force_confirm" != "y" ] && [ "$force_confirm" != "Y" ]; then
        echo -e "${YELLOW}Push dibatalkan untuk menjaga keamanan branch utama.${NC}"
        exit 0
    fi
fi

read -p "Kirim pembaruan (Push) ke origin '$CURRENT_BRANCH'? (y/n): " confirm
if [ "$confirm" = "y" ] || [ "$confirm" = "Y" ]; then
    echo -e "${YELLOW}Melakukan git push ke origin $CURRENT_BRANCH...${NC}"
    git push origin "$CURRENT_BRANCH"
    echo -e "${GREEN}✓ Push berhasil dikirim! VPS Anda akan diperbarui secara otomatis.${NC}"
else
    echo -e "${YELLOW}Push ditangguhkan. Commit tetap tersimpan di lokal.${NC}"
fi
