# 07 — Phase 1: Pemetaan Layanan, Firewall & Endpoint Telemetri

Dokumentasi lengkap inventaris layanan, port, aturan `iptables`, serta endpoint eksternal bawaan pada **HFR H734G / H734GP (`RTL8954E`, fw `v1.0.18`)** berdasarkan ekstraksi rootfs dan dekompresi konfigurasi `COMPCS` (`0x56b280`) dari `full_nand_128mb.bin`.

---

## 1. Inventaris Daemon yang Dikelola `/bin/sysconf`

| Kategori | Daemon / Proses | Sumber Binary |
| :--- | :--- | :--- |
| **Jaringan & DHCP/IPv6** | `udhcpd`, `udhcpc`, `dhcp6c`, `rdnssd`, `dnsmasq`, `miniigd` | `/bin/`, `/sbin/` |
| **Wi-Fi & EasyMesh** | `hostapd`, `iwcontrol`, `wscd`, `map_controller`, `map_agent`, `map_checker` | `/bin/`, `/sbin/` |
| **Manajemen & Akses** | `webs` (HTTP `80` / WAN `8080`), `dropbear` (SSH `3022`), `telnetd` (Telnet `3023`), `snmpd` (`161`) | `/bin/`, `/sbin/` |
| **Telemetri & Carrier** | `udphpc` (UDP Hole Punching), `swms`, `trapurld`, `trapd`, `smonitord`, `timelycheck` | `/bin/`, `/sbin/` (`busybox` / standalone) |
| **Watchdog & Keamanan** | `portsentry`, `autoreset`, `arpcheckd`, `memcheckd`, `wire_restrict`, `syslogd`, `klogd`, `led_ctrl`, `reload` | `/bin/`, `/sbin/` |

---

## 2. Konfigurasi Firewall & Port dari `/bin/sysconf` & `COMPCS`

Hasil inspeksi aturan `iptables` di `/bin/sysconf` (`0x41cc78`–`0x41cf9c`) dan dekompresi `COMPCS` (`0x56b280`):

- **Chain `INPUT` dinamis**: `sysconf` membuat chain terpisah untuk setiap layanan (`WEB`, `TELNET`, `SNMP`, `SSH`, `PORTSENTRY`) dan menempelkannya dengan `iptables -A INPUT -j <CHAIN>`.
- **Port & Pengaturan Terbaca dari `COMPCS` (`0x56b280`)**:
  - `LAN IP`: `192.168.35.1` (`MIB 0x00aa`)
  - `HOST_NAME` (`0x00c5`): `H734GP`
  - `WEB_WAN_ACCESS_ENABLED` (`0x00c2`): `1`, `WEB_WAN_ACCESS_PORT` (`0x0100`): `8080`
  - `PING_WAN_ACCESS_ENABLED` (`0x00c3`): `1`
  - `NTP_ENABLED` (`0x0097`): `1`, `NTP_TIMEZONE` (`0x0099`): `'-8 4'`
  - `DDNS_ENABLED` (`0x00bb`): `0` (`host.dyndns.org`)
  - `SSH_PORT` (`0x3cf4`): `3022` (`0x0bce`)
  - `TELNETD_PORT` (`0x3b4d`): `3023` (`0x0bcf`)
- **Portsentry (`/etc/portsentry.conf` & `/etc/portsentry.ports`)**:
  - `ADVANCED_PORTS_TCP="1024"`, `ADVANCED_PORTS_UDP="1024"`, mengecualikan TCP `113,139` dan UDP `520,138,137,67`.

---

## 3. Endpoint Eksternal & Mekanisme Telemetri

| Komponen | Endpoint / Target | Mekanisme |
| :--- | :--- | :--- |
| **`/bin/flash` & `COMPCS`** | `syslogap.skbroadband.com:10614` | Remote Syslog via `syslogd -S -s 250 -l %d -L -R %s &` |
| **`/bin/flash` & `COMPCS`** | `time1.skbroadband.com`, `time2.skbroadband.com`, `kr.pool.ntp.org` | Sinkronisasi waktu NTP oleh `/bin/ntp.sh` (`ntpclient`) |
| **`/bin/mmc_webauth.sh`** | `http://172.16.0.9/kt`, `http://172.16.0.9/kt/logout` | Web auth / portal check |
| **`/bin/udphpc`** | `UHP_CONTROL_SERVER_IP/PORT`, `UHP_GATHER_SERVER_IP/PORT` | UDP Hole Punching & pelaporan status (`GET-REPORT-SVR-INFO`, `START-PORT-STATUS-REPORT`, `START-IGMP-JOIN-TABLE-REPORT`, `START-RESOURCE-REPORT`) |
| **`/bin/timelycheck`** | `SNMPTRAP_DESTINATION*` | Pengiriman periodik `snmptrap -v 2c -c ...` |
| **`/bin/dec_skbb`** | — | Dekripsi berkas operator berheader kunci `SK-BROADBAND-AP0` |

---

## 4. Perintah Verifikasi Live di Router

Untuk membandingkan konfigurasi aktif di RAM dengan snapshot `COMPCS` di atas:

```sh
ps
ss -tulnp
iptables -L INPUT -n -v
```
