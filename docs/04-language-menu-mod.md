# 04 — Modifikasi Menu Language Setup & Flash via Web UI

## Kondisi Awal Web UI

Sebelum modifikasi, pada menu **Advanced Setting → System Management**, item terakhir langsung loncat dari **LED off** ke **Log out** tanpa pilihan pengaturan bahasa:

![Web UI Before Mod](../images/webui/webui-before-mod.jpg)

---

## Perubahan File Web UI

Tiga file pada `squashfs-root/web/` dimodifikasi (salinan lengkap tersedia di folder [`patches/`](../patches/)):

1. **[`patches/menu_advanced_setting.asp`](../patches/menu_advanced_setting.asp)** & **[`patches/menu_advanced_setting_default.asp`](../patches/menu_advanced_setting_default.asp)**
   Menambahkan menu **Language Setup** di dalam `tree_sub_7` (**System Management**), tepat di antara **LED off** dan **Log out**:
   ```html
   <li><a href="led_off.asp" target="view" onfocus="blur();"><% getLang("led_off"); %></a></li>

   <li><a href="select_language.asp" target="view" onfocus="blur();">Language <% getLang("setup"); %></a></li>

   <li><a href="logout.asp" target="view" onfocus="blur();"><% getLang("logout"); %></a></li>
   ```

2. **[`patches/select_language.asp`](../patches/select_language.asp)**
   Memperbaiki bug bawaan pada `Load_Setup()` yang memanggil `parent.frames.sta.location.reload()` (frame `sta` tidak ada di `home.asp` sehingga memicu `TypeError` sebelum status radio `kor`/`eng` terpilih), lalu menggantinya agar hanya me-reload frame `code` dan `top_menu` setelah tombol **Save** diklik:
   ```javascript
   function Load_Setup() {
       var Form = document.formSelect_Language;

       try {
           if (parent._langUpdated) {
               parent._langUpdated = false;
               if (parent.frames.code) parent.frames.code.location.reload();
               if (parent.frames.top_menu) parent.frames.top_menu.location.reload();
           }
       } catch (e) {}

       var lang_mode = '<% write(getIndex("web_language")); %>';
       ...
   }
   ```

---

## Cara Build Ulang Image Siap Upload Web UI

1. **Repack SquashFS (wajib sebagai `root` agar 60 device node `/dev` dan kepemilikan `root:root` utuh):**
   ```bash
   sudo mksquashfs squashfs-root rootfs_new.sqfs -comp xz -b 131072 -noappend -all-root
   ```

2. **Bungkus menjadi image MPM `"2060"` menggunakan [`scripts/build_mpm_firmware.py`](../scripts/build_mpm_firmware.py):**
   ```bash
   python3 scripts/build_mpm_firmware.py \
       --nand full_nand_128mb.bin \
       --sqfs rootfs_new.sqfs \
       --out firmware/H734G_v1.0.18_lang_menu.bin
   ```

Script ini otomatis:
- Menambahkan padding 4 KB pada SquashFS dan menambal `superblock[8:12]` dengan `len(rootfs_padded) - 0x280` (big-endian) agar lolos validasi checksum 16-bit bootloader `2960`.
- Menyusun payload dalam urutan wajib `mpm`: **`[KERNEL] + [ROOTFS]`**.
- Menghitung Header CRC32 dan Data CRC32 menggunakan algoritma `ap_crc32_accumulate` dari `libap.so`.

---

## Proses Flash melalui Web UI (`upload.asp`)

1. Buka **Advanced Setting → System Management → Firmware Upgrade** lalu pilih [`firmware/H734G_v1.0.18_lang_menu.bin`](../firmware/H734G_v1.0.18_lang_menu.bin) (`6,95 MB`):

   ![Firmware Upgrade Select](../images/webui/firmware-upgrade-select.jpg)

2. Klik **Upgrade** dan konfirmasi dialog reboot:

   ![Upgrade Confirm](../images/webui/firmware-upgrade-confirm.png)

3. Tunggu progress bar penulisan selesai hingga router otomatis menampilkan hitung mundur reboot:

   | Progress Upgrade | Reboot Countdown |
   |---|---|
   | ![Upgrade Progress](../images/webui/firmware-upgrade-progress.png) | ![Reboot Countdown](../images/webui/firmware-upgrade-reboot.png) |

4. Log sistem mencatat `Upgrade Start by Web` → `Upgrade Success by Web` → `Reboot by Web` → `Warm Start`, dan setelah reboot menu **Language Setup** muncul di **Advanced Setting → System Management**:

   ![System and Flash Log](../images/webui/syslog-flash-log.jpg)
