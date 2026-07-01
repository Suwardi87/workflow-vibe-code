#!/usr/bin/env bash
# ==============================================================================
# scripts/ci-check.sh — Parallel lint+test+security untuk CI/non-interactive
# ==============================================================================
# Sama seperti workflow-vibe-code.sh step 3+4, tapi parallel untuk speed.
# Wizard interaktif tetap sequential (UX lebih predictable).
#
# Usage:
#   bash scripts/ci-check.sh                  # all checks parallel
#   bash scripts/ci-check.sh --lint-only      # hanya lint
#   bash scripts/ci-check.sh --test-only      # hanya test
#   bash scripts/ci-check.sh --security-only  # hanya security
#
# Exit code: 0 = all pass, 1 = ada yang gagal
# ==============================================================================

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

# TTY guard
if [ -t 1 ]; then
    GREEN='\033[0;32m'; YELLOW='\033[1;33m'; RED='\033[0;31m'; BLUE='\033[0;34m'; NC='\033[0m'
else
    GREEN=''; YELLOW=''; RED=''; BLUE=''; NC=''
fi

# Detect stack
DETECTED_STACK=$(bash "$SCRIPT_DIR/detect-stack.sh" 2>/dev/null || echo "")
if [ -z "$DETECTED_STACK" ] || [ "$DETECTED_STACK" = "unknown" ]; then
    echo -e "${RED}❌ Stack tidak terdeteksi. ci-check butuh stack yang known.${NC}"
    exit 1
fi

# Load manifest — cek templates/ dulu (framework mode), fallback ke root ./stack.env (project mode)
STACK_FILE="$ROOT_DIR/templates/$DETECTED_STACK/stack.env"
if [ ! -f "$STACK_FILE" ]; then
    STACK_FILE="$SCRIPT_DIR/../stack.env"
fi
if [ ! -f "$STACK_FILE" ]; then
    echo -e "${RED}❌ Manifest tidak ditemukan untuk stack '$DETECTED_STACK'${NC}"
    exit 1
fi
# shellcheck disable=SC1090,SC1091
set -a; source "$STACK_FILE"; set +a

mkdir -p reports/test reports/security

# Parse mode dari argumen
MODE="${1:-all}"

# --- Helper: run command, capture status, prefix output ---
run_task() {
    local name="$1" cmd="$2" log_file="$3"
    if [ -z "$cmd" ]; then
        echo -e "${GREEN}✓ $name: skip (no command in manifest)${NC}"
        return 0
    fi
    echo -e "${BLUE}▶ $name: $cmd${NC}"
    if eval "$cmd" > "$log_file" 2>&1; then
        echo -e "${GREEN}✓ $name PASS${NC}"
        return 0
    else
        echo -e "${RED}❌ $name FAIL (lihat $log_file)${NC}"
        return 1
    fi
}

echo -e "${BLUE}============================================================${NC}"
echo -e "${BLUE}  CI Parallel Check — Stack: ${DISPLAY_NAME:-$DETECTED_STACK}${NC}"
echo -e "${BLUE}============================================================${NC}"

START=$(date +%s)
LINT_OK=true
TEST_OK=true
SECURITY_OK=true

# --- Parallel execution via job control ---
case "$MODE" in
    --lint-only)
        run_task "LINT" "${LINT_CMD:-}" "reports/test/lint.log" || LINT_OK=false
        ;;
    --test-only)
        run_task "TEST" "${TEST_CMD:-}" "reports/test/test.log" || TEST_OK=false
        ;;
    --security-only)
        SECURITY_COMB="${SECURITY_AUDIT_CMD:-}"
        [ -n "${SECURITY_EXTRA_CMD:-}" ] && SECURITY_COMB="${SECURITY_COMB:+$SECURITY_COMB; }${SECURITY_EXTRA_CMD}"
        run_task "SECURITY" "$SECURITY_COMB" "reports/security/security.log" || SECURITY_OK=false
        ;;
    all|"")
        # C8 — jalankan lint, test, security paralel
        # Background each task, capture exit codes
        (
            [ -z "${LINT_CMD:-}" ] && exit 0
            eval "$LINT_CMD" > reports/test/lint.log 2>&1
        ) &
        PID_LINT=$!

        (
            [ -z "${TEST_CMD:-}" ] && exit 0
            eval "$TEST_CMD" > reports/test/test.log 2>&1
        ) &
        PID_TEST=$!

        (
            SECURITY_COMBINED="${SECURITY_AUDIT_CMD:-}; ${SECURITY_HTML_CMD:-}; ${SECURITY_EXTRA_CMD:-}"
            [ "$SECURITY_COMBINED" = "; ; " ] && exit 0
            eval "$SECURITY_COMBINED" > reports/security/security.log 2>&1
        ) &
        PID_SECURITY=$!

        echo -e "${BLUE}▶ Lint, Test, Security jalan paralel (PIDs: $PID_LINT, $PID_TEST, $PID_SECURITY)...${NC}"
        echo -e "${BLUE}  (output individual ada di reports/test/*.log dan reports/security/*.log)${NC}"
        echo ""

        # Wait for each, capture exit codes
        wait "$PID_LINT" || LINT_OK=false
        wait "$PID_TEST" || TEST_OK=false
        wait "$PID_SECURITY" || SECURITY_OK=false

        # Report per task
        if [ "$LINT_OK" = "true" ]; then
            echo -e "${GREEN}✓ LINT PASS${NC}"
        else
            echo -e "${RED}❌ LINT FAIL${NC}"
        fi
        if [ "$TEST_OK" = "true" ]; then
            echo -e "${GREEN}✓ TEST PASS${NC}"
        else
            echo -e "${RED}❌ TEST FAIL${NC}"
        fi
        if [ "$SECURITY_OK" = "true" ]; then
            echo -e "${GREEN}✓ SECURITY PASS${NC}"
        else
            echo -e "${RED}❌ SECURITY FAIL${NC}"
        fi
        ;;
    *)
        echo "Usage: $0 [--lint-only|--test-only|--security-only|all]"
        exit 1
        ;;
esac

END=$(date +%s)
DURATION=$((END - START))

echo ""
echo -e "${BLUE}Duration: ${DURATION}s${NC}"

# Final status
if [ "$LINT_OK" = "true" ] && [ "$TEST_OK" = "true" ] && [ "$SECURITY_OK" = "true" ]; then
    echo -e "${GREEN}🎉 ALL CHECKS PASS${NC}"
    exit 0
else
    echo -e "${RED}❌ Some checks failed${NC}"
    exit 1
fi
