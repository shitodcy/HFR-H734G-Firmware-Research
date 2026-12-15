# 02 — Dump 128 MB NAND Flash & Ekstraksi RootFS

## Dump Penuh 128 MB NAND via `<RealTek>` + TFTP GET

Bootloader `<RealTek>` menyediakan perintah `NANDR` untuk membaca NAND ke RAM (`0x81000000`), serta mendukung mekanisme TFTP GET dengan menyetel variabel internal TFTP bootloader melalui perintah `EW`:

1. **Baca 16 MB pertama (`0x00000000`) ke RAM dan siapkan TFTP GET:**

```text
<RealTek>NANDR 0 81000000 1000000 1
--> Y
<RealTek>LOADADDR 81000000
<RealTek>EW a0017f5c 0
<RealTek>EW a0017de4 0
<RealTek>EW a0017de8 1000000
<RealTek>EW a0017f54 1
```

2. **Unduh chunk 16 MB dari PC via `curl` (TFTP, ~43 detik per 16 MB):**

```bash
curl --tftp-no-options -o nand_00.bin tftp://192.168.1.6/dump.bin
```

3. **Otomatisasi 7 bagian sisanya (`nand_01.bin` s/d `nand_07.bin`):**
   Gunakan [`scripts/dump_tftp_all.py`](../scripts/dump_tftp_all.py) (pastikan `picocom` sudah ditutup agar tidak berebut `/dev/ttyUSB0`):

```bash
sudo pkill picocom
sudo python3 scripts/dump_tftp_all.py --port /dev/ttyUSB0 --baud 57600 --ip 192.168.1.6 --out-dir .
```

4. **Gabungkan seluruh 8 chunk menjadi dump penuh 128 MB (`134.217.728` byte):**

```bash
cat nand_00.bin nand_01.bin nand_02.bin nand_03.bin \
    nand_04.bin nand_05.bin nand_06.bin nand_07.bin > full_nand_128mb.bin
```

---

## Pemetaan & Ekstraksi Awal dengan `binwalk`

Hasil pemindaian `binwalk full_nand_128mb.bin`:

| Offset Hex | Deskripsi |
|---|---|
| `0x00002960` | Bootloader utama (`gzip`, 40 KB) |
| `0x00B02818` | **Bank 1 — Linux Kernel** (`LZMA`, 2,14 MB → 7,21 MB) |
| `0x01000000` | **Bank 1 — RootFS** (`SquashFS 4.0`, little-endian, `xz`, block `131072`, `5.115.030` byte, versi `1.0.18`) |
| `0x01F02818` | **Bank 2 — Linux Kernel** (`LZMA`, 2,14 MB → 7,21 MB) |
| `0x02400000` | **Bank 2 — RootFS** (`SquashFS 4.0`, little-endian, `xz`, block `131072`, `5.113.658` byte, versi `1.0.15`) |
| `0x079C2960` | Backup Bootloader (`gzip`, 40 KB) |

---

## Catatan Penting: Ekstraksi Penuh 773 Inode dengan `sudo unsquashfs`

Saat diekstrak dengan `binwalk -e` sebagai user non-root, seluruh file reguler, direktori, dan symlink berhasil diekstrak, **tetapi 60 device node di `/dev`** (`28` block device seperti `/dev/mtdblock0`–`11` & `/dev/sda*`, serta `32` char device seperti `/dev/console`, `/dev/null`, `/dev/ttyS0`, `/dev/mtd0`–`9`) terlewati karena `mknod` membutuhkan hak akses `root`.

Untuk keperluan **repack firmware**, ekstraksi ulang dilakukan dengan `sudo unsquashfs` langsung dari slice SquashFS asli:

```bash
dd if=full_nand_128mb.bin of=sqfs_bank1.bin bs=1 skip=$((0x1000000)) count=5115030
sudo unsquashfs -d squashfs-root sqfs_bank1.bin
```

Hasil verifikasi inode (`773 / 773` utuh dengan kepemilikan `root:root`):

| Tipe Inode | Jumlah |
|---|---:|
| File reguler | 539 |
| Direktori | 40 |
| Symlink | 134 |
| Block device node (`/dev/mtdblock*`, `/dev/sda*`) | 28 |
| Character device node (`/dev/console`, `/dev/null`, `/dev/ttyS0`, `/dev/mtd*`) | 32 |
| **Total** | **773** |
