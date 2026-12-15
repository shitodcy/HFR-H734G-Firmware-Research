# 05 — Fitur & Halaman Tersembunyi Lainnya

Selain `select_language.asp`, analisa terhadap direktori `/web/`, `/etc/profile`, `/bin/`, dan biner `/bin/webs` menemukan sejumlah halaman, menu, dan utilitas tersembunyi lainnya:

## 1. Halaman Rahasia & Diagnosa (Tidak Ada di Menu Navigasi)

- **`/ltech@@$^.asp`** *(tanpa redirect guard `home.asp`, namun dibatasi kontrol akses level user)*:
  Menampilkan versi & tanggal firmware **Bank 1 & Bank 2**, versi & tanggal **Bootloader**, penggunaan **CPU per-core**, pengaturan **WAN MAC Address**, **SYN PASS IP**, **Access List** (`IP/Mask`, `TCP/UDP`, `Port`), serta bagian ter-comment untuk **Serial Number**.
  Saat diakses tanpa hak akses yang sesuai, web server mengembalikan `Access Error: Forbidden`.

- **`/dumplog.asp`** & **`/dumplog_all.asp`** *(tanpa guard `home.asp`)*:
  Menampilkan dan mengunduh **Dump Log Messages** dari flash (`dumpLogList()`).
- **`/diagnosis.asp`** & **`/diagnosis_logframe.asp`**:
  Alat diagnosa jaringan (**Ping Test** & **DNS Lookup** via `/goform/formDiag`).
- **`/saveconf.asp`**:
  Menu **Backup / Restore konfigurasi** ke file (`/goform/formSaveConfig`) dan factory reset.
- **`/webs_port.asp`** & **`/webs_acl.asp`**:
  Pengaturan port layanan Web UI (`/goform/formWebsport`) dan ACL akses non-manager (`/goform/formLoginACL`).
- **`/ntp.asp`** & **`/rfshutoff.asp`**:
  Pengaturan NTP/Timezone terpisah (`/goform/formNtp`) dan **RF Shutoff** terjadwal (`/goform/formRfShutOff`).

---

## 2. Fitur Jaringan & Carrier Profile yang Disembunyikan / Di-comment

- **`/lg_oui.asp`** *(di-comment di `menu_advanced_setting.asp` baris 122 & 142–146)*:
  Daftar MAC OUI khusus untuk fitur handover (`LG OUI`).
- **Halaman tak tertaut lainnya:**
  - `/ddns.asp` (`DDNS`), `/dhcp_relay.asp` (`DHCP Relay`), `/alg.asp` (`Irregular FTP`).
  - `/anyway.asp` (konfigurasi SSID `"anyway"`), `/autoupconf.asp` (auto-download konfigurasi).
  - Halaman QoS/Filter & Wi-Fi warisan SDK: `/ip_qos.asp`, `/1pmark.asp`, `/1pqos.asp`, `/aclqos.asp`, `/dscpmark.asp`, `/dscpqos.asp`, `/ipfilter.asp`, `/portfilter.asp`, `/wlbandmode.asp`, `/wladvanced.asp`, `/wlbasic.asp`.

---

## 3. Menu Khusus `admin` (Tersembunyi di Akun `user` Biasa)

Di `menu_advanced_setting.asp`, item dengan `class="admin"` disembunyikan lewat jQuery jika login bukan sebagai `admin`:
- **Akses Shell & Remote:** `telnetd.asp` (Telnet), `sshd.asp` (SSH), `snmp.asp` (SNMP), `autoupgrade.asp` (Remote Server/LDAP), `uhp.asp` (Hole Punching).
- **Fitur Jaringan Lanjutan:** `easymesh.asp` (EasyMesh), `vlan.asp` (VLAN), `qos.asp` / `qosclassify.asp` / `qosremark.asp`, `stormctrl.asp`, `port_restrict.asp`, `wlredirection.asp`, `wl0_wmm.asp` / `wl1_wmm.asp`.
- **Khusus `admin_wan`** *(hanya tampil pada `user` jika port URL mengandung `808`)*: `igmp.asp` dan `netstat_ss.asp`.

---

## 4. Utilitas & Sisa Sistem di RootFS

- **Alias developer `wdbg` di `/etc/profile`:** menyalin `/web/` ke `/var/tmp/web/` dan menjalankan web server debug pada port `8899`.
- **Handler `goform` tanpa halaman `.asp`:** terdaftar di `/bin/webs` antara lain `formSysCmd`, `formDualFirmware`, `formRoute`, `formSchedule`, `formWizard`, dan `formPocketWizard`.
- **Script pabrik & operator di `/bin/`:** `mp.sh`, `mp_98c.sh` (factory mass-production/RF test), serta script operator Korea (`kt_aging.sh`, `kt_test_mode.sh`, `KT_B_5_1.sh`, `voc_sensing_homehub.sh`).
