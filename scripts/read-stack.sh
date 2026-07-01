#!/usr/bin/env bash
# ==============================================================================
# scripts/read-stack.sh — Baca nilai dari templates/<stack>/stack.env
# ==============================================================================
# Usage:
#   bash scripts/read-stack.sh <stack> <KEY> [DEFAULT_VALUE]
#
# Contoh:
#   bash scripts/read-stack.sh nextjs LINT_CMD
#   bash scripts/read-stack.sh flutter DISPLAY_NAME "Flutter"
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

STACK="${1:-}"
KEY="${2:-}"
DEFAULT="${3:-}"

if [ -z "$STACK" ] || [ -z "$KEY" ]; then
    echo "Usage: $0 <stack> <KEY> [DEFAULT]" >&2
    exit 1
fi

STACK_FILE="$ROOT_DIR/templates/$STACK/stack.env"
if [ ! -f "$STACK_FILE" ]; then
    # Project mode: baca root ./stack.env kalau templates/ tidak ada
    STACK_FILE="$ROOT_DIR/stack.env"
fi
if [ ! -f "$STACK_FILE" ]; then
    printf '%s' "$DEFAULT"
    exit 0
fi

# Source manifest lalu echo nilai key via indirect expansion
# shellcheck disable=SC1090,SC1091
set -a
source "$STACK_FILE"
set +a

# shellcheck disable=SC2086
VALUE="${!KEY:-$DEFAULT}"
printf '%s' "$VALUE"
