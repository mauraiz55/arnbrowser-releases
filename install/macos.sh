#!/bin/bash
# Installs (or reinstalls) the newest ArnBrowser Manager on a Mac with Apple
# silicon, from the release server:
#
#   curl -fsSL https://mauraiz55.github.io/arnbrowser-releases/install/macos.sh | bash
#
# A browser marks the files it downloads with the quarantine attribute, and
# Gatekeeper then refuses the first start of an app that Apple did not sign
# ("Not Opened"). Files that curl downloads carry no such mark, so the Manager
# installed by this script starts without that step. Its own updates remove
# the mark too (docs/MACOS.md).
#
# What it does: reads manager/stable-macarm64.json (from GitHub Pages; when
# that fails, once from the older R2 release server), downloads the zip it names,
# checks its size and SHA-256, checks the bundle's code signature, puts
# ArnBrowser-Manager.app into /Applications (or ~/Applications when
# /Applications cannot be written) and opens it. An existing copy there is
# moved to the Trash first. The data folder
# (~/Library/Application Support/ArnBrowser) is not touched.
#
# Environment (for testing): ARN_SERVER (release server URL; no fallback),
# ARN_INSTALL_DIR (target folder), ARN_NO_OPEN=1 (do not open the app).

# Everything is inside main, so a download cut off half way runs nothing.
main() {
  set -euo pipefail

  local server="${ARN_SERVER:-https://mauraiz55.github.io/arnbrowser-releases}"
  server="${server%/}"
  # The R2 release server keeps serving the lists while they move to GitHub
  # Pages; read only when the list cannot be read there (not for ARN_SERVER).
  local fallback=""
  [ -n "${ARN_SERVER:-}" ] || fallback="https://pub-742e414cf9f349e097bdb668ab37910e.r2.dev"
  local app_name="ArnBrowser-Manager.app"

  say() { printf '%s\n' "$*"; }
  die() { printf 'ArnBrowser install: %s\n' "$*" >&2; exit 1; }

  [ "$(uname -s)" = Darwin ] || die "this installer is for macOS."
  # hw.optional.arm64 is 1 on Apple silicon, also under Rosetta.
  [ "$(sysctl -n hw.optional.arm64 2>/dev/null || echo 0)" = 1 ] ||
    die "the Manager needs a Mac with Apple silicon (M1 or later)."
  local os_major
  os_major="$(sw_vers -productVersion | cut -d. -f1)"
  [ "$os_major" -ge 12 ] 2>/dev/null || die "the Manager needs macOS 12 or later."

  tmp=""
  tmp="$(mktemp -d "${TMPDIR:-/tmp}/arnbrowser-install.XXXXXX")"
  trap '[ -n "${tmp:-}" ] && rm -rf -- "$tmp"' EXIT

  fetch() { curl -fsSL --retry 3 -H 'Cache-Control: no-cache' -o "$2" "$1"; }
  field() { plutil -extract "$1" raw -o - "$tmp/list.json" 2>/dev/null; }

  say "Reading the newest version..."
  if ! fetch "$server/manager/stable-macarm64.json" "$tmp/list.json"; then
    [ -n "$fallback" ] || die "could not read $server/manager/stable-macarm64.json"
    say "Could not read $server/manager/stable-macarm64.json; trying $fallback..."
    server="$fallback"
    fetch "$server/manager/stable-macarm64.json" "$tmp/list.json" ||
      die "could not read $server/manager/stable-macarm64.json"
  fi
  local platform version url sha size
  platform="$(field platform || true)"
  version="$(field version || true)"
  url="$(field package.url || true)"
  sha="$(field package.sha256 || true)"
  size="$(field package.size || true)"
  [ "$platform" = macarm64 ] || die "the version list is not for macOS arm64."
  [[ "$version" =~ ^[0-9]+(\.[0-9]+){1,3}$ ]] || die "the version list has no valid version."
  [[ "$sha" =~ ^[0-9a-f]{64}$ ]] || die "the version list has no valid SHA-256."
  [[ "$size" =~ ^[0-9]+$ ]] || die "the version list has no valid size."
  [[ "$url" =~ ^[A-Za-z0-9._/:-]+$ ]] || die "the version list has no valid package URL."
  case "$url" in
    https://*) ;;
    *://*) die "the package URL must use https." ;;
    /*|*..*) die "the package URL is not valid." ;;
    *) url="$server/manager/$url" ;;
  esac

  say "Downloading ArnBrowser Manager $version..."
  fetch "$url" "$tmp/manager.zip" || die "could not download $url"
  [ "$(stat -f %z "$tmp/manager.zip")" = "$size" ] ||
    die "the download has the wrong size; nothing was installed."
  [ "$(shasum -a 256 "$tmp/manager.zip" | cut -d' ' -f1)" = "$sha" ] ||
    die "the download has the wrong SHA-256; nothing was installed."

  mkdir "$tmp/x"
  ditto -x -k "$tmp/manager.zip" "$tmp/x" || die "could not unpack the download."
  local new="$tmp/x/$app_name"
  [ "$(ls -A "$tmp/x")" = "$app_name" ] && [ -x "$new/Contents/MacOS/arnmanager" ] ||
    die "the download does not hold $app_name; nothing was installed."
  codesign --verify --deep --strict "$new" 2>/dev/null ||
    die "the app's signature is broken; nothing was installed."
  xattr -dr com.apple.quarantine "$new" 2>/dev/null || true

  local dir="${ARN_INSTALL_DIR:-/Applications}"
  if [ -z "${ARN_INSTALL_DIR:-}" ] && [ ! -w "$dir" ]; then
    dir="$HOME/Applications"
    say "/Applications cannot be written by this account; installing into $dir."
  fi
  mkdir -p "$dir"
  local dest="$dir/$app_name"
  if pgrep -f "$dest/Contents/MacOS/arnmanager" >/dev/null 2>&1; then
    die "the Manager in $dir is running. Quit it (ArnBrowser-Manager > Quit) and run this again."
  fi

  # Copy next to the target first, so the swap below is a rename.
  local staged="$dir/.$app_name.installing"
  rm -rf -- "$staged"
  ditto "$new" "$staged" || die "could not write to $dir."
  if [ -e "$dest" ]; then
    local trash="$HOME/.Trash/ArnBrowser-Manager $(date +%Y%m%d-%H%M%S).app"
    mkdir -p "$HOME/.Trash"
    mv "$dest" "$trash" || { rm -rf -- "$staged"; die "could not move the old $dest to the Trash."; }
    say "The old copy was moved to the Trash."
  fi
  mv "$staged" "$dest" || die "could not put the app into $dir."

  say "Installed ArnBrowser Manager $version in $dest"
  if [ "${ARN_NO_OPEN:-}" != 1 ]; then
    open "$dest" || say "Open it from $dir."
  fi
}

main "$@"
