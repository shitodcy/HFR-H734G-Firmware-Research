# 06 — Full Unlock & Single-Account Root Shell (`v1.0.18-full-unlocked`)

Dokumen ini mencatat modifikasi lengkap pada **`H734G_v1.0.18_full_unlocked.bin`** untuk membuka seluruh menu, halaman, dan opsi konfigurasi Web UI yang disembunyikan pabrikan sekaligus menyatukan akses **Web UI, SSH, Telnet, dan konsol serial UART** di bawah **1 username (`admin`) & 1 password**.

| Properti | Nilai |
| :--- | :--- |
| **File Output** | `H734G_v1.0.18_full_unlocked.bin` |
| **Ukuran** | `7,285,082` bytes (`6.95 MB`) |
| **SHA-256** | `03f204e0ac0579eafda353ede24ec62f2dfa329f735d5d4797895950aa961392` |
| **Header CRC32 (`2060`)** | `0x82ab90d2` |
| **Data CRC32 (`2060`)** | `0xa44af2c5` |
| **SquashFS RootFS** | `5,128,322` bytes (`773` inode lengkap termasuk `60` node `/dev`, `sum16 = 0x0000`) |

---

## 1. Apa Saja yang Berhasil Di-Unlock

### A. Menu `admin` & `admin_wan` + Pembatasan Backend `/bin/webs`
Sebelumnya menu berikut disembunyikan oleh jQuery (`class="admin"` / `class="admin_wan"`) dan diblokir di server `/bin/webs` (`403 Access Denied\nProhibited User` atau `Prohibited with LAN Access` pada port `80`):

- **WiFi [5GHz] & [2.4GHz]**: `WMM Config` (`wl1_wmm.asp`, `wl0_wmm.asp`)
- **Traffic Management**: `QoS Config` (`qos.asp`), `IPv4 QoS Policy Config` (`qosclassify.asp`), `QoS Remark Config` (`qosremark.asp`)
- **Special Features**: `MAC Address Restriction Config` (`port_restrict.asp`), `Storm Control Config` (`stormctrl.asp`), `IGMP Config` (`igmp.asp`), `VLAN Config` (`vlan.asp`), `NETSTAT Info` (`netstat_ss.asp`), `EasyMesh` (`easymesh.asp`), `Wireless Web Redirection` (`wlredirection.asp`)
- **System Management**: `SNMP Config` (`snmp.asp`), `Remote Server Management Config` (`autoupgrade.asp`), `Hole Punching Config` (`uhp.asp`), `Telnet Config` (`telnetd.asp`), `SSH Config` (`sshd.asp`)
- **URL Backend Lainnya di `websSecurityHandler`**: `/ltech@@$^.asp`, `/rfshutoff.asp`, `/webs_port.asp`, `/webs_acl.asp`, `/ntp.asp`, `/menu_management.asp`, `/menu_wireless.asp`, `/menu_firewall.asp`, `/menu_network.asp`, `/menu_qos.asp`, `/code.asp`.

### B. Halaman Tersembunyi & Terkomentari yang Ditambahkan ke Sidebar Menu
Ditambahkan ke `menu_advanced_setting.asp` dan `menu_advanced_setting_default.asp`:

| Kategori Menu | Menu yang Ditampilkan | File `.asp` |
| :--- | :--- | :--- |
| **Network Management** | `DHCP Relay`, `DDNS Config` | `dhcp_relay.asp`, `ddns.asp` |
| **WiFi [5GHz]** | `LG OUI` *(uncommented)*, `Security [5GHz]`, `Band Mode`, `WiFi Advanced` | `lg_oui.asp`, `wlsecurity5g.asp`, `wlbandmode.asp`, `wladvanced.asp` |
| **WiFi [2.4GHz]** | `LG OUI` *(uncommented)*, `WiFi Basic (Legacy)`, `Security [2.4GHz]`, `Security (All)`, `Site Survey (Legacy)` | `lg_oui.asp`, `wlbasic.asp`, `wlsecurity2g.asp`, `wlsecurity_all.asp`, `wlsurvey.asp` |
| **NAT / Router** | `ALG / FTP` | `alg.asp` |
| **Security Features** | `IP Filtering`, `Port Filtering` | `ipfilter.asp`, `portfilter.asp` |
| **Traffic Management** | `IP QoS`, `ACL QoS`, `802.1p QoS`, `802.1p Marking`, `DSCP QoS`, `DSCP Marking` | `ip_qos.asp`, `aclqos.asp`, `1pqos.asp`, `1pmark.asp`, `dscpqos.asp`, `dscpmark.asp` |
| **Special Features** | `Anyway Config`, `IGMP Setup (Popup)`, `KT STA Info` | `anyway.asp`, `igmppopup.asp`, `sta_info_kt.asp` |
| **System Management** | `Language Setup`, `Backup / Restore`, `NTP Config`, `Web Server Port`, `Web Access ACL`, `Ping / DNS Diagnosis`, `Dump Log`, `RF Shutoff`, `Auto Upgrade (Legacy)`, `Auto Upgrade Conf`, `Factory / Hidden Config` | `select_language.asp`, `saveconf.asp`, `ntp.asp`, `webs_port.asp`, `webs_acl.asp`, `diagnosis.asp`, `dumplog.asp`, `rfshutoff.asp`, `autoup.asp`, `autoupconf.asp`, `ltech@@$^.asp` |

