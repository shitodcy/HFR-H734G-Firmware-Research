# 10 — Phase 4: Emulasi User-Space Binary Router via QEMU (`qemu-mips-static`)

Untuk menguji binary bawaan router dan binary cross-compile secara cepat di PC Linux (`x86_64`) tanpa risiko mem-brick perangkat fisik, gunakan `/usr/bin/qemu-mips-static` dengan flag `-L` menunjuk ke `squashfs-root` agar dynamic linker `/lib/ld-uClibc.so.0` dan shared library (`libapmib.so`, `libap.so`, `libc.so.0`) terbaca otomatis.

---

## 1. Menjalankan Binary Router di Host x86_64

```bash
export ROOTFS=/home/azunya/Downloads/extracted/full_nand_128mb.bin.extracted/1000000/squashfs-root

# Cek daftar applet lengkap BusyBox v1.14.1
qemu-mips-static -L "$ROOTFS" "$ROOTFS/bin/busybox"

# Cek parser MPM ("2060")
qemu-mips-static -L "$ROOTFS" "$ROOTFS/bin/busybox" mpm

# Cek opsi Dropbear, OpenSSL, iptables, dan flash
qemu-mips-static -L "$ROOTFS" "$ROOTFS/bin/dropbear" -h
qemu-mips-static -L "$ROOTFS" "$ROOTFS/bin/openssl" version
qemu-mips-static -L "$ROOTFS" "$ROOTFS/bin/iptables" -V
qemu-mips-static -L "$ROOTFS" "$ROOTFS/bin/flash"
```

---

## 2. Output Verifikasi Emulasi yang Diamati

- **`busybox`**: `BusyBox v1.14.1 (2022-04-28 10:58:15 KST)` menampilkan 91 nama applet (`arp`, `arpcheckd`, `ash`, `autoreset`, `cryptpw`, `dummysh`, `led_ctrl`, `lkurld`, `memcheckd`, `memtestd`, `mpm`, `nathash`, `newiptrap`, `regctrl`, `replenc`, `sclconfig`, `setacl`, `smonitord`, `swms`, `trapd`, `trapurld`, `vlanconfig`, `wire_restrict`, `wlan_poll`, dll.).
- **`busybox mpm`**: menampilkan usage `mpm [-vdh] <-i FILE> [-p FILE]` (`Current Firmware is on [0]`).
- **`dropbear -h`**: `Dropbear server v2014.63`.
- **`openssl version`**: `OpenSSL 0.9.8y 5 Feb 2013` *(juga tersedia `/bin/openssl-1.0.2`)*.
- **`iptables -V`**: `iptables v1.4.4`.
- **`dec_skbb`**: `usage : .../dec_skbb input_file output_file`.

### Batasan Binary yang Membutuhkan NVRAM / MTD (`apmib_init`)
Saat menjalankan binary yang langsung memanggil `apmib_init()` tanpa mocking `/dev/mtdblock*` (contoh: `/sbin/ltnp`), QEMU menampilkan:

```text
apmib_hwconf():Read hw setting header failed! offset = 0x0
Invalid hw setting signature [sig=  ]!
```

Untuk menganalisis binary jenis ini secara penuh, kombinasi static disassembly (Ghidra) atau `LD_PRELOAD` stub pada `apmib_init`/`apmib_get` diperlukan jika ingin mengemulasi alur web/CLI secara utuh di luar perangkat.
