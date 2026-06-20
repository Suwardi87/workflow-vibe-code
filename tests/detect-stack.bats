#!/usr/bin/env bats
# ==============================================================================
# tests/detect-stack.bats — Test scripts/detect-stack.sh
# ==============================================================================

setup() {
    # Bikin temp dir untuk simulate project
    export TEST_PROJECT=$(mktemp -d)
    cd "$TEST_PROJECT"
}

teardown() {
    cd /
    rm -rf "$TEST_PROJECT"
}

@test "detect nextjs project (next.config.js)" {
    touch package.json next.config.js
    run bash "$BATS_TEST_DIRNAME/../scripts/detect-stack.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "nextjs" ]
}

@test "detect vue-nuxt project (nuxt.config.ts)" {
    touch package.json nuxt.config.ts
    run bash "$BATS_TEST_DIRNAME/../scripts/detect-stack.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "vue-nuxt" ]
}

@test "detect flutter project (pubspec.yaml)" {
    echo "name: test" > pubspec.yaml
    run bash "$BATS_TEST_DIRNAME/../scripts/detect-stack.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "flutter" ]
}

@test "detect python project (requirements.txt)" {
    echo "fastapi" > requirements.txt
    run bash "$BATS_TEST_DIRNAME/../scripts/detect-stack.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "python" ]
}

@test "detect python project (pyproject.toml)" {
    echo "[project]" > pyproject.toml
    run bash "$BATS_TEST_DIRNAME/../scripts/detect-stack.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "python" ]
}

@test "detect mobile-expo project (app.json)" {
    echo "{}" > app.json
    run bash "$BATS_TEST_DIRNAME/../scripts/detect-stack.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "mobile-expo" ]
}

@test "detect node-api project (package.json + tsconfig.json)" {
    echo "{}" > package.json
    echo "{}" > tsconfig.json
    run bash "$BATS_TEST_DIRNAME/../scripts/detect-stack.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "node-api" ]
}

@test "detect unknown (empty dir)" {
    run bash "$BATS_TEST_DIRNAME/../scripts/detect-stack.sh"
    [ "$status" -eq 0 ]
    [ "$output" = "unknown" ]
}

@test "detect skip _common/ directory" {
    # _common tidak punya stack.env, jadi gak akan terdetect anyway
    # tapi test untuk safety
    touch package.json next.config.js
    run bash "$BATS_TEST_DIRNAME/../scripts/detect-stack.sh"
    [ "$status" -eq 0 ]
    [ "$output" != "_common" ]
}

@test "detect --display-name output DISPLAY_NAME" {
    touch package.json next.config.js
    run bash "$BATS_TEST_DIRNAME/../scripts/detect-stack.sh" --display-name
    [ "$status" -eq 0 ]
    [[ "$output" == *"Next.js"* ]]
}