### C. Panel & Opsi Tersembunyi di Dalam Halaman Konfigurasi (`.asp`)
- **`tcpiplan.asp`**: membuka `#admin_only`, `#option_82`, dan kontrol `dhcpd_opt225_enabled`.
- **`tcpipwan.asp`**: membuka `#admin_only`.
- **`wlbasic2g.asp` & `wlbasic5g.asp`**: membuka bagian lanjutan `#admin` dan `#admin2`.
- **`wlmultipleap2g.asp` & `wlmultipleap5g.asp`**: membuka tabel penuh (`#root`, kolom `rate`, `wmm`, `access`, `rssi`) serta kontrol VAP 2 (`vow_tr`).
- **`wl1_handover.asp`**: membuka `#rssi_new_threshold`, `#rssi_threshold`, `#ho_add`, `#ho_list`, dan `check_auth()`.
- **`easymesh.asp`**, **`vow.asp`**, **`autoreset.asp`**, **`smartreset.asp`**: membuka bagian `#exclude_user`, `#admin`/`#admin_tb`/`#admin_tb2`, `#sr_period`, `#sr_time`, dan `#sr_data`.
- **`top_menu.asp`**: menyamakan deteksi sesi `MIB_USER_NAME` dengan `"admin"`.

---

## 2. Patch Binary & Sistem (1 Akun Tunggal untuk Semua Akses)

### A. Patch Binary `/bin/webs` (MIPS32 BE, base `0x400000`)
| Virtual Addr | File Offset | Instruksi Asli | Instruksi Patch | Fungsi |
| :--- | :--- | :--- | :--- | :--- |
| `0x0040bdd0` | `0x00bdd0` | `beqz $v0, 0x40c0b4` (`0x104000b8`) | `b 0x40c0b4` (`0x100000b8`) | `websSecurityHandler`: setelah sesi `LTECHSESSIONID` valid, izinkan seluruh 25 URL admin/hidden & `igmp.asp`/`netstat_ss.asp` di port `80` |
| `0x0041223c` | `0x01223c` | `beqz $v0, 0x41224c` (`0x10400003`) | `b 0x41224c` (`0x10000003`) | Set role sesi request HTTP internal (`wp+0xd4`) menjadi `"admin"` |
| `0x004903dc` | `0x0903dc` | `bnez $v0, 0x490594` (`0x1440006d`) | `nop` (`0x00000000`) | `formSmartReset`: izinkan simpan jadwal smart reset dari akun tunggal |

### B. Patch Binary `/bin/dropbear` (`dropbear_2014.63` custom MMCTech)
Analisis `dropbear` menunjukkan fungsi `getpwnam` kustom (`0x004207f0`) mengabaikan `/etc/passwd` dan membaca MIB `SSH_NAME` (`0x3cf5`) + `SSH_PASSWORD` (`0x3cf6`) dari APMIB. Dilakukan 2 patch agar SSH otomatis memakai akun tunggal Web UI:

| Virtual Addr | File Offset | Instruksi Asli | Instruksi Patch | Fungsi |
| :--- | :--- | :--- | :--- | :--- |
| `0x00420844` | `0x020844` | `addiu $a0, $zero, 0x3cf5` (`0x24043cf5`) | `addiu $a0, $zero, 0xb6` (`0x240400b6`) | Baca `USER_NAME` (`admin`) |
| `0x00420858` | `0x020858` | `addiu $a0, $zero, 0x3cf6` (`0x24043cf6`) | `addiu $a0, $zero, 0xb7` (`0x240400b7`) | Baca `USER_PASSWORD` (password Web UI aktif) |

### C. Sinkronisasi Telnet, UART, & `/etc/passwd`
- **`/bin/passwd.sh`**: membaca `USER_NAME` dan `USER_PASSWORD` langsung dari APMIB (`flash get`) menggunakan POSIX parameter expansion aman, membuat akun UID `0` (`/bin/sh`), dan mengunci login password `root` (`root:!:...`) bila `USER_NAME != root`.
- **`/bin/telnetd.sh`**: memanggil `/bin/passwd.sh` saat `start()` sebelum menjalankan `telnetd`.
- **`/etc/inittab`**: mengganti `ttyS0::sysinit:/bin/dummysh` menjadi `ttyS0::askfirst:/bin/login` agar UART (`57600 8N1`) masuk ke shell `/bin/sh` memakai login akun tunggal yang sama.

> **Catatan Password Per-Device:** Password default `MIB_USER_PASSWORD` dibentuk dinamis oleh firmware dari 3 byte terakhir MAC masing-masing perangkat dengan format `%02X%02X%02X_admin` (misal `05B17C_admin`). Jika router sudah memiliki password Web UI yang disimpan sebelum upgrade, password tersebut tetap dipertahankan karena partisi konfigurasi NVRAM tidak tertimpa saat flash `.bin`.

---

## 3. Port Bawaan & Catatan Koneksi SSH / Telnet / UART

Di APMIB bawaan H734GP, field port di `sshd.asp` dan `telnetd.asp` di-comment oleh pabrikan dan menggunakan port non-standar:
- **SSH (`dropbear`)**: port **`3022`** (`SSH_PORT` / `0x3cf4 = 0x0bce`)
- **Telnet (`telnetd`)**: port **`3023`** (`TELNETD_PORT` / `0x3b4d = 0x0bcf`)
- **Serial UART (`JUART0`)**: **`57600 8N1`**

### Catatan Kompatibilitas OpenSSH Modern (`dropbear_2014.63`)
`dropbear_2014.63` pada router menawarkan `ssh-rsa,ssh-dss` dan hanya mem-parsing **20 algoritma pertama** (`0x14` pada `0x0040ebbc`) dalam daftar `HostKeyAlgorithms` klien. Gunakan `=` (bukan `+`) agar `ssh-rsa` berada di urutan pertama:

```bash
ssh -o HostKeyAlgorithms=ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa -p 3022 admin@192.168.35.1
```

Telnet & UART:
```bash
telnet 192.168.35.1 3023
sudo picocom -b 57600 /dev/ttyUSB0
```
