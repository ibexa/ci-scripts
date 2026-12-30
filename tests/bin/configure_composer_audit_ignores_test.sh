#!/bin/bash

set -o errexit
set -o nounset
set -o pipefail

ROOT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
SCRIPT=${ROOT_DIR}/bin/_common/configure_composer_audit_ignores.sh
TEST_DIR=$(mktemp -d)
OUTPUT=${TEST_DIR}/composer-calls

cleanup() {
    rm -rf "$TEST_DIR"
    return 0
}
trap cleanup EXIT

cat > "${TEST_DIR}/composer" <<'EOF'
#!/bin/bash
printf '%s\n' "$*" >> "$COMPOSER_CALLS_OUTPUT"
if [ "${COMPOSER_FAILURE:-0}" = "1" ]; then
    exit 1
fi
EOF
chmod +x "${TEST_DIR}/composer"

run_for_version() {
    local version=$1
    : > "$OUTPUT"
    COMPOSER_CALLS_OUTPUT=$OUTPUT PATH="${TEST_DIR}:${PATH}" bash "$SCRIPT" "$version"
    return 0
}

assert_line_count() {
    local expected=$1
    local actual
    actual=$(wc -l < "$OUTPUT")

    if [[ "$actual" -ne "$expected" ]]; then
        echo "Expected ${expected} Composer calls, got ${actual}" >&2
        exit 1
    fi
    return 0
}

run_for_version 7.3
assert_line_count 36
grep -q PKSA-gxrx-sxdy-684f "$OUTPUT"
grep -q PKSA-w9tt-7782-78jx "$OUTPUT"
grep -q '"twig/twig"' "$OUTPUT"
grep -q PKSA-w7t4-dwnw-cpj2 "$OUTPUT"
! grep -q '"webonyx/graphql-php"' "$OUTPUT"

run_for_version 7.4.33
assert_line_count 37
grep -q PKSA-gxrx-sxdy-684f "$OUTPUT"
grep -q '"webonyx/graphql-php"' "$OUTPUT"
grep -q PKSA-8zx5-v2nz-58pb "$OUTPUT"
grep -q '"twig/twig"' "$OUTPUT"
grep -q PKSA-w7t4-dwnw-cpj2 "$OUTPUT"
grep -q PKSA-w9tt-7782-78jx "$OUTPUT"

run_for_version 8.0
assert_line_count 36
grep -q PKSA-gxrx-sxdy-684f "$OUTPUT"
grep -q '"twig/twig"' "$OUTPUT"
grep -q PKSA-w7t4-dwnw-cpj2 "$OUTPUT"
! grep -q '"webonyx/graphql-php"' "$OUTPUT"

run_for_version 8.1
assert_line_count 31
grep -q PKSA-gxrx-sxdy-684f "$OUTPUT"
grep -q PKSA-w9tt-7782-78jx "$OUTPUT"
! grep -q '"twig/twig"' "$OUTPUT"
! grep -q PKSA-w7t4-dwnw-cpj2 "$OUTPUT"

run_for_version 8.2
assert_line_count 30
! grep -q PKSA-gxrx-sxdy-684f "$OUTPUT"

run_for_version 8.3
assert_line_count 30
grep -q PKSA-yw1m-4rb2-k62j "$OUTPUT"
grep -q PKSA-q5t3-8g8c-p7t9 "$OUTPUT"
grep -q PKSA-vkg8-98zx-4wms "$OUTPUT"
grep -q PKSA-drj8-zmg7-q2hs "$OUTPUT"
grep -q PKSA-q25n-5mw6-kn7b "$OUTPUT"
grep -q PKSA-ybnc-wbff-gtp5 "$OUTPUT"
grep -q PKSA-jms4-fggn-5mmn "$OUTPUT"
grep -q PKSA-dsd6-6541-26zs "$OUTPUT"
grep -q PKSA-nc2w-7z6g-9cgp "$OUTPUT"
grep -q PKSA-ssz8-rhq3-4yrf "$OUTPUT"
grep -q PKSA-428g-81ff-z5hs "$OUTPUT"
grep -q PKSA-21wm-x3xt-5ybf "$OUTPUT"
grep -q PKSA-1zf2-mpbq-tsnn "$OUTPUT"
grep -q '"ibexa/fieldtype-richtext"' "$OUTPUT"
grep -q '"ibexa/user"' "$OUTPUT"

if COMPOSER_CALLS_OUTPUT=$OUTPUT PATH="${TEST_DIR}:${PATH}" COMPOSER_FAILURE=1 bash "$SCRIPT" 7.3; then
    echo 'Expected a Composer failure to be propagated' >&2
    exit 1
fi
