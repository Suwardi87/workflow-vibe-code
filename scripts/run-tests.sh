#!/usr/bin/env bash
# ==============================================================================
# scripts/run-tests.sh — Test runner untuk framework self-test
# ==============================================================================
# Menjalankan bats test files di tests/ directory.
#
# bats core diperlukan. Install:
#   Linux/Mac: npm install -g bats  OR  git clone https://github.com/bats-core/bats-core.git
#   WSL:       same as Linux
#
# Usage:
#   bash scripts/run-tests.sh                  # run all tests
#   bash scripts/run-tests.sh tests/foo.bats   # run specific test file
#   bash scripts/run-tests.sh --tap            # TAP output (CI friendly)
# ==============================================================================

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TESTS_DIR="$ROOT_DIR/tests"

# Cek bats terpasang
if ! command -v bats >/dev/null 2>&1; then
    # Cek lokal install di vendor/
    if [ -x "$ROOT_DIR/vendor/bats-core/bin/bats" ]; then
        BATS_BIN="$ROOT_DIR/vendor/bats-core/bin/bats"
    else
        echo "❌ bats-core tidak terinstal."
        echo ""
        echo "Install salah satu cara:"
        echo "  1. npm install -g bats                                (Node.js)"
        echo "  2. git clone https://github.com/bats-core/bats-core.git vendor/bats-core"
        echo "     && ./vendor/bats-core/install.sh $HOME/.local"
        echo "  3. apt install bats                                   (Debian/Ubuntu)"
        echo ""
        echo "Setelah install, jalankan: bash $0"
        exit 1
    fi
else
    BATS_BIN="bats"
fi

# Parse args: support "--tap" as flag di posisi manapun
FORMAT=""
TARGET=""
for arg in "$@"; do
    case "$arg" in
        --tap) FORMAT="--tap" ;;
        *) TARGET="$arg" ;;
    esac
done
TARGET="${TARGET:-$TESTS_DIR}"

if [ ! -e "$TARGET" ]; then
    echo "❌ Target tidak ditemukan: $TARGET"
    exit 1
fi

echo "============================================================"
echo "  Workflow Vibe Code — Framework Self-Test"
echo "============================================================"
echo "Runner: $BATS_BIN"
echo "Target: $TARGET"
echo ""

if [ -n "$FORMAT" ]; then
    "$BATS_BIN" --tap "$TARGET"
else
    "$BATS_BIN" --pretty "$TARGET"
fi
EXIT=$?

echo ""
if [ $EXIT -eq 0 ]; then
    echo "✅ All tests passed"
else
    echo "❌ Some tests failed"
fi
exit $EXIT
