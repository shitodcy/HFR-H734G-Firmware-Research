# 01 — Hardware Teardown & Akses UART

## Inspeksi PCB

Router ini menggunakan board **HFR, Inc. H734G Ver 1.2** (`CCTECH CM-1 94V-0`) dengan dua modul radio Wi-Fi (2.4 GHz & 5 GHz), SoC utama di bawah heatsink hitam, serta chip NAND Flash TSOP-48 di sisi kanan.

| PCB Atas | PCB Bawah |
|---|---|
| ![PCB Top](../images/hardware/pcb-top.jpg) | ![PCB Bottom](../images/hardware/pcb-bottom.jpg) |

### Komponen Utama

| SoC Realtek RTL8954E & Header `JUART0` | NAND Flash Spansion S34ML01G200TFI00 |
|---|---|
| ![RTL8954E and JUART0](../images/hardware/soc-rtl8954e-juart0.jpg) | ![Spansion NAND Flash](../images/hardware/nand-s34ml01g200tfi00.jpg) |

- **SoC:** Realtek **RTL8954E** (`K9M01P1 GK40 TAIWAN`), arsitektur MIPS32 rel2 Big-Endian.
- **NAND Flash:** Spansion **S34ML01G200TFI00** — 1 Gbit (**128 MB**) SLC NAND Flash.
- **Header UART:** Konektor putih 4-pin berlabel **`JUART0`** di sebelah SoC.

---

## Identifikasi Pin `JUART0` dengan Multimeter

Untuk memastikan urutan pin `GND`, `VCC`, `TX`, dan `RX` sebelum menyambungkan USB-to-TTL, pengukuran dilakukan menggunakan multimeter digital **DT-830B**:

![Pinout JUART0 Teranotasi](../images/hardware/juart0-pinout-annotated.png)

| Pin (Kiri → Kanan) | Warna | Sinyal | Koneksi ke USB-to-TTL | Keterangan |
| :---: | :---: | :---: | :--- | :--- |
| **Pin 1** | Hitam | **`GND`** | Sambungkan ke **`GND`** | Terverifikasi `~0 Ω` ke ground PCB / port USB |
| **Pin 2** | Biru | **`TX`** | Sambungkan ke **`RX`** | Mengeluarkan log boot di `57600 8N1` |
| **Pin 3** | Kuning | **`RX`** | Sambungkan ke **`TX`** | Menerima tombol `ESC` untuk masuk `<RealTek>` |
| **Pin 4** | Merah | **`VCC (3.3V)`** | **JANGAN DISAMBUNGKAN** | Router memakai adaptor daya sendiri |

1. **Mencari `GND` (Router mati):** Selektor diarahkan ke `Ω 200`, probe hitam ditempelkan ke logam port USB/ground plane, lalu probe merah disentuhkan ke tiap pin `JUART0` hingga terbaca mendekati `0.0 Ω`.
2. **Mencari `VCC`, `TX`, `RX` (Router menyala):** Selektor diarahkan ke `DCV 20`, probe hitam tetap di `GND`. Pin `3.3V` konstan adalah `VCC` *(jangan disambungkan ke USB-to-TTL)*, pin yang berfluktuasi saat boot adalah `TX`.
3. **Koneksi USB-to-TTL:** Hanya hubungkan **3 jalur** (`Router TX → Adapter RX`, `Router RX → Adapter TX`, `GND → GND`).

---

## Penemuan Baudrate & Akses Bootloader `<RealTek>`

- Percobaan awal di `921600` tidak menampilkan output.
- Pada `115200` muncul pola karakter acak (`` ` ``, `f`, `x`, `~` — ciri khas *2× oversampling*).
- Mengubah baudrate ke **`57600`** (`115200 ÷ 2`) langsung menampilkan log boot bersih (`Welcome to H734GP`):

```bash
sudo picocom -b 57600 /dev/ttyUSB0
```

- Menekan tombol **ESC** saat awal boot menghentikan proses boot Linux dan masuk ke command mode bootloader **`<RealTek>`**, yang menyediakan perintah `NANDR`, `LOADADDR`, `DW`, `EW`, dan TFTP server/client bawaan.
