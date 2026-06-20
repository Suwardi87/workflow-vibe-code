#!/usr/bin/env bash
# ==============================================================================
# scripts/preflight-check.sh — Pre-flight check sebelum wizard jalan
# ==============================================================================
# Verifikasi: disk space, network, required tools versi, git state.
# Dipanggil oleh workflow-vibe-code.sh di awal (sebelum commit).
#
# Exit codes:
#   0 = all clear
#   1 = critical issue (tool wajib hilang, disk penuh)
# ==============================================================================

set -euo pipefail

# TTY guard
if [ -t 1 ]; then
    GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; NC='\033[0m'
else
    GREEN=''; YELLOW=''; RED=''; NC=''
fi

WARN_COUNT=0
ERR_COUNT=0

warn() { echo -e "${YELLOW}⚠ $*${NC}"; WARN_COUNT=$((WARN_COUNT + 1)); }
err()  { echo -e "${RED}❌ $*${NC}"; ERR_COUNT=$((ERR_COUNT + 1)); }
ok()   { echo -e "${GREEN}✓ $*${NC}"; }

echo -e "${YELLOW}[0/5] Pre-flight check...${NC}"

# --- 1. Git state ---
if git rev-parse --git-dir >/dev/null 2>&1; then
    ok "git repo: $(git rev-parse --show-toplevel 2>/dev/null || echo '?')"
else
    err "Bukan git repo. Jalankan 'git init' dulu."
    exit 1
fi

if [ -n "$(git status --porcelain -uno 2>/dev/null)" ]; then
    : # OK, ada perubahan staged/unstaged (akan di-handle wizard)
fi

# --- 2. Required tools ---
for tool in bash git; do
    if command -v "$tool" >/dev/null 2>&1; then
        ok "$tool: $(command -v "$tool")"
    else
        err "$tool tidak ditemukan — wajib untuk wizard"
    fi
done

# --- 3. Disk space (minimum 100MB bebas) ---
DISK_FREE_MB=$(df -m . 2>/dev/null | awk 'NR==2 {print $4}')
if [ -n "${DISK_FREE_MB:-}" ]; then
    if [ "$DISK_FREE_MB" -lt 100 ]; then
        err "Disk space kritis: ${DISK_FREE_MB}MB bebas (butuh min 100MB)"
    elif [ "$DISK_FREE_MB" -lt 500 ]; then
        warn "Disk space rendah: ${DISK_FREE_MB}MB bebas"
    else
        ok "Disk space: ${DISK_FREE_MB}MB bebas"
    fi
fi

# --- 4. Network (untuk npx/npm/pip kalau perlu install) ---
if ping -c 1 -W 2 8.8.8.8 >/dev/null 2>&1; then
    ok "Network: online"
else
    warn "Network: offline (mungkin package install akan gagal)"
fi

# --- 5. Stack-specific tools (C6 — info-only, jangan block) ---
# Cari tahu stack dulu
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DETECTED_STACK=""
if [ -x "$SCRIPT_DIR/detect-stack.sh" ]; then
    DETECTED_STACK=$(bash "$SCRIPT_DIR/detect-stack.sh" 2>/dev/null || echo "")
fi

if [ -n "$DETECTED_STACK" ] && [ "$DETECTED_STACK" != "unknown" ]; then
    RUNTIME=$(bash "$SCRIPT_DIR/read-stack.sh" "$DETECTED_STACK" RUNTIME_DEPS "" 2>/dev/null || echo "")
    for rt in $RUNTIME; do
        case "$rt" in
            node)
                if command -v node >/dev/null 2>&1; then
                    ok "node: $(node -v)"
                else
                    warn "node tidak terinstal (diperlukan stack $DETECTED_STACK)"
                fi
                ;;
            python)
                if command -v python3 >/dev/null 2>&1; then
                    ok "python3: $(python3 --version)"
                else
                    warn "python3 tidak terinstal (diperlukan stack $DETECTED_STACK)"
                fi
                ;;
            flutter)
                if command -v flutter >/dev/null 2>&1; then
                    ok "flutter: $(flutter --version 2>&1 | head -1)"
                else
                    warn "flutter tidak terinstal (diperlukan stack $DETECTED_STACK)"
                fi
                ;;
            go)
                if command -v go >/dev/null 2>&1; then
                    ok "go: $(go version)"
                else
                    warn "go tidak terinstal (diperlukan stack $DETECTED_STACK)"
                fi
                ;;
        esac
    done
fi

echo ""
if [ "$ERR_COUNT" -gt 0 ]; then
    echo -e "${RED}❌ Pre-flight FAILED: $ERR_COUNT error, $WARN_COUNT warning${NC}"
    exit 1
elif [ "$WARN_COUNT" -gt 0 ]; then
    echo -e "${YELLOW}⚠ Pre-flight OK dengan $WARN_COUNT warning${NC}"
    exit 0
else
    echo -e "${GREEN}✓ Pre-flight OK${NC}"
    exit 0
fi
