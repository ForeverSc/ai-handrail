#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
HOOK="${REPO_ROOT}/hooks/pre-edit-guard"

make_fixture() {
    local fixture_root
    fixture_root="$(mktemp -d "${TMPDIR:-/tmp}/ai-handrail-pre-edit-guard.XXXXXX")"
    mkdir -p "${fixture_root}/docs/legacy-modernization/shared"
    mkdir -p "${fixture_root}/docs/legacy-modernization/domains/payments"
    mkdir -p "${fixture_root}/scripts"
    printf '%s\n' "# risk registry" > "${fixture_root}/docs/legacy-modernization/shared/risk-registry.md"
    printf '%s\n' "# test baseline" > "${fixture_root}/docs/legacy-modernization/domains/payments/test-baseline.md"
    printf '%s' "${fixture_root}"
}

make_gray_zone_stub() {
    local fixture_root="$1"
    local stub_path="${fixture_root}/gray-zone-adjudicator-stub.sh"

    cat > "${stub_path}" <<'EOF'
#!/usr/bin/env bash
set -euo pipefail

marker_file="${AI_HANDRAIL_GRAY_ZONE_CALL_MARKER:-}"
if [ -n "${marker_file}" ]; then
    printf '%s\n' "${GRAY_ZONE_TEST_CASE:-allow}" > "${marker_file}"
fi

case "${GRAY_ZONE_TEST_CASE:-allow}" in
    allow)
        printf '{"decision":"allow","confidence":0.93,"reason":"stub allow"}'
        ;;
    deny)
        printf '{"decision":"deny","confidence":0.91,"reason":"stub deny"}'
        ;;
    ask_user)
        printf '{"decision":"ask_user","confidence":0.92,"reason":"stub ask user"}'
        ;;
    low_confidence)
        printf '{"decision":"allow","confidence":0.21,"reason":"stub low confidence"}'
        ;;
    malformed)
        printf 'not-json'
        ;;
    fail)
        exit 42
        ;;
    *)
        printf '{"decision":"ask_user","confidence":0.50,"reason":"stub default"}'
        ;;
esac
EOF
    chmod +x "${stub_path}"
    printf '%s' "${stub_path}"
}

run_hook() {
    local fixture_root="$1"
    local target_path="$2"
    local output_file="$3"

    (
        cd "${fixture_root}"
        printf '{"tool_name":"Edit","file_path":"%s"}' "${target_path}" | bash "${HOOK}" >"${output_file}" 2>&1
    )
}

assert_allow_without_gray_zone_helper() {
    local target_path="$1"
    local fixture_root output_file stub_path marker_file
    fixture_root="$(make_fixture)"
    output_file="${fixture_root}/hook-output.txt"
    stub_path="$(make_gray_zone_stub "${fixture_root}")"
    marker_file="${fixture_root}/gray-zone-called.txt"

    if ! AI_HANDRAIL_GRAY_ZONE_ADJUDICATOR_CMD="${stub_path}" \
        AI_HANDRAIL_GRAY_ZONE_CALL_MARKER="${marker_file}" \
        run_hook "${fixture_root}" "${target_path}" "${output_file}"; then
        echo "Expected hook to allow '${target_path}', but it blocked the edit." >&2
        cat "${output_file}" >&2
        exit 1
    fi

    if grep -qi -- '"permissionDecision"[[:space:]]*:[[:space:]]*"deny"' "${output_file}"; then
        echo "Expected hook to allow '${target_path}', but it returned a deny decision." >&2
        cat "${output_file}" >&2
        exit 1
    fi

    if [ -f "${marker_file}" ]; then
        echo "Expected hook not to invoke gray-zone adjudicator for '${target_path}', but it did." >&2
        cat "${marker_file}" >&2
        exit 1
    fi

    rm -rf "${fixture_root}"
}

