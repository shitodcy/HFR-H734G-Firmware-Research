# 11 — Phase 5: Antarmuka Hardware, Kontrol `/proc` & Utilitas Register SoC

Pemetaan antarmuka kernel/hardware pada **HFR H734G / H734GP (`RTL8954E` / `RTL8198C`, `Linux 3.10.90`)**. Seluruh driver perangkat tertanam langsung di kernel (tidak ada modul terpisah di `/lib/modules/`).

---

## 1. Kontrol LED, GPIO & Hardware Watchdog via `/proc`

| Path `/proc` | Direferensikan oleh | Fungsi / Penggunaan |
| :--- | :--- | :--- |
| `/proc/ltn_eth_led` | `/bin/webs`, `/bin/sysconf` | Kontrol LED Ethernet (`echo 1 > /proc/ltn_eth_led`) |
| `/proc/wlan0/led`, `/proc/wlan1/led` | `/etc/init.d/rcS`, `/bin/webs` | Kontrol LED Wi-Fi 2.4GHz & 5GHz (`0` / `1` / `2`) |
| `/proc/ctrl_led` | `/bin/voc_sensing_homehub.sh` | Kontrol indikator LED sistem |
| `/proc/gpio` | `/bin/sysconf`, `/bin/wscd` | Status & kontrol GPIO (tombol reset/WPS/LED) |
| `/proc/hw_watchdog_disable` | `/bin/hw_watchdog.sh` | Nonaktifkan/aktifkan hardware watchdog (`echo 1` / `0` berdasarkan `MMC_HW_WATCHDOG_DISABLED`) |

---

## 2. Kontrol Switch (`rtl865x`), Hardware NAT & Kernel Hooks

| Kelompok | Path `/proc` | Keterangan |
| :--- | :--- | :--- |
| **Switch RTL865x** | `/proc/rtl865x/mirrorPort`, `/proc/rtl865x/vlan`, `/proc/rtl865x/pvid`, `/proc/rtl865x/rateLimit`, `/proc/rtl865x/mmd`, `/proc/rtl865x/soft_aclChains`, `/proc/rtl_hw_qos_config` | Pengaturan mirror port, VLAN PVID, rate limit, akses PHY MMD (`/bin/mmd_cmdr` / `/bin/mmd_cmdw`), dan HW QoS |
| **Hardware Offload / NAT** | `/proc/hw_nat`, `/proc/sw_nat`, `/proc/fast_nat`, `/proc/fast_pppoe`, `/proc/fast_l2tp`, `/proc/fast_pptp`, `/proc/hwL3v6` | Status akselerasi hardware NAT IPv4 & IPv6 |
| **LTech Kernel Hooks** | `/proc/ltn_aliasBr`, `/proc/ltn_def_qos`, `/proc/ltn_dhcptocpu`, `/proc/ltn_enablevow`, `/proc/ltn_loopblock`, `/proc/ltn_map_role`, `/proc/ltn_option82`, `/proc/ltn_wanblock`, `/proc/ltn_stb_auth_enable` | Hook filter bridge, loop detection, Option 82, VoW, dan EasyMesh |
| **IGMP & Bridge** | `/proc/br_igmpsnoop`, `/proc/br_igmpDb`, `/proc/br_igmpProxy`, `/proc/br_igmpVersion`, `/proc/br_mCastFastFwd`, `/proc/br_wlanblock` | Pemantauan tabel snooping multicast & blokir antar-klien Wi-Fi |

---

## 3. Utilitas Akses Memori/Register & Mode Pabrik

Di `/bin/` tersedia script wrapper `iwpriv` dan binary low-level untuk inspeksi register/RF selama pengujian pabrik:

- **Pembacaan/Penulisan Memori & RF via `iwpriv wlan0`**:
  - `/bin/dw` (`iwpriv wlan0 read_mem dw,$1,1`), `/bin/ew`, `/bin/ib`, `/bin/idd`, `/bin/irf`, `/bin/ob`, `/bin/od`, `/bin/orf`, `/bin/ow`
- **Switch & PHY**:
  - `/bin/rtk_cmd`, `/bin/mmd_cmdr`, `/bin/mmd_cmdw`
- **Kalibrasi & Mass-Production (`/bin/mp.sh`, `/bin/mp_98c.sh`, `/bin/allhw.txt`)**:
  - `/bin/mp_98c.sh` mengaktifkan mode `mp_specific=1` pada `wlan0`/`wlan1`, bridge `eth0`+`eth1` ke `br0` (`192.168.1.6`), dan memuat parameter kalibrasi `/bin/set_rx_gain_from_flash.sh`.
  - `/bin/allhw.txt` berisi template contoh parameter `HW_*` (MAC, `HW_WLAN0_REG_DOMAIN`, `HW_WLAN0_RF_TYPE`, `HW_WLAN0_11N_XCAP`, dll.).

---

## 4. Perintah Eksplorasi Read-Only di Shell Router

```sh
cat /proc/hw_nat
cat /proc/rtl865x/vlan
cat /proc/rtl865x/pvid
cat /proc/gpio
cat /proc/br_igmpDb
/data/rtools find /proc/rtl865x
```
