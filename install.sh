#!/bin/sh
# Installs the latest browsy on Linux (x64) or macOS:
#   curl -fsSL https://raw.githubusercontent.com/codepoint-vc/wubly-releases/main/install.sh | sh
# Linux: Debian/Ubuntu (and Mint) get the .deb through apt (asks for your password); other distributions get the
# AppImage in ~/.local/bin/browsy. Set BROWSY_FORMAT=appimage to choose the AppImage on Debian too.
# macOS: the .dmg for this Mac's chip, copied into /Applications.
# Every download is checked against the .sha256 file published beside it.
set -eu

REPO="codepoint-vc/wubly-releases"
say() { printf '%s\n' "$*"; }
die() { printf 'browsy install: %s\n' "$*" >&2; exit 1; }

command -v curl >/dev/null 2>&1 || die "curl is missing."

say "Looking up the latest browsy..."
url=$(curl -fsSL -o /dev/null -w '%{url_effective}' "https://github.com/$REPO/releases/latest") || die "couldn't reach GitHub."
tag=${url##*/}
case "$tag" in v[0-9]*) ;; *) die "couldn't find the latest release (got $url)." ;; esac
ver=${tag#v}
base="https://github.com/$REPO/releases/download/$tag"

os=$(uname -s)
arch=$(uname -m)
format=""
case "$os" in
  Linux)
    [ "$arch" = x86_64 ] || die "browsy for Linux is built for x86_64 only (this is $arch)."
    if [ "${BROWSY_FORMAT:-}" != appimage ] && command -v apt-get >/dev/null 2>&1 && command -v dpkg >/dev/null 2>&1; then
      format=deb; name="browsy_${ver}_amd64.deb"
    else
      format=appimage; name="browsy_${ver}_amd64.AppImage"
    fi
    ;;
  Darwin)
    format=dmg
    case "$arch" in
      arm64) name="browsy_${ver}_aarch64.dmg" ;;
      x86_64) name="browsy_${ver}_x64.dmg" ;;
      *) die "unknown Mac chip: $arch." ;;
    esac
    ;;
  *) die "this script is for Linux and macOS; on Windows, see https://github.com/$REPO#install-on-windows" ;;
esac

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT INT TERM

say "Downloading $name..."
curl -fL --progress-bar -o "$dir/$name" "$base/$name" \
  || die "$tag has no $name yet (see https://github.com/$REPO/releases/tag/$tag)."
curl -fsSL -o "$dir/$name.sha256" "$base/$name.sha256" || die "$tag has no checksum for $name."

expected=$(awk '{print tolower($1); exit}' "$dir/$name.sha256")
if command -v sha256sum >/dev/null 2>&1; then
  actual=$(sha256sum "$dir/$name" | awk '{print tolower($1)}')
else
  actual=$(shasum -a 256 "$dir/$name" | awk '{print tolower($1)}')
fi
[ "$actual" = "$expected" ] || die "checksum mismatch: expected $expected, got $actual. Not installing."

say "Installing browsy $tag..."
case "$format" in
  deb)
    # apt runs as the _apt user, which must be able to read the package.
    chmod 755 "$dir"; chmod 644 "$dir/$name"
    sudo=""; [ "$(id -u)" -eq 0 ] || sudo=sudo
    # stdin from the terminal: under `curl | sh` it is the script itself.
    $sudo apt-get install -y "$dir/$name" </dev/tty || die "apt couldn't install $name."
    say "browsy is installed. Open it from your applications menu, or run: browsy"
    ;;
  appimage)
    mkdir -p "$HOME/.local/bin"
    install -m 755 "$dir/$name" "$HOME/.local/bin/browsy"
    say "browsy is installed at ~/.local/bin/browsy."
    case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) say "Add ~/.local/bin to your PATH to run it as: browsy" ;; esac
    command -v fusermount >/dev/null 2>&1 || command -v fusermount3 >/dev/null 2>&1 \
      || say "AppImages need FUSE: on Fedora, sudo dnf install fuse; on Arch, sudo pacman -S fuse2."
    ;;
  dmg)
    mnt="$dir/mnt"; mkdir -p "$mnt"
    hdiutil attach -nobrowse -quiet -mountpoint "$mnt" "$dir/$name" || die "couldn't open $name."
    app=$(find "$mnt" -maxdepth 1 -name '*.app' | head -n 1)
    [ -n "$app" ] || { hdiutil detach -quiet "$mnt"; die "$name has no app inside."; }
    rm -rf "/Applications/$(basename "$app")"
    cp -R "$app" /Applications/ || { hdiutil detach -quiet "$mnt"; die "couldn't copy to /Applications."; }
    hdiutil detach -quiet "$mnt"
    say "browsy is installed in /Applications. Open it from Launchpad or Spotlight."
    ;;
esac
