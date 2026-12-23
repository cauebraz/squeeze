#!/bin/sh
# Installs squeeze from a GitHub release after checking its SHA-256.
#
#   curl -fsSL https://raw.githubusercontent.com/cauebraz/squeeze/main/scripts/install.sh | sh
#   curl -fsSL https://raw.githubusercontent.com/cauebraz/squeeze/main/scripts/install.sh | sh -s -- <version>
#
# SQUEEZE_INSTALL_DIR sets the directory, ~/.local/bin by default.
set -eu

fail() {
    echo "squeeze install: $*" >&2
    exit 1
}

main() {
    releases="${SQUEEZE_BASE_URL:-https://github.com/cauebraz/squeeze/releases}"
    dir="${SQUEEZE_INSTALL_DIR:-$HOME/.local/bin}"
    case "${1:-}" in
        "") url="$releases/latest/download" ;;
        v*) url="$releases/download/$1" ;;
        *) url="$releases/download/v$1" ;;
    esac

    os="$(uname -s)"
    case "$os" in
        Linux) os=linux ;;
        Darwin) os=darwin ;;
        *) fail "no binary for $os; with Go: go install github.com/cauebraz/squeeze/cmd/squeeze@latest" ;;
    esac
    arch="$(uname -m)"
    case "$arch" in
        x86_64 | amd64) arch=amd64 ;;
        arm64 | aarch64) arch=arm64 ;;
        *) fail "no binary for $arch; with Go: go install github.com/cauebraz/squeeze/cmd/squeeze@latest" ;;
    esac
    if [ "$os" = darwin ] && [ "$(sysctl -in sysctl.proc_translated 2>/dev/null)" = 1 ]; then
        arch=arm64
    fi

    if command -v sha256sum >/dev/null 2>&1; then
        sha=sha256sum
    elif command -v shasum >/dev/null 2>&1; then
        sha="shasum -a 256"
    else
        fail "sha256sum or shasum is required"
    fi

    archive="squeeze_${os}_${arch}.tar.gz"
    tmp="$(mktemp -d)"
    trap 'rm -rf "$tmp"' EXIT
    curl -fsSL -o "$tmp/$archive" "$url/$archive" || fail "cannot download $url/$archive"
    curl -fsSL -o "$tmp/checksums.txt" "$url/checksums.txt" || fail "cannot download $url/checksums.txt"
    want="$(awk -v f="$archive" '$2 == f { print $1 }' "$tmp/checksums.txt")"
    got="$($sha "$tmp/$archive" | awk '{ print $1 }')"
    [ -n "$want" ] || fail "checksums.txt does not list $archive"
    [ "$want" = "$got" ] || fail "checksum mismatch for $archive: want $want, got $got"

    tar -xzf "$tmp/$archive" -C "$tmp" squeeze
    mkdir -p "$dir"
    install -m 0755 "$tmp/squeeze" "$dir/squeeze"
    echo "installed $("$dir/squeeze" --version) to $dir/squeeze"

    case ":$PATH:" in
        *":$dir:"*) ;;
        *)
            case "${SHELL:-}" in
                */zsh) rc="$HOME/.zshrc" ;;
                */bash) rc="$HOME/.bashrc" ;;
                *) rc="$HOME/.profile" ;;
            esac
            echo "$dir is not on PATH. Add it and open a new terminal:"
            echo "  echo 'export PATH=\"$dir:\$PATH\"' >> $rc"
            ;;
    esac
}

main "$@"