assert_gray_zone_decision() {
    local target_path="$1"
    local test_case="$2"
    local expected_decision="$3"
    local expected_pattern="$4"
    local fixture_root output_file stub_path marker_file
    fixture_root="$(make_fixture)"
    output_file="${fixture_root}/hook-output.txt"
    stub_path="$(make_gray_zone_stub "${fixture_root}")"
    marker_file="${fixture_root}/gray-zone-called.txt"

    if ! AI_HANDRAIL_GRAY_ZONE_ADJUDICATOR_CMD="${stub_path}" \
        AI_HANDRAIL_GRAY_ZONE_CALL_MARKER="${marker_file}" \
        GRAY_ZONE_TEST_CASE="${test_case}" \
        run_hook "${fixture_root}" "${target_path}" "${output_file}"; then
        echo "Expected hook to process gray-zone edit '${target_path}', but it crashed." >&2
        cat "${output_file}" >&2
        exit 1
    fi

    if [ ! -f "${marker_file}" ]; then
        echo "Expected hook to invoke gray-zone adjudicator for '${target_path}', but it did not." >&2
        cat "${output_file}" >&2
        exit 1
    fi

    if [ "${expected_decision}" = "allow" ]; then
        if grep -qi -- '"permissionDecision"[[:space:]]*:[[:space:]]*"deny"' "${output_file}"; then
            echo "Expected hook to allow '${target_path}', but it returned a deny decision." >&2
            cat "${output_file}" >&2
            exit 1
        fi
    else
        if ! grep -qi -- '"permissionDecision"[[:space:]]*:[[:space:]]*"deny"' "${output_file}"; then
            echo "Expected hook to deny '${target_path}', but it allowed the edit." >&2
            cat "${output_file}" >&2
            exit 1
        fi
    fi

    if ! grep -qi -- "${expected_pattern}" "${output_file}"; then
        echo "Expected output for '${target_path}' to contain: ${expected_pattern}" >&2
        cat "${output_file}" >&2
        exit 1
    fi

    rm -rf "${fixture_root}"
}

assert_gray_zone_missing_config() {
    local target_path="$1"
    local expected_pattern="$2"
    local fixture_root output_file
    fixture_root="$(make_fixture)"
    output_file="${fixture_root}/hook-output.txt"

    if ! run_hook "${fixture_root}" "${target_path}" "${output_file}"; then
        echo "Expected hook to process gray-zone edit '${target_path}' without configured helper, but it crashed." >&2
        cat "${output_file}" >&2
        exit 1
    fi

    if ! grep -qi -- '"permissionDecision"[[:space:]]*:[[:space:]]*"deny"' "${output_file}"; then
        echo "Expected hook to deny '${target_path}' when no gray-zone adjudicator is configured, but it allowed the edit." >&2
        cat "${output_file}" >&2
        exit 1
    fi

    if ! grep -qi -- "${expected_pattern}" "${output_file}"; then
        echo "Expected output for '${target_path}' to contain: ${expected_pattern}" >&2
        cat "${output_file}" >&2
        exit 1
    fi

    rm -rf "${fixture_root}"
}

assert_gray_zone_non_executable_config() {
    local target_path="$1"
    local expected_pattern="$2"
    local fixture_root output_file helper_path
    fixture_root="$(make_fixture)"
    output_file="${fixture_root}/hook-output.txt"
    helper_path="${fixture_root}/non-executable-helper.sh"
    printf '%s\n' '#!/usr/bin/env bash' > "${helper_path}"
    chmod 644 "${helper_path}"

    if ! AI_HANDRAIL_GRAY_ZONE_ADJUDICATOR_CMD="${helper_path}" \
        run_hook "${fixture_root}" "${target_path}" "${output_file}"; then
        echo "Expected hook to process gray-zone edit '${target_path}' with a non-executable helper, but it crashed." >&2
        cat "${output_file}" >&2
        exit 1
    fi

    if ! grep -qi -- '"permissionDecision"[[:space:]]*:[[:space:]]*"deny"' "${output_file}"; then
        echo "Expected hook to deny '${target_path}' when the gray-zone adjudicator is not executable, but it allowed the edit." >&2
        cat "${output_file}" >&2
        exit 1
    fi

    if ! grep -qi -- "${expected_pattern}" "${output_file}"; then
        echo "Expected output for '${target_path}' to contain: ${expected_pattern}" >&2
        cat "${output_file}" >&2
        exit 1
    fi

    rm -rf "${fixture_root}"
}

