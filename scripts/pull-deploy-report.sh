#!/usr/bin/env bash
# ==============================================================================
# scripts/pull-deploy-report.sh — Download deployment report dari GitHub
# ==============================================================================
# Setelah deploy via CI, laporan ada di GitHub Actions artifacts. Script ini
# download otomatis ke reports/deploy/ lokal.
#
# Usage:
#   bash scripts/pull-deploy-report.sh                  # download run terbaru
#   bash scripts/pull-deploy-report.sh <run-id>         # download run spesifik
#   bash scripts/pull-deploy-report.sh --list           # list 10 run terbaru
# ==============================================================================

set -euo pipefail

REPORT_DIR="${REPORT_DIR:-reports/deploy}"
WORKFLOW_NAME="${WORKFLOW_NAME:-CI/CD Pipeline}"

cmd_list() {
    echo "10 run terbaru workflow '$WORKFLOW_NAME':"
    gh run list --workflow="$WORKFLOW_NAME" --limit 10 2>&1 || {
        echo "❌ Gagal ambil daftar run. Pastikan:"
        echo "   1. gh CLI terinstal (https://cli.github.com)"
        echo "   2. Sudah login: gh auth login"
        echo "   3. Ada repo git remote: git remote -v"
        exit 1
    }
}

cmd_pull() {
    local run_id="${1:-}"
    if [ -z "$run_id" ]; then
        # Ambil run terbaru yang berhasil
        run_id=$(gh run list --workflow="$WORKFLOW_NAME" --limit 1 --json databaseId -q '.[0].databaseId' 2>/dev/null || echo "")
        if [ -z "$run_id" ]; then
            echo "❌ Tidak ada run ditemukan untuk workflow '$WORKFLOW_NAME'"
            exit 1
        fi
    fi

    mkdir -p "$REPORT_DIR"

    echo "→ Download deploy report dari run $run_id..."
    if gh run download "$run_id" \
        --dir "$REPORT_DIR" \
        -p "deploy-report-*" 2>&1; then
        echo "✓ Report tersimpan di: $REPORT_DIR/"
        echo ""
        ls -la "$REPORT_DIR/"
    else
        echo "⚠ Tidak ada artifact 'deploy-report-*' di run $run_id"
        echo "  Mungkin deploy job gagal atau belum selesai. Cek:"
        echo "  gh run view $run_id"
        exit 1
    fi
}

case "${1:-}" in
    --list|-l) cmd_list ;;
    --help|-h)
        echo "Usage: $0 [--list|<run-id>]"
        echo "  tanpa argumen: download run terbaru"
        echo "  --list: tampilkan 10 run terbaru"
        echo "  <run-id>: download run spesifik"
        ;;
    "") cmd_pull "" ;;
    *) cmd_pull "$1" ;;
esac
