#!/usr/bin/env bash
# ==============================================================================
# scripts/detect-stack.sh — Auto-detect stack dari file di current directory
# ==============================================================================
# Scan DETECT_FILES dari semua templates/*/stack.env, return stack dengan
# prioritas tertinggi yang match.
#
# Usage:
#   bash scripts/detect-stack.sh                  # print nama stack atau "unknown"
#   bash scripts/detect-stack.sh --display-name   # print DISPLAY_NAME
#   bash scripts/detect-stack.sh --priority-list  # list semua kandidat + priority
# ==============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

FORMAT="${1:-}"

# -----------------------------------------------------------------------------
# Project mode: kalau tidak ada templates/ folder, cek root ./stack.env
# Ini terjadi di project hasil scaffold (stack.env di-copy ke root, bukan ke templates/)
# -----------------------------------------------------------------------------
if [ ! -d "$ROOT_DIR/templates" ]; then
    if [ -f "$ROOT_DIR/stack.env" ]; then
        # shellcheck disable=SC1090,SC1091
        set -a; source "$ROOT_DIR/stack.env"; set +a

        # Cek DETECT_FILES — kalau ada, stack ini aktif
        if [ -n "${DETECT_FILES:-}" ]; then
            for df in $DETECT_FILES; do
                if [ -f "$ROOT_DIR/$df" ]; then
                    case "$FORMAT" in
                        --display-name) printf '%s' "${DISPLAY_NAME:-${STACK_NAME:-unknown}}" ;;
                        *) printf '%s' "${STACK_NAME:-unknown}" ;;
                    esac
                    exit 0
                fi
            done
        fi
    fi
    # Tidak ada templates/ dan tidak ada root stack.env yang valid
    case "$FORMAT" in
        --display-name) echo "Unknown" ;;
        --priority-list) echo "(no candidates)" ;;
        *) echo "unknown" ;;
    esac
    exit 0
fi

# Kumpulkan semua kandidat stack yang match
CANDIDATES=""

for stack_dir in "$ROOT_DIR/templates"/*/; do
    [ -d "$stack_dir" ] || continue
    stack_name=$(basename "$stack_dir")
    # Skip _common/ internal
    case "$stack_name" in
        _*) continue ;;
    esac

    stack_env="$stack_dir/stack.env"
    [ -f "$stack_env" ] || continue

    # Baca DETECT_FILES, DETECT_EXCLUDE, DETECT_PRIORITY
    # shellcheck disable=SC1090,SC1091
    set -a
    # Clear vars dulu supaya tidak bocor antar iterasi
    DETECT_FILES=""
    DETECT_EXCLUDE=""
    DETECT_PRIORITY="0"
    source "$stack_env"
    set +a

    # Cek exclude files dulu — kalau ada, skip stack ini
    EXCLUDED=false
    if [ -n "$DETECT_EXCLUDE" ]; then
        for ef in $DETECT_EXCLUDE; do
            if [ -f "$ef" ]; then
                EXCLUDED=true
                break
            fi
        done
    fi
    [ "$EXCLUDED" = "true" ] && continue

    # Cek detect files — SALAH SATU cukup (OR logic)
    # DETECT_FILES = list of files, ANY one match = candidate for this stack
    [ -z "$DETECT_FILES" ] && continue
    ANY_PRESENT=false
    for df in $DETECT_FILES; do
        if [ -f "$df" ]; then
            ANY_PRESENT=true
            break
        fi
    done

    if [ "$ANY_PRESENT" = "true" ]; then
        # score: priority (lebih tinggi menang)
        CANDIDATES="$CANDIDATES${DETECT_PRIORITY:-0} $stack_name
"
    fi
done

# Sort candidates by priority descending, pick the highest
if [ -z "${CANDIDATES// /}" ]; then
    case "$FORMAT" in
        --display-name) echo "Unknown" ;;
        --priority-list) echo "(no candidates)" ;;
        *) echo "unknown" ;;
    esac
    exit 0
fi

# Sort numeric descending
SORTED=$(echo "$CANDIDATES" | sort -rn -k1,1 | head -n 1)
WINNER_PRIORITY=$(echo "$SORTED" | awk '{print $1}')
WINNER_STACK=$(echo "$SORTED" | awk '{print $2}')

case "$FORMAT" in
    --display-name)
        # Baca DISPLAY_NAME dari winner
        bash "$SCRIPT_DIR/read-stack.sh" "$WINNER_STACK" DISPLAY_NAME "$WINNER_STACK"
        ;;
    --priority-list)
        echo "$CANDIDATES" | sort -rn -k1,1 | awk '{printf "  [%s] %s\n", $1, $2}'
        ;;
    *)
        echo "$WINNER_STACK"
        ;;
esac
