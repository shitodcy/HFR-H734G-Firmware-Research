# 03 — Analisa Arsitektur Firmware, Bootloader & Format MPM

## Peta Partisi MTD (dari Kernel `B02818`)

Dari tabel partisi `rtk_nand` pada kernel (`0x5c1aa0`–`0x5c1bd0`), router ini memakai skema **dual-bank**:

| MTD | Nama | Offset Flash | Ukuran |
|---|---|---:|---:|
| `mtd0`–`mtd2` | `boot+hwset`, `curset`, `subset` | `0x00000000` – `0x00B00000` | 11 MB |
| `mtd3` | `linux(bank1)` | `0x00B00000` | 5 MB (`0x00500000`) |
| `mtd4` | `root fs(bank1)` | `0x01000000` | 15 MB (`0x00F00000`) |
| `mtd5` | `linux(bank2)` | `0x01F00000` | 5 MB (`0x00500000`) |
| `mtd6` | `root fs(bank2)` | `0x02400000` | 15 MB (`0x00F00000`) |
| `mtd7` | `flash log` | `0x03300000` | 5 MB |
| `mtd8` | `crash dump` | `0x03800000` | 5 MB |
| `mtd9` | `firmware_info` (penanda bank aktif) | `0x03D00000` | 1 MB |
| `mtd10` | `flash dump log` | `0x03E00000` | 6 MB |
| `mtd11` | `data` | `0x04400000` | 12 MB |

---

## Mekanisme Validasi Bootloader (`2960/decompressed.bin`)

Bootloader memuat pada base `0xa0000000` dan melakukan pengecekan ketat sebelum mem-boot bank aktif (`0x03D00000` berisi `'1'` atau `'2'`):

1. **Verifikasi Kernel (`0xa000fbcc`):**
   - Memeriksa magic 4-byte `cr6c` pada awal partisi kernel (`0x00B00000` / `0x01F00000`).
   - Membaca panjang payload di offset `0x0c` (`0x20e804` byte untuk `v1.0.18`), lalu menjumlahkan seluruh word 16-bit big-endian dan mensyaratkan hasil `sum16_be == 0x0000`.
2. **Verifikasi RootFS (`0xa000fa54`–`0xa000fb98`):**
   - Memeriksa magic `hsqs` (atau `sqsh`) di awal partisi rootfs (`0x01000000` / `0x02400000`).
   - **Penting:** Bootloader membaca word 32-bit big-endian pada **offset `0x08` superblock SquashFS** (yang pada SquashFS standar adalah `mkfs_time`) sebagai panjang data, lalu menghitung:
     ```text
     check_len = *(uint32_be *)(superblock + 8) + 0x282
     ```
   - Bootloader menjumlahkan seluruh word 16-bit big-endian sepanjang `check_len` byte dan mensyaratkan `sum16_be == 0x0000`.
   - Jika `superblock[8:12]` masih berisi timestamp standar `mksquashfs`, verifikasi rootfs akan gagal (`rootfs checksum error`) dan bootloader otomatis **fallback ke bank satunya** sambil mengembalikan flag di `mtd9` (`0x03D00000`).

---

## Format Image Web UI Upgrade — MPM (`"2060"`)

Saat mengunggah firmware di `upload.asp` (`/goform/formUpload`), `/bin/webs` menyimpan file ke `/tmp/firmware.img` lalu menjalankan `/sbin/mpmupgrade`, yang memanggil applet **`mpm`** di `/bin/busybox` (`0x441594`–`0x4423a8`):

- Jika file diawali `"Salted__"`, `mpm` mendekripsinya terlebih dahulu menggunakan `/bin/openssl aes-128-cbc`. Jika **tidak** diawali `"Salted__"`, `mpm` langsung menerima header MPM `"2060"` tanpa enkripsi.
- **Struktur Header MPM (128 byte / `0x80` byte, Big-Endian):**

| Offset | Ukuran | Keterangan |
|---|---:|---|
| `0x00` | 4 | Magic `"2060"` (`0x32303630`) |
| `0x08` | 4 | **Header CRC32** (dihitung saat field ini `0`) |
| `0x0c` | 4 | **Data Size** (`len(kernel) + len(rootfs)`) |
| `0x10` | 4 | **Data CRC32** (seluruh payload setelah offset `0x80`) |
| `0x1c` | 4 | Flags (bit 0 = skip model check, bit 1 = skip customer check) |
| `0x20` | 4 | Versi firmware (`0x01001200` = `1.0.18`) |
| `0x24` | 4 | Model ID (`0xffff`) + Customer ID (`0xffff`) |
| `0x28` | 4 | **Offset RootFS** di dalam file `.bin` (`0x80 + len(kernel)`) |
| `0x2c` | 4 | **Ukuran RootFS** (`len(rootfs)`) |

- **Urutan Payload Wajib:** **`[KERNEL] + [ROOTFS]`**
  - `mpm` menulis `0x80 .. data_size - hdr[0x2c]` ke partisi **Kernel** bank cadangan (`/dev/mtdblock3` atau `/dev/mtdblock5`).
  - `mpm` menulis `hdr[0x28] .. hdr[0x28] + hdr[0x2c]` ke partisi **RootFS** bank cadangan (`/dev/mtdblock4` atau `/dev/mtdblock6`).
  - Setelah verifikasi CRC baca-balik dari MTD berhasil, `mpm` memperbarui `mtd9` (`/dev/mtdblock9`) untuk beralih bank saat reboot.
- **Algoritma CRC32 (`libap.so` `ap_crc32_accumulate` di `0x6230`):**
  Menggunakan tabel IEEE 802.3 (`0xedb88320`) dengan initial value `0` dan tanpa final XOR (`zlib.crc32(data, 0xffffffff) ^ 0xffffffff`).

---

## Sistem Pengaturan Bahasa (`getLang` di `/bin/webs`)

- Halaman `/web/select_language.asp` dan handler `/goform/formSelect_Language` (`0x48e824`) sudah tersedia di firmware asli, menggunakan MIB `MIB_WEB_LANGUAGE` (`0x3b1b`):
  - `0` (`kor`) → Bahasa Korea (UTF-8 di `.rodata` dikonversi via `iconv` ke `EUC-KR`).
  - `1` (`eng`) → Bahasa Inggris (ASCII langsung).
- File `/web/json/langs.json` (982 baris) ada di filesystem tetapi **tidak dibaca saat runtime**; seluruh kamus sudah di-compile ke dalam fungsi `getLang` (`0x436720`–`0x471f98`) di `/bin/webs`.
- Menu `select_language.asp` hanya disembunyikan karena tidak ditautkan pada sidebar `menu_advanced_setting.asp`.
