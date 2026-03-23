#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

assert_contains() {
    local file="$1"
    local pattern="$2"

    if ! grep -qi -- "$pattern" "${REPO_ROOT}/${file}"; then
        echo "Expected '${file}' to contain pattern: ${pattern}" >&2
        exit 1
    fi
}

assert_contains "SKILL.md" "source code"
assert_contains "SKILL.md" "must review the lockfile, project code, and package source code"

assert_contains "skills/legacy-discovery/SKILL.md" "flowchart"
assert_contains "skills/legacy-discovery/SKILL.md" "must record the pinned version, project-local usages, and package source inspection"
assert_contains "skills/legacy-doc-bootstrap/SKILL.md" "non-standard"
assert_contains "skills/legacy-safety-rails/SKILL.md" "module-to-test"
assert_contains "skills/legacy-refactor-plan/SKILL.md" "must confirm the pinned API via source inspection"
assert_contains "skills/legacy-kickstart/SKILL.md" "source edits are blocked"

assert_contains "templates/data-flow.md" "Complex Flowchart"
assert_contains "templates/module-map.md" "Hidden Traps"
assert_contains "templates/test-baseline.md" "Module-to-Test Mapping"
assert_contains "templates/dependency-audit.md" "Verification Evidence"
assert_contains "templates/dependency-audit.md" "lockfile + project usage + package source"

echo "docs contract checks passed"
