#!/bin/sh
# SPDX-License-Identifier: MIT OR Apache-2.0
# Installs Kore Ink from https://koreink.org/testing on Alpine, Nura (postmarketOS) or Debian (D90):
#
#   curl -fsSL https://koreink.org/testing/install.sh | sh
#
# It adds the site's package repository, trusting its key only when the key's SHA-256 matches the
# one written below, and installs Kore Ink and its shell, then Kore Ink Reader as its own step. The
# refresh adapter for devices that run epdd is added when epdd is installed, or with --epdd. Runs
# as root, or through doas or sudo. POSIX sh, so it runs on BusyBox. Options:
#   --epdd      also install koreink-adapter-epdd
#   --no-reader leave out Kore Ink Reader
#   --repo-only add the repository and its key, install nothing
#
# The copy at https://koreink.org/testing may be the testing channel's (D97): then it adds the normal repository as
# well as the testing one, so that the package manager installs the newest of both, as Settings >
# About > Update Channel > Testing does.
#
# In the koreink-website repository this file is a template: koreink's Release workflow
# (scripts/release/site.sh) writes the site's address and the keys' checksums over the @NAME@
# words when it builds koreink.org.
set -eu

SITE=https://koreink.org/testing
# The normal channel's address: the same as SITE, except in the testing channel's copy.
NORMAL_SITE=https://koreink.org
ALPINE_RELEASE=v3.24
# The RSA key that signs the Alpine packages and the updates Settings installs (D90).
APK_KEY=fifthquark@koreink.org-6b3228ce.rsa.pub
APK_KEY_SHA256=5f6fc67e4bc2cbfd7d9863388e2a1ade1fd8c0b68069b2a27f74a9a8e801b012
DEB_SUITE=forky
DEB_KEY_SHA256=9103e6ddfe3e8bb5e4e3db393884e9f23db7ed96e315db4c4bc1a993609c6b4e

