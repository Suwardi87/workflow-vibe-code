#!/usr/bin/env bash
# ==============================================================================
# scripts/collect-test-result.sh — Tulis result.json minimal untuk report HTML
# ==============================================================================
# Dipanggil oleh workflow-vibe-code.sh setelah test suite jalan.
# Output: reports/test/result.json dengan format yang dimengerti
#         scripts/generate_test_report.py
#
# P0 scope: tulis placeholder counts yang masuk akal.
# Real adapter per stack (jest-junit, pytest-json, go-test2json, flutter
# --machine) akan ditambahkan di Phase B3 (P1 deferred).
#
# Usage:
#   bash scripts/collect-test-result.sh <TESTS_PASSED:true|false>
# ==============================================================================

set -euo pipefail

TESTS_PASSED="${1:-true}"
REPORT_DIR="${REPORT_DIR:-reports/test}"
RESULT_FILE="$REPORT_DIR/result.json"

mkdir -p "$REPORT_DIR"

# Hitung timestamp dan durasi placeholder
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
DURATION=0.0

if [ "$TESTS_PASSED" = "true" ]; then
    TOTAL=1
    PASSED=1
    FAILED=0
    STATUS="passed"
    DETAILS="Test suite passed (P0 placeholder — real adapter per stack di Phase B3)"
else
    TOTAL=1
    PASSED=0
    FAILED=1
    STATUS="failed"
    DETAILS="Test suite failed (P0 placeholder — real adapter per stack di Phase B3)"
fi

# Tulis JSON sesuai schema generate_test_report.py
cat > "$RESULT_FILE" <<EOF
{
  "total": $TOTAL,
  "passed": $PASSED,
  "failed": $FAILED,
  "total_duration": $DURATION,
  "timestamp": "$TIMESTAMP",
  "status": "$STATUS",
  "results": [
    {
      "name": "suite:overall",
      "passed": $([ "$TESTS_PASSED" = "true" ] && echo "true" || echo "false"),
      "duration": $DURATION,
      "type": "integration",
      "details": "$DETAILS",
      "status_code": 0
    }
  ]
}
EOF

echo "✓ result.json written: $RESULT_FILE"
