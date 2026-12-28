#!/bin/sh
# Packages a built Shinku Plus for Linux, into release/: a .deb for Debian, Ubuntu and Mint, and a
# folder with a PKGBUILD for Arch. It installs beside the original Shinku.
#   packaging/plus.sh BINARY LICENSES    LICENSES is a folder with the licenses of what is linked in
set -eu
binary=$(realpath "$1")
licenses=$(realpath "$2")
cd "$(dirname "$0")/.."
version=$(tools/release/version.sh)+plus1
mkdir -p release
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT

root="$stage/deb"
install -D "$binary" "$root/usr/bin/shinku-plus"
install -Dm644 packaging/shinku-plus.desktop "$root/usr/share/applications/shinku-plus.desktop"
install -Dm644 assets/shinku.png "$root/usr/share/icons/hicolor/512x512/apps/shinku-plus.png"
install -Dm644 LICENSE "$root/usr/share/doc/shinku-plus/copyright"
install -m644 "$licenses"/* "$root/usr/share/doc/shinku-plus/"

mkdir -p "$stage/debian" "$root/DEBIAN" && touch "$stage/debian/control"
depends=$(cd "$stage" && dpkg-shlibdeps -O deb/usr/bin/shinku-plus 2>/dev/null | sed -n 's/^shlibs:Depends=//p')
[ -n "$depends" ] || { echo "dpkg-shlibdeps found no libraries" >&2; exit 1; }
cat > "$root/DEBIAN/control" <<CONTROL
Package: shinku-plus
Version: $version
Architecture: amd64
Maintainer: Local build <root@localhost>
Section: utils
Priority: optional
Installed-Size: $(du -ks "$root/usr" | cut -f1)
Depends: $depends, libvulkan1
Recommends: mesa-vulkan-drivers | vulkan-icd, libglib2.0-bin, xdg-utils, pkexec
Description: Disk map with cleanup, duplicates and leftovers
 Shinku with more pages: what the system can do without, identical files and
 folders of removed apps. Based on Shinku by Handcut (MIT).
CONTROL
dpkg-deb --root-owner-group --build "$root" "release/shinku-plus_${version}_amd64.deb"

arch=release/arch
mkdir -p "$arch"
tar -C "$licenses" -cf "$arch/licenses.tar" --owner=0 --group=0 --sort=name .
install -m755 "$binary" "$arch/shinku-plus"
install -m644 packaging/shinku-plus.desktop LICENSE "$arch/"
install -m644 assets/shinku.png "$arch/shinku-plus.png"
cat > "$arch/PKGBUILD" <<PKG
# Run "makepkg -si" in this folder.
pkgname=shinku-plus
pkgver=$(tools/release/version.sh).plus1
pkgrel=1
pkgdesc="Disk map with cleanup, duplicates and leftovers (based on Shinku)"
arch=(x86_64)
license=(MIT)
depends=(glibc wayland libxkbcommon libxcb harfbuzz fontconfig freetype2 vulkan-icd-loader glib2 xdg-utils)
optdepends=('polkit: clean the system page' 'vulkan-driver: the driver of your graphics card')
options=(!strip !debug)
source=(shinku-plus shinku-plus.desktop shinku-plus.png LICENSE licenses.tar)
noextract=(licenses.tar)
sha256sums=($(cd "$arch" && for f in shinku-plus shinku-plus.desktop shinku-plus.png LICENSE licenses.tar; do printf "'%s' " "$(sha256sum "$f" | cut -d' ' -f1)"; done))
package() {
    install -Dm755 shinku-plus "\$pkgdir/usr/bin/shinku-plus"
    install -Dm644 shinku-plus.desktop "\$pkgdir/usr/share/applications/shinku-plus.desktop"
    install -Dm644 shinku-plus.png "\$pkgdir/usr/share/icons/hicolor/512x512/apps/shinku-plus.png"
    install -Dm644 LICENSE "\$pkgdir/usr/share/licenses/shinku-plus/LICENSE"
    tar -C "\$pkgdir/usr/share/licenses/shinku-plus" --no-same-owner -xf licenses.tar
}
PKG
echo "ok: release/shinku-plus_${version}_amd64.deb and $arch"