# Everything is in one function, read whole before it runs, so a download cut short runs nothing.
main() {
    epdd=
    reader=1
    install=1
    for a in "$@"; do
        case $a in
            --epdd) epdd=1 ;;
            --no-reader) reader= ;;
            --repo-only) install= ;;
            *)
                echo "Unknown option: $a" >&2
                exit 2
                ;;
        esac
    done

    say() { printf '%s\n' "$*" >&2; }
    fail() {
        say "Kore Ink was not installed: $*"
        exit 1
    }
    # An unfilled template names no site.
    case $SITE in
        http://* | https://*) ;;
        *) fail "this copy of the script has not been filled in; use the one on koreink.org." ;;
    esac
    # A site built before there were channels leaves NORMAL_SITE unfilled: one repository.
    case $NORMAL_SITE in
        http://* | https://*) ;;
        *) NORMAL_SITE=$SITE ;;
    esac
    # The repositories to add, the testing one first when this is the testing channel's copy.
    sites=$SITE
    [ "$NORMAL_SITE" = "$SITE" ] || sites="$SITE $NORMAL_SITE"

    # Root, or the first of doas and sudo.
    if [ "$(id -u)" = 0 ]; then
        as_root=
    elif command -v doas >/dev/null 2>&1; then
        as_root=doas
    elif command -v sudo >/dev/null 2>&1; then
        as_root=sudo
    else
        fail "run this as root, or install doas or sudo."
    fi
    root() { $as_root "$@"; }

    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT

    fetch() {
        if command -v curl >/dev/null 2>&1; then
            curl -fsSL -o "$2" "$1"
        elif command -v wget >/dev/null 2>&1; then
            wget -q -O "$2" "$1"
        else
            fail "it needs curl or wget to download."
        fi
    }

    # Download a key and check it against the checksum written in this script.
    key() {
        [ -n "$3" ] || fail "$SITE has no repository for this system."
        fetch "$SITE/$1" "$tmp/$1" || fail "could not download $SITE/$1."
        got=$(sha256sum "$tmp/$1" | cut -d ' ' -f 1)
        [ "$got" = "$3" ] || fail "the key at $SITE/$1 is not the expected one (SHA-256 $got, expected $3)."
        root install -D -m 644 "$tmp/$1" "$2"
        say "Trusted $1 (SHA-256 $3)."
    }

    # Kore Ink first, then Kore Ink Reader as its own step: they are separate packages with
    # their own versions and updates (D90), and one can be installed without the other.
    install_all() {
        set -- koreink koreink-shell
        [ -z "$epdd" ] || set -- "$@" koreink-adapter-epdd
        say "Installing Kore Ink: $*."
        add "$@" || fail "the package manager could not install Kore Ink."
        [ -n "$reader" ] || return 0
        if has koreink-reader; then
            say "Installing Kore Ink Reader: koreink-reader."
            add koreink-reader || fail "the package manager could not install Kore Ink Reader."
        else
            say "Note: Kore Ink Reader is not in the repository yet, so it is left out."
        fi
    }

    [ -r /etc/os-release ] || fail "this system does not say what it is (/etc/os-release)."
    # shellcheck disable=SC1091 # the system's own file
    id=$(. /etc/os-release && echo "${ID:-} ${ID_LIKE:-}")

    case " $id " in
        *" alpine "* | *" postmarketos "*)
            [ -n "$epdd" ] || ! command -v epdd >/dev/null 2>&1 || epdd=1
            have=$(cut -d . -f 1,2 /etc/alpine-release 2>/dev/null || true)
            if [ "v$have" != "$ALPINE_RELEASE" ]; then
                say "Note: these packages are built for Alpine $ALPINE_RELEASE, and this is $have."
            fi
            key "$APK_KEY" "/etc/apk/keys/$APK_KEY" "$APK_KEY_SHA256"
            for s in $sites; do
                repo=$s/alpine/$ALPINE_RELEASE
                if ! grep -qxF "$repo" /etc/apk/repositories; then
                    printf '%s\n' "$repo" | root tee -a /etc/apk/repositories >/dev/null
                    say "Added $repo to /etc/apk/repositories."
                fi
            done
            root apk update >/dev/null || fail "apk could not read the repositories."
            [ -n "$install" ] || exit 0
            has() { apk search -qe "$1" | grep -qx "$1"; }
            add() { root apk add "$@"; }
            install_all
            ;;
        *" debian "*)
            [ -n "$epdd" ] || ! command -v epdd >/dev/null 2>&1 || epdd=1
            key koreink.gpg /usr/share/keyrings/koreink.gpg "$DEB_KEY_SHA256"
            # Settings > About checks the site's updates with the RSA key (on Alpine, apk's keys).
            key "$APK_KEY" "/etc/koreink/update-keys/$APK_KEY" "$APK_KEY_SHA256"
            uris=
            for s in $sites; do uris="${uris:+$uris }$s/debian"; done
            printf '%s\n' \
                "Types: deb" \
                "URIs: $uris" \
                "Suites: $DEB_SUITE" \
                "Components: main" \
                "Signed-By: /usr/share/keyrings/koreink.gpg" > "$tmp/koreink.sources"
            root install -D -m 644 "$tmp/koreink.sources" /etc/apt/sources.list.d/koreink.sources
            say "Added $uris ($DEB_SUITE) to /etc/apt/sources.list.d/koreink.sources."
            root apt-get update >/dev/null || fail "apt could not read the repositories."
            [ -n "$install" ] || exit 0
            has() { apt-cache show "$1" >/dev/null 2>&1; }
            # koreink recommends the reader, so with --no-reader apt is told to leave it out
            # ("koreink-reader-"), unless it is installed already.
            hold=
            if [ -z "$reader" ] && ! dpkg-query -W -f '${db:Status-Status}' koreink-reader 2>/dev/null | grep -qx installed; then
                hold=koreink-reader-
            fi
            # shellcheck disable=SC2086 # hold is one word or none
            add() { root env DEBIAN_FRONTEND=noninteractive apt-get install -y "$@" $hold; }
            install_all
            ;;
        *)
            fail "this script knows Alpine, Nura and Debian, and this is $id."
            ;;
    esac
    say "Kore Ink is installed. Choose Kore Ink in your login manager, or run koreink-session from a text console."
}

main "$@"