assert_block_without_gray_zone_helper() {
    local target_path="$1"
    local expected_pattern="$2"
    local scenario="${3:-test_missing}"
    local fixture_root output_file stub_path marker_file
    fixture_root="$(make_fixture)"
    output_file="${fixture_root}/hook-output.txt"
    stub_path="$(make_gray_zone_stub "${fixture_root}")"
    marker_file="${fixture_root}/gray-zone-called.txt"

    if [ "${scenario}" = "test_missing" ]; then
        cat > "${fixture_root}/docs/legacy-modernization/shared/risk-registry.md" <<'EOF'
# Risk Registry

| Module/File | Risk Label | Notes |
|-------------|------------|-------|
| `src/legacy/module.js` | `TEST-MISSING` | Missing guardrail coverage |
EOF

        cat > "${fixture_root}/docs/legacy-modernization/domains/payments/test-baseline.md" <<'EOF'
# Test Baseline: Payments

## Module-to-Test Mapping

| Module/File | Test File | Status | Edit Gate |
|-------------|-----------|--------|-----------|
| `src/other/module.js` | `tests/other/module.test.js` | `PASSING` | `ALLOW` |
EOF
    elif [ "${scenario}" = "missing_mapping" ]; then
        cat > "${fixture_root}/docs/legacy-modernization/shared/risk-registry.md" <<'EOF'
# Risk Registry

| Module/File | Risk Label | Notes |
|-------------|------------|-------|
| `src/legacy/module.js` | `HIGH-RISK` | Needs mapping before edits |
EOF

        cat > "${fixture_root}/docs/legacy-modernization/domains/payments/test-baseline.md" <<'EOF'
# Test Baseline: Payments

## Module-to-Test Mapping

| Module/File | Test File | Status | Edit Gate |
|-------------|-----------|--------|-----------|
| `src/other/module.js` | `tests/other/module.test.js` | `PASSING` | `ALLOW` |
EOF
    elif [ "${scenario}" = "doc_missing" ]; then
        cat > "${fixture_root}/docs/legacy-modernization/shared/risk-registry.md" <<'EOF'
# Risk Registry

| Module/File | Risk Label | Notes |
|-------------|------------|-------|
| `src/legacy/module.js` | `DOC-MISSING` | Missing documentation baseline |
EOF
    elif [ "${scenario}" = "legacy_sealed" ]; then
        cat > "${fixture_root}/docs/legacy-modernization/shared/risk-registry.md" <<'EOF'
# Risk Registry

| Module/File | Risk Label | Notes |
|-------------|------------|-------|
| `src/legacy/module.js` | `LEGACY-SEALED` | Do not edit directly |
EOF
    elif [ "${scenario}" = "human_review" ]; then
        cat > "${fixture_root}/docs/legacy-modernization/shared/risk-registry.md" <<'EOF'
# Risk Registry

| Module/File | Risk Label | Notes |
|-------------|------------|-------|
| `src/legacy/module.js` | `HUMAN-REVIEW` | Needs explicit approval |
EOF
    elif [ "${scenario}" = "gray_zone_human_review" ]; then
        cat > "${fixture_root}/docs/legacy-modernization/shared/risk-registry.md" <<'EOF'
# Risk Registry

| Module/File | Risk Label | Notes |
|-------------|------------|-------|
| `scripts/setup-tests.sh` | `HUMAN-REVIEW` | Needs explicit approval |
EOF
    elif [ "${scenario}" = "suffix_collision" ]; then
        cat > "${fixture_root}/docs/legacy-modernization/shared/risk-registry.md" <<'EOF'
# Risk Registry

| Module/File | Risk Label | Notes |
|-------------|------------|-------|
| `src/legacy/module.js.bak` | `HIGH-RISK` | Backup file only |
EOF

        cat > "${fixture_root}/docs/legacy-modernization/domains/payments/test-baseline.md" <<'EOF'
# Test Baseline: Payments

## Module-to-Test Mapping

| Module/File | Test File | Status | Edit Gate |
|-------------|-----------|--------|-----------|
| `src/legacy/module.js.bak` | `tests/legacy/module.test.js` | `PASSING` | `ALLOW` |
EOF
    fi

    if ! AI_HANDRAIL_GRAY_ZONE_ADJUDICATOR_CMD="${stub_path}" \
        AI_HANDRAIL_GRAY_ZONE_CALL_MARKER="${marker_file}" \
        run_hook "${fixture_root}" "${target_path}" "${output_file}"; then
        echo "Expected hook command for '${target_path}' to succeed and return a deny decision." >&2
        cat "${output_file}" >&2
        exit 1
    fi

    if ! grep -qi -- '"permissionDecision"[[:space:]]*:[[:space:]]*"deny"' "${output_file}"; then
        echo "Expected blocking output for '${target_path}' to include permissionDecision=deny." >&2
        cat "${output_file}" >&2
        exit 1
    fi

    if [ -f "${marker_file}" ]; then
        echo "Expected hook not to invoke gray-zone adjudicator for '${target_path}', but it did." >&2
        cat "${marker_file}" >&2
        exit 1
    fi

    if ! grep -qi -- "${expected_pattern}" "${output_file}"; then
        echo "Expected blocking output for '${target_path}' to contain: ${expected_pattern}" >&2
        cat "${output_file}" >&2
        exit 1
    fi

    rm -rf "${fixture_root}"
}

