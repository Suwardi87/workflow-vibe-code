#!/usr/bin/env bats
# ==============================================================================
# tests/list-stacks.bats — Test scripts/list-stacks.sh
# ==============================================================================

@test "list-stacks default output: 6 stack, satu per baris" {
    run bash "$BATS_TEST_DIRNAME/../scripts/list-stacks.sh"
    [ "$status" -eq 0 ]
    # Hitung baris output
    count=$(echo "$output" | wc -l)
    [ "$count" -ge 6 ]
    # Pastikan semua stack terdaftar
    echo "$output" | grep -q "^flutter$"
    echo "$output" | grep -q "^nextjs$"
    echo "$output" | grep -q "^vue-nuxt$"
    echo "$output" | grep -q "^node-api$"
    echo "$output" | grep -q "^python$"
    echo "$output" | grep -q "^mobile-expo$"
}

@test "list-stacks --count mengeluarkan angka" {
    run bash "$BATS_TEST_DIRNAME/../scripts/list-stacks.sh" --count
    [ "$status" -eq 0 ]
    # Output harus angka >= 6
    [ "$output" -ge 6 ]
}

@test "list-stacks --csv format dipisah koma" {
    run bash "$BATS_TEST_DIRNAME/../scripts/list-stacks.sh" --csv
    [ "$status" -eq 0 ]
    # Harus ada koma (multiple stacks)
    echo "$output" | grep -q ","
}

@test "list-stacks --json valid JSON array" {
    run bash "$BATS_TEST_DIRNAME/../scripts/list-stacks.sh" --json
    [ "$status" -eq 0 ]
    # Valid JSON: starts with [ ends with ]
    [[ "$output" == \[* ]] || [[ "$output" == \"\[* ]]
    [[ "$output" == *\] ]]
}

@test "list-stacks skip direktori _common/" {
    run bash "$BATS_TEST_DIRNAME/../scripts/list-stacks.sh"
    [ "$status" -eq 0 ]
    # _common TIDAK boleh muncul di output
    ! echo "$output" | grep -q "^_common$"
}
