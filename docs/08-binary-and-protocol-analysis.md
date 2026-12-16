# 08 — Phase 2: Analisis Binary & Protokol Vendor

Dokumentasi hasil inspeksi statis terhadap binary utama di rootfs **HFR H734G / H734GP (`RTL8954E`, MIPS32 Big-Endian)** beserta konfigurasi analisis di **Ghidra (`/opt/ghidra`)**.

---

## 1. Pengaturan Import Ghidra (`/opt/ghidra`)

Untuk membuka binary firmware di `/opt/ghidra` tanpa meleset offset alamat virtualnya:

- **Language / Processor**: `MIPS:BE:32:default` (`o32` ABI, `mips32r2`)
- **Executable Image Base**: `0x00400000` (berlaku untuk `/bin/webs`, `/bin/sysconf`, `/bin/dropbear`, `/bin/udphpc`, `/sbin/ltnp`)
- **Shared Libraries Utama**: `/lib/libapmib.so` (tabel MIB ID 68-byte per entri, 689+ entri) & `/lib/libap.so` (tabel CRC32 di `0xa010`).

---

## 2. Protokol Telemetri & Remote Control: `/bin/udphpc`

Binary `/bin/udphpc` mengimplementasikan client UDP Hole Punching yang berkomunikasi dengan **Control Server** dan **Gather Server** menggunakan format teks `KEY=VALUE` (`STATUS=`, `RESULT=`, `NEED_ACK=`, `RESP_SEQ=%lu`).

Daftar perintah protokol yang teridentifikasi di `/bin/udphpc`:

| Kelompok | Perintah | Fungsi |
| :--- | :--- | :--- |
| **Koneksi & Info** | `GET-REPORT-SVR-INFO`, `RESET` | Informasi server pelaporan & reset sesi |
| **Wi-Fi & SSID** | `GET-WIFI-STATUS`, `SET-WIFI-STATUS`, `GET-SSID-STATUS`, `SET-SSID-STATUS`, `GET-SSID-RATE` | Baca/atur status radio 2.4G/5G & SSID |
| **Port Ethernet** | `GET-PORT-STATUS`, `START-PORT-STATUS-REPORT`, `SEND-PORT-STATUS-REPORT`, `STOP-PORT-STATUS-REPORT` | Laporan periodik status port |
| **IGMP** | `GET-IGMP-JOIN-TABLE`, `START-IGMP-JOIN-TABLE-REPORT`, `SEND-IGMP-JOIN-TABLE-REPORT`, `STOP-IGMP-JOIN-TABLE-REPORT` | Pemantauan tabel multicast IGMP |
| **Resource & Traffic** | `GET-RESOURCE-STATUS`, `START-RESOURCE-REPORT`, `SEND-RESOURCE-REPORT`, `STOP-RESOURCE-REPORT`, `START-TRAFFIC-REPORT`, `SEND-TRAFFIC-REPORT`, `STOP-TRAFFIC-REPORT` | Pelaporan CPU/memori & traffic berkala |
| **EasyMesh & IOW** | `GET-EASYMESH-STATUS`, `SET-EASYMESH-STATUS`, `GET-IOW-STATUS`, `SET-IOW-STATUS`, `GET-IOW-MACADDR` | Kontrol status EasyMesh & IOW |

---

## 3. Utilitas Provisioning & Firmware Pabrikan

### A. `/sbin/ltnp` (LTech Provisioning Tool)
Binary CLI manajemen perangkat yang terhubung ke `libapmib.so` dan `/sbin/mpmupgrade`:
- `ltnp get model` / `psk_pw [2g|5g]` / `cpu` (membaca `/tmp/cpu_usage`)
- `ltnp set serial <serial_number>` / `confbackup` / `confrestore` (`flash confbackup` / `flash confrestore`)
- `ltnp set upgrade <urlip> <firm>` (mengunduh dan menjalankan `mpmupgrade /tmp/firmware.img /tmp/mpm.progress &`)
- `ltnp test eth link [0~4, 0:WAN]` / `eth ping <dip>`

### B. `/sbin/mpmupgrade`
Script shell pembungkus applet `mpm` (`BusyBox`):
- Menggunakan lock file `/tmp/mpm.lock` dan progress file `/tmp/mpm.progress`.
- Memanggil `mpm -i <firmware> -p <progress> [-g]`, lalu membalik exit status `mpm` (`1 -> 0`, `0 -> 1`) dan menulis `__MPMDONE__` saat selesai.

### C. `/bin/dec_skbb`
Utilitas dekripsi berkas konfigurasi/paket operator (`usage: dec_skbb input_file output_file`), mengandung string header/kunci `SK-BROADBAND-AP0` / `sk-broadband-ap0`.

---

## 4. Ringkasan Peta Fungsi Penting di `/bin/webs` & `/bin/dropbear`

| Binary | Alamat Virtual | Simbol / Peran |
| :--- | :--- | :--- |
| `/bin/webs` | `0x0040bc00`–`0x0040c0cc` | `websSecurityHandler` (verifikasi sesi cookie `LTECHSESSIONID` & daftar pembatasan URL) |
| `/bin/webs` | `0x00412220`–`0x0041225c` | Penentu role internal sesi HTTP (`admin` / `root`) |
| `/bin/webs` | `0x00489e78`–`0x0048a530` | `formLogin` & pengecekan password default `%02X%02X%02X_admin` (`0x00489df8`) |
| `/bin/webs` | `0x0048e9ac`–`0x0048eb18` | `formPasswordSetup` (simpan `MIB_USER_PASSWORD` `0xb7`) |
| `/bin/webs` | `0x004901dc`–`0x004905cc` | `formSmartReset` |
| `/bin/webs` | `0x00490958`–`0x00490d88` | `formHiddenPage` (`ltech@@$^.asp`) |
| `/bin/webs` | `0x00494b6c` / `0x00494cb8` | `formTelnet` / `formSsh` (`sysconf telnetd restart` / `sysconf sshd restart`) |
| `/bin/dropbear` | `0x0040ebbc` | Batas parser list algoritma hostkey (`sltiu $v0, $v0, 0x14` = 20 entri) |
| `/bin/dropbear` | `0x004207f0`–`0x0042097c` | `getpwnam` custom pembaca APMIB (`0x3cf5`/`0x3cf6`, di-patch ke `0xb6`/`0xb7`) |
| `/bin/dropbear` | `0x00421d70`–`0x00421ee8` | `svr_auth_password` (`strncmp` langsung terhadap `pw_passwd` dari APMIB) |
