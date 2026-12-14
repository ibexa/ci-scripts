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

PHP74_ADVISORIES=(
    PKSA-xwpn-zs9j-6wy5
    PKSA-sf9j-1gs7-xzvx
    PKSA-7h5p-prw9-w5nr
)

PHP7X_PHP80_ADVISORIES=(
    PKSA-5k7f-wvjj-jrgw
    PKSA-sjvz-tbbr-vwth
    PKSA-h8hf-ytnd-5t9q
    PKSA-wwb1-81rc-pd65
    PKSA-hgmw-wn4d-hpcy
    PKSA-kvv6-36cr-fkzb
    PKSA-n14z-jjjg-g8vd
    PKSA-3mcc-k66d-pydb
    PKSA-gw7n-z4yx-7xjt
    PKSA-dpx1-78wg-1kqs
    PKSA-21g2-dzjv-sky5
    PKSA-v3kg-5xkr-pykw
    PKSA-yhcn-xrg3-68b1
    PKSA-2wrf-1xmk-1pky
    PKSA-6319-ffpf-gx66
    PKSA-n7sg-8f52-pqtf
    PKSA-8kk8-h2xr-h5nx
    PKSA-2rbx-bjdx-4d4d
    PKSA-fs5b-x5k4-1h39
    PKSA-fbvq-z33h-r2np
    PKSA-g9zw-qxh8-pq8w
    PKSA-yd6k-t2gh-1m43
    PKSA-1tmc-rt7x-12w6
    PKSA-xx6c-6d96-db2w
    PKSA-8zx5-v2nz-58pb
    PKSA-hs2m-ms65-2zgg
    PKSA-tfq6-ydd8-dhbf
    PKSA-v6ry-d7gg-9dnc
    PKSA-szz8-81wy-3x8z
    PKSA-hjpc-r7p2-zyfx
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
        "${PHP74_ADVISORIES[@]}"
fi

if [[ "$PHP_VERSION" = "7.3" ]] || [[ "$PHP_VERSION" = "7.4" ]] || [[ "$PHP_VERSION" = "8.0" ]]; then
    add_audit_ignores \
        "The affected version of 3rd party component is installed on PHP ${PHP_VERSION}. There is no alternative supporting PHP ${PHP_VERSION}. Consider upgrading to PHP 8.1+" \
        "${PHP7X_PHP80_ADVISORIES[@]}"
fi

if [[ "$PHP_MAJOR_VERSION" -lt 8 ]] || { [[ "$PHP_MAJOR_VERSION" -eq 8 ]] && [[ "$PHP_MINOR_VERSION" -lt 2 ]]; }; then
    add_audit_ignores \
        "The affected version of 3rd party component is installed on PHP ${PHP_VERSION}. There is no alternative supporting PHP ${PHP_VERSION}. Consider upgrading to PHP 8.2+" \
        "${PHP_BELOW_82_ADVISORIES[@]}"
fi
