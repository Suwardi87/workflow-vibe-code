#!/usr/bin/env bats
# ==============================================================================
# tests/read-stack.bats — Test scripts/read-stack.sh
# ==============================================================================

@test "read-stack nextjs DISPLAY_NAME" {
    run bash "$BATS_TEST_DIRNAME/../scripts/read-stack.sh" nextjs DISPLAY_NAME
    [ "$status" -eq 0 ]
    [[ "$output" == *"Next.js"* ]]
}

@test "read-stack flutter LINT_CMD" {
    run bash "$BATS_TEST_DIRNAME/../scripts/read-stack.sh" flutter LINT_CMD
    [ "$status" -eq 0 ]
    [[ "$output" == "flutter analyze" ]]
}

@test "read-stack python TEST_CMD" {
    run bash "$BATS_TEST_DIRNAME/../scripts/read-stack.sh" python TEST_CMD
    [ "$status" -eq 0 ]
    [[ "$output" == "pytest" ]]
}

@test "read-stack flutter VERSION_SOURCE pubspec" {
    run bash "$BATS_TEST_DIRNAME/../scripts/read-stack.sh" flutter VERSION_SOURCE
    [ "$status" -eq 0 ]
    [ "$output" = "pubspec" ]
}

@test "read-stack default fallback untuk stack tidak ada" {
    run bash "$BATS_TEST_DIRNAME/../scripts/read-stack.sh" unknownstack LINT_CMD "fallback_cmd"
    [ "$status" -eq 0 ]
    [ "$output" = "fallback_cmd" ]
}

@test "read-stack dengan key tidak ada di manifest, pakai default" {
    run bash "$BATS_TEST_DIRNAME/../scripts/read-stack.sh" nextjs KEY_AJAIB "default_value"
    [ "$status" -eq 0 ]
    [ "$output" = "default_value" ]
}
