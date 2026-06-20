#!/usr/bin/env bats
# ==============================================================================
# tests/read-config.bats — Test scripts/read-config.sh
# ==============================================================================

@test "read-config PROJECT_NAME mengeluarkan default value" {
    run bash "$BATS_TEST_DIRNAME/../scripts/read-config.sh" PROJECT_NAME
    [ "$status" -eq 0 ]
    [ -n "$output" ]
    # Default harusnya 'Vibe Code Workflow' (sesuai config.env)
    [ "$output" = "Vibe Code Workflow" ]
}

@test "read-config DEPLOY_PATH mengeluarkan default" {
    run bash "$BATS_TEST_DIRNAME/../scripts/read-config.sh" DEPLOY_PATH
    [ "$status" -eq 0 ]
    [ -n "$output" ]
    [ "$output" = "/opt/frozen-pos" ]
}

@test "read-config dengan default fallback untuk key yang tidak ada" {
    run bash "$BATS_TEST_DIRNAME/../scripts/read-config.sh" KEY_TIDAK_ADA "default_value"
    [ "$status" -eq 0 ]
    [ "$output" = "default_value" ]
}

@test "read-config menghormati config.local.env override" {
    # Setup: bikin config.local.env sementara
    cd "$BATS_TEST_DIRNAME/.."
    cp config.env config.local.env.test
    cp config.env config.local.env
    sed -i 's/^PROJECT_NAME=.*/PROJECT_NAME="OVERRIDE_TEST"/' config.local.env

    run bash scripts/read-config.sh PROJECT_NAME
    [ "$status" -eq 0 ]
    [ "$output" = "OVERRIDE_TEST" ]

    # Cleanup
    rm -f config.local.env config.local.env.test
}

@test "read-config fallback ke config.env untuk key yang tidak ada di local" {
    cd "$BATS_TEST_DIRNAME/.."
    cp config.env config.local.env
    # Hapus BANNER_NAME dari local.env
    sed -i '/^BANNER_NAME=/d' config.local.env

    # BANNER_NAME harus tetap dari config.env (Vibe Code Workflow)
    run bash scripts/read-config.sh BANNER_NAME
    [ "$status" -eq 0 ]
    [ "$output" = "Vibe Code Workflow" ]

    rm -f config.local.env config.local.env.test
}
