# 09 — Phase 3: Cross-Compile Paket & Utilitas Diagnostik Statis (`MIPS32 BE`)

Karena rootfs router memakai `BusyBox v1.14.1` (hanya 90 applet, tanpa `bash`, `id`, `whoami`, `chmod`, `df`, `find`, `strings`, `hexdump`, atau `scp`) dan `uClibc 0.9.33`, kita mengompilasi tool tambahan secara **statis tanpa ketergantungan library (`-nostdlib`)** menggunakan `clang` + `ld.lld` pada host Linux x86_64.

---

## 1. Paket yang Dikompilasi

| Binary | Lokasi Host | Ukuran | SHA-256 | Fungsi |
| :--- | :--- | :---: | :--- | :--- |
| **`neofetch`** | `/home/azunya/Downloads/neofetch` | `8.2 KB` | `61b547e085e572013bf3245636f2239643b4a2e3888028c1d4f9a66c96700899` | Menampilkan info sistem H734GP (`uname`, `/etc/firmware_*`, `/proc/cpuinfo`, `/proc/meminfo`, `/proc/uptime`, `/proc/loadavg`, `/proc/net/dev`) |
| **`rtools`** | `/home/azunya/Downloads/rtools` | `7.5 KB` | `20923f96738ecc29b6840f296d14263719406f558102ece68d4ed979636c002d` | Multi-call toolkit (`id`, `whoami`, `chmod`, `df`, `find`, `strings`, `hexdump`) berbasis syscall langsung MIPS o32 |

*(Keduanya terpisah dari image `H734G_v1.0.18_full_unlocked.bin` dan dirancang untuk disimpan di partisi writable `/data` (`mtd11`, 12 MB).)*

---

## 2. Konfigurasi Compiler Target `RTL8954E` (`mips32r2` BE)

```bash
clang --target=mips-unknown-linux-gnu -march=mips32r2 -mabi=32 -EB -msoft-float \
    -Os -ffreestanding -fno-pic -mno-abicalls -fno-stack-protector -mno-gpopt \
    -c crt0.S -o crt0.o

clang --target=mips-unknown-linux-gnu -march=mips32r2 -mabi=32 -EB -msoft-float \
    -Os -ffreestanding -fno-pic -mno-abicalls -fno-stack-protector -mno-gpopt \
    -c rtools.c -o rtools.o

ld.lld -m elf32btsmip -static -nostdlib --strip-all -e __start_entry \
    crt0.o rtools.o -o rtools
```

> **Catatan Startup `$gp`:** Pada binary `-nostdlib` MIPS, entry point (`__start_entry`) wajib menginisialisasi register `$gp` (`lui $gp, %hi(_gp); addiu $gp, $gp, %lo(_gp)`) sebelum memanggil fungsi C, dan menyelaraskan `$sp` ke kelipatan 8 byte.

---

## 3. Cara Deploy ke `/data` Tanpa `chmod` / `scp`

Salin permission eksekusi `0775` dari `/bin/passwd.sh` terlebih dahulu lalu timpa isinya via redirect SSH:

```bash
# Deploy neofetch
ssh -o HostKeyAlgorithms=ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa -p 3022 admin@192.168.35.1 \
    'cp /bin/passwd.sh /data/neofetch && cat > /data/neofetch' < /home/azunya/Downloads/neofetch

# Deploy rtools
ssh -o HostKeyAlgorithms=ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa -p 3022 admin@192.168.35.1 \
    'cp /bin/passwd.sh /data/rtools && cat > /data/rtools' < /home/azunya/Downloads/rtools
```

Penggunaan di router:
```sh
/data/neofetch
/data/rtools df
/data/rtools id
/data/rtools find /proc/wlan0
/data/rtools hexdump /etc/firmware_model
```
