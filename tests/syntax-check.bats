#!/usr/bin/env bats
# ==============================================================================
# tests/syntax-check.bats — Verifikasi syntax semua script
# ==============================================================================

@test "workflow-vibe-code.sh: bash syntax OK" {
    run bash -n "$BATS_TEST_DIRNAME/../workflow-vibe-code.sh"
    [ "$status" -eq 0 ]
}

@test "semua scripts/*.sh: bash syntax OK" {
    for f in "$BATS_TEST_DIRNAME"/../scripts/*.sh; do
        run bash -n "$f"
        [ "$status" -eq 0 ]
    done
}

@test "semua templates/*/.githooks/*: bash syntax OK" {
    for f in "$BATS_TEST_DIRNAME"/../templates/*/.githooks/*; do
        [ -f "$f" ] || continue
        run bash -n "$f"
        [ "$status" -eq 0 ]
    done
}

@test "semua scripts/*.py: Python compile OK" {
    for f in "$BATS_TEST_DIRNAME"/../scripts/*.py; do
        run python3 -m py_compile "$f"
        [ "$status" -eq 0 ]
    done
}

@test "opencode.json: valid JSON" {
    run python3 -c "import json; json.load(open('$BATS_TEST_DIRNAME/../opencode.json'))"
    [ "$status" -eq 0 ]
}

@test "config.env: sourceable tanpa error" {
    run bash -c "set -a; source '$BATS_TEST_DIRNAME/../config.env'; set +a; echo OK"
    [ "$status" -eq 0 ]
    [[ "$output" == "OK" ]]
}

@test "semua templates/*/stack.env: sourceable" {
    for f in "$BATS_TEST_DIRNAME"/../templates/*/stack.env; do
        [ -f "$f" ] || continue
        run bash -c "set -a; source '$f'; set +a; echo OK"
        [ "$status" -eq 0 ]
        [[ "$output" == "OK" ]]
    done
}
