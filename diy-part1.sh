#!/bin/bash
# Minimal DIY for PT1500-H01: WG + MicroSocks + Passwall2 only.
# Runs before feeds update, cwd = openwrt source root.
set -o pipefail

echo "=========================================="
echo "DIY: minimal WG + MicroSocks + Passwall2"
echo "=========================================="

# Upstream image/Makefile has a bad package name that breaks PER_DEVICE_ROOTFS.
IMG_MK="target/linux/rtl9617c/image/Makefile"
if [ -f "$IMG_MK" ] && grep -qw 'conntrack-tools' "$IMG_MK"; then
  sed -i 's/\bconntrack-tools\b/conntrack/g' "$IMG_MK"
  echo "OK: conntrack-tools -> conntrack"
fi

PKG_DIR="package/custom"
mkdir -p "$PKG_DIR"

clone() {
  local br="$1" url="$2" dir="$3"
  [ -d "$dir" ] && { echo "skip: $dir"; return 0; }
  echo "clone $url -> $dir (branch $br)"
  git clone --depth 1 -b "$br" "$url" "$dir" 2>&1 | tail -3
  [ -d "$dir" ] || { echo "::error::clone failed: $url"; return 1; }
}

# Passwall2 LuCI + its package feed (xray / geoview / geoip / geosite ...)
clone main https://github.com/Openwrt-Passwall/openwrt-passwall2 "$PKG_DIR/openwrt-passwall2" || exit 1
clone main https://github.com/xiaorouji/openwrt-passwall-packages "$PKG_DIR/openwrt-passwall-packages" || exit 1

# No zerotier, no openclash, no FTTR feeds for this build.
echo "=========================================="
echo "DIY done"
echo "=========================================="