assert_block_without_gray_zone_helper "src/legacy/module.js" "TEST-MISSING" "test_missing"
assert_block_without_gray_zone_helper "src/legacy/module.js" "module-to-test mapping" "missing_mapping"
assert_block_without_gray_zone_helper "src/legacy/module.js" "DOC-MISSING" "doc_missing"
assert_block_without_gray_zone_helper "src/legacy/module.js" "LEGACY-SEALED" "legacy_sealed"
assert_block_without_gray_zone_helper "src/legacy/module.js" "HUMAN-REVIEW" "human_review"
assert_block_without_gray_zone_helper "scripts/setup-tests.sh" "HUMAN-REVIEW" "gray_zone_human_review"
assert_block_without_gray_zone_helper "shared/logic.js" "could not be classified" "unclassified"
assert_block_without_gray_zone_helper "src/legacy/module.js" "module-to-test mapping" "suffix_collision"
assert_allow_without_gray_zone_helper "package.json"
assert_allow_without_gray_zone_helper "package-lock.json"
assert_allow_without_gray_zone_helper "jest.config.js"
assert_allow_without_gray_zone_helper "tests/module.test.js"
assert_allow_without_gray_zone_helper "docs/legacy-modernization/domains/payments/test-baseline.md"
assert_gray_zone_decision "scripts/setup-tests.sh" "allow" "allow" "stub allow"
assert_gray_zone_decision "scripts/setup-tests.sh" "deny" "deny" "stub deny"
assert_gray_zone_decision "scripts/setup-tests.sh" "ask_user" "deny" "stub ask user"
assert_gray_zone_missing_config "scripts/setup-tests.sh" "No gray-zone adjudicator command configured"
assert_gray_zone_non_executable_config "scripts/setup-tests.sh" "not executable"
assert_gray_zone_decision "scripts/setup-tests.sh" "low_confidence" "deny" "confidence"
assert_gray_zone_decision "scripts/setup-tests.sh" "malformed" "deny" "malformed"
assert_gray_zone_decision "scripts/setup-tests.sh" "fail" "deny" "failed"

echo "pre-edit-guard checks passed"
