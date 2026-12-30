#!/bin/bash

set -o errexit
set -o nounset
set -o pipefail

add_audit_ignores() {
    local reason=$1
    shift

    local entry
    for entry in "$@"; do
        composer config audit.ignore --json --merge "{\"${entry}\":\"${reason}\"}"
    done

    return 0
}

ALL_PHP_ADVISORIES=(
    PKSA-w9tt-7782-78jx
    PKSA-6qnp-f1m6-z5rd
    PKSA-4tv9-q4tx-dtbw
    PKSA-73fb-bh12-j3mr
    PKSA-xfg8-539h-2dnq
    PKSA-tmwv-kd81-1s1f
    PKSA-8zrx-kb98-ks5r
    PKSA-7hp8-6jmc-8rnm
    PKSA-yw1m-4rb2-k62j
    PKSA-q5t3-8g8c-p7t9
    PKSA-vkg8-98zx-4wms
    PKSA-drj8-zmg7-q2hs
    PKSA-q25n-5mw6-kn7b
    PKSA-ybnc-wbff-gtp5
)

OVERBROAD_RANGE_ADVISORIES=(
    PKSA-jms4-fggn-5mmn
    PKSA-dsd6-6541-26zs
)

JANE_PHP_7_ADVISORIES=(
    PKSA-nc2w-7z6g-9cgp
    PKSA-ssz8-rhq3-4yrf
    PKSA-428g-81ff-z5hs
    PKSA-21wm-x3xt-5ybf
    PKSA-1zf2-mpbq-tsnn
)

IBEXA_PACKAGES=(
    ibexa/admin-ui
    ibexa/admin-ui-assets
    ibexa/core
    ibexa/fieldtype-richtext
    ibexa/graphql
    ibexa/http-cache
    ibexa/post-install
    ibexa/solr
    ibexa/user
)

PHP74_PACKAGES=(
    webonyx/graphql-php
)

PHP7X_PHP80_PACKAGES=(
    twig/twig
)

PHP7X_PHP80_ADVISORIES=(
    PKSA-2rbx-bjdx-4d4d
    PKSA-fs5b-x5k4-1h39
    PKSA-8zx5-v2nz-58pb
    PKSA-w7t4-dwnw-cpj2
)

PHP_BELOW_82_ADVISORIES=(
    PKSA-gxrx-sxdy-684f
)

PHP_VERSION_INPUT=${1:-$(php -r 'echo PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION;')}
IFS=. read -r PHP_MAJOR_VERSION PHP_MINOR_VERSION _ <<< "$PHP_VERSION_INPUT"
PHP_VERSION=${PHP_MAJOR_VERSION}.${PHP_MINOR_VERSION}

add_audit_ignores \
    "The affected 3rd party component has no fixed version on the release line required by Ibexa DXP" \
    "${ALL_PHP_ADVISORIES[@]}"

add_audit_ignores \
    "The affected version range published on Packagist covers every version of the 3rd party component, including the fixed ones" \
    "${OVERBROAD_RANGE_ADVISORIES[@]}"

add_audit_ignores \
    "The affected 3rd party component has no fixed version on the 7.x line required by ibexa/connector-quable and ibexa/connector-raptor, the fix exists only in the BC-breaking 8.x line" \
    "${JANE_PHP_7_ADVISORIES[@]}"

add_audit_ignores \
    "The affected version range published on Packagist for advisories of Ibexa packages covers whole release lines, including the fixed versions" \
    "${IBEXA_PACKAGES[@]}"

if [[ "$PHP_VERSION" = "7.4" ]]; then
    add_audit_ignores \
        "The affected version of 3rd party component is installed on PHP 7.4. There is no alternative supporting PHP 7.4. Consider upgrading to PHP 8.1+" \
        "${PHP74_PACKAGES[@]}"
fi

if [[ "$PHP_VERSION" = "7.3" ]] || [[ "$PHP_VERSION" = "7.4" ]] || [[ "$PHP_VERSION" = "8.0" ]]; then
    add_audit_ignores \
        "The affected version of 3rd party component is installed on PHP ${PHP_VERSION}. There is no alternative supporting PHP ${PHP_VERSION}. Consider upgrading to PHP 8.1+" \
        "${PHP7X_PHP80_PACKAGES[@]}" \
        "${PHP7X_PHP80_ADVISORIES[@]}"
fi

if [[ "$PHP_MAJOR_VERSION" -lt 8 ]] || { [[ "$PHP_MAJOR_VERSION" -eq 8 ]] && [[ "$PHP_MINOR_VERSION" -lt 2 ]]; }; then
    add_audit_ignores \
        "The affected version of 3rd party component is installed on PHP ${PHP_VERSION}. There is no alternative supporting PHP ${PHP_VERSION}. Consider upgrading to PHP 8.2+" \
        "${PHP_BELOW_82_ADVISORIES[@]}"
fi
