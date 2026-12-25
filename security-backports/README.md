# Dec 2026 OpenWrt security backports

`crysister/rtl9617c-immortalwrt` (source snapshot 2026-12-22, `71c78e1`) lags
OpenWrt main for several packages fixed in OpenWrt 25.12.7 (2026-12-21).
`apply.sh` brings the build in line without touching the base tree.

| Package | Before | After | Advisory / CVE |
|---|---|---|---|
| dnsmasq (full) | 2.93-r16, patches 001-015 | 2.93-r17, patches 001-036 | CVE-2026-93006/93007/93008/93009/93011/133730/149676, CVE-2026-4891, SAD DNS, DNSSEC/DHCPv6 memory bugs |
| procd | 2026-11-03~fb611687-r3 | 2026-12-14~e9c33ebe-r4 | GHSA-prm4-4v9v-r56r (High), GHSA-mj72-jhc6-x82j (Moderate) |
| dropbear | 2026.94-r3 | 2026.95-r2 | CVE-2026-146431 (ECDSA timing), authorized_keys perms, CVE-2019-6111/CVE-2026-35385 scp |
| odhcpd | 2026-11-28~bbba3f7c-r1 | 2026-12-06~2ff11d6b-r1 | GHSA-qpq7-cgh5-85q3 (High) |
| busybox | 1.38.0-r5 | 1.38.0-r6 (+ patches 001,010-017,101) | CVE-2026-88833 (udhcpc), tar/awk/nslookup fixes (openwrt commit 7685ee42) |
| ustream-ssl | 2026-03-01~99f1c0db-r1 | 2026-12-16~56be6cb4-r1 | GHSA-w2jm-pvcf-5gwp (Medium) |
| libiwinfo | 2026-05-26~66bdd1a0-r1 | 2026-12-16~fddb8642-r1 | GHSA-43f3-wqwg-9588 (Medium) |

Already fixed in the v12 tree and left untouched:

- uhttpd 2026.11.05~93b05e0b — GHSA-788h-w5m4-j5xv (Critical 9.8) + GHSA-p2hf-3hpj-hfpc + GHSA-8m22-f4hp-hpp4 + GHSA-3xm4-mpqv-q3wr
- rpcd 2026.10.28~469d7852 — GHSA-r2w2-q7cw-cfp2, GHSA-q5gr-86pq-vvwr
- libubox 2026.11.03~a396f38a — GHSA-r59q-rcp6-w5j2
- cgi-io 2026.07.21~31cb3c89 — GHSA-wvhq-qmwj-grj2
- musl 1.2.6 + `008-regex-avoid-int-overflow-in-regcomp.patch` — CVE-2026-107891
- uhttpd dependency: keep ImmortalWrt's `libustream-openssl` DEFAULT_VARIANT (upstream switched to mbedtls; unchanged here)
- Not installed in this image: hostapd/wpad, umdns, usteer, ead-client, ddns-scripts, luci-app-commands, adblock/banIP, pbr, travelmate, luci-app-uhttpd
