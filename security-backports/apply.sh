#!/bin/sh
# Apply December 2026 OpenWrt security backports to packages that lag behind
# OpenWrt main in crysister/rtl9617c-immortalwrt (snapshot 2026-12-22).
# Run from the openwrt/ tree root.  Sources: openwrt/openwrt master (the same
# fixes that shipped in OpenWrt 25.12.7); already-fixed packages are untouched:
#   uhttpd 2026.11.05~93b05e0b  (GHSA-788h-w5m4-j5xv + 3 companions)
#   rpcd 2026.10.28~469d7852    (GHSA-r2w2-q7cw-cfp2, GHSA-q5gr-86pq-vvwr)
#   libubox 2026.11.03~a396f38a (GHSA-r59q-rcp6-w5j2)
#   cgi-io 2026.07.21~31cb3c89  (GHSA-wvhq-qmwj-grj2)
#   musl 1.2.6 + 008-regex-avoid-int-overflow-in-regcomp.patch
set -eu

SRC="$(cd "$(dirname "$0")" && pwd)"

[ -f package/network/services/dnsmasq/Makefile ] || { echo "apply.sh: not in openwrt tree"; exit 1; }

# --- dnsmasq: add missing upstream security patches 016-036 ---
cp -a "$SRC/dnsmasq/patches/." package/network/services/dnsmasq/patches/
sed -i 's/^PKG_RELEASE:=16$/PKG_RELEASE:=17/' package/network/services/dnsmasq/Makefile
grep -q '^PKG_RELEASE:=17$' package/network/services/dnsmasq/Makefile
n=$(ls package/network/services/dnsmasq/patches/0*.patch | wc -l)
[ "$n" -ge 36 ] || { echo "dnsmasq patches incomplete: $n"; exit 1; }

# --- busybox: backport udhcpc/nslookup/tar/awk fixes (openwrt commit 7685ee42) ---
cp -a "$SRC/busybox/patches/." package/utils/busybox/patches/
rm -f package/utils/busybox/patches/302-ash-clear-bb_got_signal-for-non-interactive-shell.patch
sed -i 's/^PKG_RELEASE:=5$/PKG_RELEASE:=6/' package/utils/busybox/Makefile
grep -q '^PKG_RELEASE:=6$' package/utils/busybox/Makefile

# --- procd: 2026-12-14 (GHSA-prm4-4v9v-r56r, GHSA-mj72-jhc6-x82j) ---
sed -i -e 's/^PKG_RELEASE:=3$/PKG_RELEASE:=4/' \
       -e 's/^PKG_MIRROR_HASH:=.*/PKG_MIRROR_HASH:=eb1b534665a549cb9b7c5075bb70040733daaa3079d8e17076e76b20d90425ba/' \
       -e 's/^PKG_SOURCE_DATE:=.*/PKG_SOURCE_DATE:=2026-12-14/' \
       -e 's/^PKG_SOURCE_VERSION:=.*/PKG_SOURCE_VERSION:=e9c33ebee813ec41021537ec912969db541d8665/' \
       package/system/procd/Makefile
grep -q 'PKG_SOURCE_VERSION:=e9c33ebee813ec41021537ec912969db541d8665' package/system/procd/Makefile

# --- dropbear: 2026.95 (CVE-2026-146431 ECDSA timing, authorized_keys perms) ---
# patches from openwrt main (100/130/160/600 rebased upstream, 100 also adds
# the root authorized_keys permission check)
cp -a "$SRC/dropbear/patches/." package/network/services/dropbear/patches/
sed -i -e 's/^PKG_VERSION:=2026.94$/PKG_VERSION:=2026.95/' \
       -e 's/^PKG_RELEASE:=3$/PKG_RELEASE:=2/' \
       -e 's/^PKG_HASH:=.*/PKG_HASH:=931b8ed5e8f5493951af656bf0e52164e7cc49a073f8942fabb580472680ad36/' \
       package/network/services/dropbear/Makefile
grep -q '^PKG_VERSION:=2026.95$' package/network/services/dropbear/Makefile

# --- odhcpd: 2026-12-06 (GHSA-qpq7-cgh5-85q3) ---
sed -i -e 's/^PKG_MIRROR_HASH:=.*/PKG_MIRROR_HASH:=b40de0c6d0f53f5ed22a3b6c9db404b78e5b5f5f7e962e6178c747d8ab203b97/' \
       -e 's/^PKG_SOURCE_DATE:=.*/PKG_SOURCE_DATE:=2026-12-06/' \
       -e 's/^PKG_SOURCE_VERSION:=.*/PKG_SOURCE_VERSION:=2ff11d6b41d2bd53e6d5a2336694438e9b0e33a0/' \
       package/network/services/odhcpd/Makefile
grep -q 'PKG_SOURCE_VERSION:=2ff11d6b41d2bd53e6d5a2336694438e9b0e33a0' package/network/services/odhcpd/Makefile

# --- ustream-ssl: 2026-12-16 (GHSA-w2jm-pvcf-5gwp) ---
sed -i -e 's/^PKG_SOURCE_DATE:=.*/PKG_SOURCE_DATE:=2026-12-16/' \
       -e 's/^PKG_SOURCE_VERSION:=.*/PKG_SOURCE_VERSION:=56be6cb483d6dc241a46a01b477e45af062123dd/' \
       -e 's/^PKG_MIRROR_HASH:=.*/PKG_MIRROR_HASH:=7d9f3fa300f5f9148bd6ef99e05b4ef8da1a7c14d574e80540083d0f8ea2ea4a/' \
       package/libs/ustream-ssl/Makefile
grep -q 'PKG_SOURCE_VERSION:=56be6cb483d6dc241a46a01b477e45af062123dd' package/libs/ustream-ssl/Makefile

# --- iwinfo: 2026-12-16 (GHSA-43f3-wqwg-9588) ---
cp -a "$SRC/iwinfo/patches/." package/network/utils/iwinfo/patches/
sed -i -e 's/^PKG_SOURCE_DATE:=.*/PKG_SOURCE_DATE:=2026-12-16/' \
       -e 's/^PKG_SOURCE_VERSION:=.*/PKG_SOURCE_VERSION:=fddb86425d7ac61b7366a43236647ab7756768cc/' \
       -e 's/^PKG_MIRROR_HASH:=.*/PKG_MIRROR_HASH:=9ceaf9c84fe8fe7baae2ec0e751f9d6bc94e0f3520faae80e2ade1da13bceae9/' \
       package/network/utils/iwinfo/Makefile
grep -q 'PKG_SOURCE_VERSION:=fddb86425d7ac61b7366a43236647ab7756768cc' package/network/utils/iwinfo/Makefile

echo "security backports applied (dnsmasq $n patches, busybox/procd/dropbear/odhcpd/ustream-ssl/iwinfo bumped)"
