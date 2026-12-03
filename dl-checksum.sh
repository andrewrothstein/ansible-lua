#!/usr/bin/env sh
set -e
MIRROR=https://www.lua.org/ftp

DIR=$(mktemp -d)
trap 'rm -rf "$DIR"' EXIT

dl()
{
    ver=$1
    file="lua-${ver}.tar.gz"
    url="${MIRROR}/${file}"
    lfile="${DIR}/${file}"

    if ! curl -fsSL --proto '=https' --tlsv1.2 -o "$lfile" "$url"; then
        echo "failed to download ${url}" >&2
        exit 1
    fi
    sum=$(sha256sum "$lfile" | awk '{print $1}')
    if ! printf '%s' "$sum" | grep -Eq '^[0-9a-f]{64}$'; then
        echo "invalid sha256 for ${url}: '${sum}'" >&2
        exit 1
    fi

    printf "  # %s\n" "$url"
    printf "  '%s': sha256:%s\n" "$ver" "$sum"
}

for v in "${@:-5.5.1}"; do
    dl "$v"
done
