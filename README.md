# HFR H734G / H734GP (`RTL8954E`) — UART NAND Dump, MPM Firmware Reverse Engineering & Full Unlock Mod

Hardware teardown, UART bootloader access (`JUART0` @ `57600 8N1`), full **128 MB NAND Flash dump** over TFTP without desoldering, reverse engineering of the dual-bank Realtek bootloader (`2960`) and proprietary **MPM (`2060`)** firmware format, and building **Web-UI flashable firmware images** — from unlocking the hidden **Language Setup (Korean / English)** menu (`v1.0.18-lang-mod`) to a **Full Unlock + Single-Account Root Shell** build (`v1.0.18-full-unlocked`).

---

## Table of Contents

- [Installation (Pre-built Firmware Release)](#installation-pre-built-firmware-release)
- [Overview & Hardware Recon](#overview--hardware-recon)
  - [Verified `JUART0` UART Pinout](#verified-juart0-uart-pinout)
- [Step-by-Step Reverse Engineering & Verification](#step-by-step-reverse-engineering--verification)
  - [1. UART Discovery & Entering `<RealTek>` Bootloader](#1-uart-discovery--entering-realtek-bootloader)
  - [2. Full 128 MB NAND Dump via `NANDR` + TFTP GET](#2-full-128-mb-nand-dump-via-nandr--tftp-get)
  - [3. RootFS Extraction & Preserving All 773 Inodes](#3-rootfs-extraction--preserving-all-773-inodes)
  - [4. Bootloader (`2960`) & MPM (`2060`) Format Reverse Engineering](#4-bootloader-2960--mpm-2060-format-reverse-engineering)
  - [5. Unlocking Hidden `Language Setup` & Live Web UI Flash](#5-unlocking-hidden-language-setup--live-web-ui-flash)
  - [6. Full Unlock & Single-Account Root Shell (`v1.0.18-full-unlocked`)](#6-full-unlock--single-account-root-shell-v1018-full-unlocked)
- [Scripts & Reproducible Firmware Build](#scripts--reproducible-firmware-build)
- [Hidden Features & Unlinked Pages](#hidden-features--unlinked-pages)
- [Additional Documentation](#additional-documentation)
- [Disclaimer & Ethics](#disclaimer--ethics)
- [License](#license)

---

## Installation (Pre-built Firmware Release)

You can install the modified firmware directly through the router's stock **Web UI** — no UART, no soldering, and no external flasher required.

> [!NOTE]
> **Dual-Bank Safety:** The router's `mpm` upgrader writes the uploaded image to the **inactive flash bank** (e.g., Bank 2 while running Bank 1), verifies the written MTD CRC, and only then switches the boot bank in `mtd9`. Your original firmware remains intact in the other bank as a bootloader fallback.

### 1. Download the Release Package

Download the build you want from the [**GitHub Releases**](https://github.com/shitodcy/HFR-H734G-Firmware-Research/releases) page:

| File | Variant | Size | SHA-256 |
| :--- | :--- | :---: | :--- |
| **`H734G_v1.0.18_full_unlocked.bin`** *(Recommended)* | Full Web UI unlock + single-account SSH, Telnet & UART shell | `7,285,082` bytes (`6.95 MB`) | `03f204e0ac0579eafda353ede24ec62f2dfa329f735d5d4797895950aa961392` |
| [`H734G_v1.0.18_lang_menu.bin`](firmware/H734G_v1.0.18_lang_menu.bin) | Stock UI + Language Setup (`kor`/`en`) menu only | `7,285,082` bytes (`6.95 MB`) | `63e86946ea3fe1ef27554ed89814063e0803da6d6ffc3af38a6c3ef7cca1a830` |
| [`H734G_v1.0.18_stock_original.bin`](firmware/H734G_v1.0.18_stock_original.bin) | Unmodified stock `v1.0.18` firmware (for restoring stock via Web UI) | `7,272,794` bytes (`6.94 MB`) | `f91157543a760ae91e8e06f58bc02885ce05f8150afef686bbac206e003637bd` |

Verify integrity (optional):

```bash
sha256sum H734G_v1.0.18_full_unlocked.bin
# Expected: 03f204e0ac0579eafda353ede24ec62f2dfa329f735d5d4797895950aa961392
```

### 2. Upload via Web UI (`Firmware Upgrade`)

1. Log in to the router Web UI (`http://192.168.35.1/home.asp`).
2. Navigate to **Advanced Setting → System Management → Firmware Upgrade**.
3. Click **Browse...**, select **`H734G_v1.0.18_full_unlocked.bin`** (or `H734G_v1.0.18_lang_menu.bin`), and click **Upgrade** (`업그레이드`).
4. Confirm the reboot prompt (**OK**). **Do not power off the router** while the progress bar is running.
5. Wait for the reboot countdown (~60 seconds) to finish, then press **`Ctrl+Shift+R`** to hard-refresh your browser.
6. Go to **Advanced Setting → System Management → Language Setup** and select **Korean** or **English**, then click **Save**. *(In `full_unlocked`, all admin/hidden menus plus SSH & Telnet config pages are immediately available under your single login.)*

<table>
  <tr>
    <td align="center" width="50%">
      <img src="images/webui/firmware-upgrade-select.jpg" alt="Step 1: Select firmware file in Firmware Upgrade" width="100%" /><br/>
      <sub><b>Step 1:</b> Select <code>H734G_v1.0.18_lang_menu.bin</code> in <b>System Management &rarr; Firmware Upgrade</b></sub>
    </td>
    <td align="center" width="50%">
      <img src="images/webui/firmware-upgrade-confirm.png" alt="Step 2: Confirm firmware upgrade dialog" width="85%" /><br/>
      <sub><b>Step 2:</b> Click <b>OK</b> on the firmware upgrade &amp; reboot confirmation dialog</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/webui/firmware-upgrade-progress.png" alt="Step 3: Firmware flashing progress bar" width="100%" /><br/>
      <sub><b>Step 3:</b> Wait while <code>mpm</code> writes to the inactive flash bank and verifies MTD CRC</sub>
    </td>
    <td align="center" width="50%">
      <img src="images/webui/firmware-upgrade-reboot.png" alt="Step 4: Router reboot countdown" width="100%" /><br/>
      <sub><b>Step 4:</b> Router automatically switches boot bank and restarts (~60s)</sub>
    </td>
  </tr>
</table>

---

## Overview & Hardware Recon

Opening the router enclosure reveals a blue PCB marked **HFR, Inc. `H734G Ver: 1.2`** (`CCTECH CM-1 94V-0`) with dual-band Wi-Fi RF sections (2.4 GHz & 5 GHz), a black heatsink over the main Realtek SoC, a 48-pin TSOP SLC NAND chip, and an unpopulated-cable white 4-pin UART header (**`JUART0`**):

<table>
  <tr>
    <td align="center" width="50%">
      <img src="images/hardware/pcb-top.jpg" alt="HFR H734G Ver 1.2 PCB Top" width="100%" /><br/>
      <sub><b>Left:</b> Full PCB top overview (<code>H734G Ver: 1.2</code>) showing SoC heatsink, dual-band Wi-Fi RF stages, TSOP-48 NAND, and white <code>JUART0</code> header</sub>
    </td>
    <td align="center" width="50%">
      <img src="images/hardware/pcb-bottom.jpg" alt="HFR H734G PCB Bottom" width="100%" /><br/>
      <sub><b>Right:</b> Full PCB bottom overview (<code>CCTECH CM-1 94V-0</code>)</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/hardware/soc-rtl8954e-juart0.jpg" alt="Realtek RTL8954E SoC and JUART0 header" width="100%" /><br/>
      <sub><b>Left:</b> Close-up of <b>Realtek <code>RTL8954E</code></b> SoC (heatsink removed) adjacent to the 4-pin <code>JUART0</code> header</sub>
    </td>
    <td align="center" width="50%">
      <img src="images/hardware/nand-s34ml01g200tfi00.jpg" alt="Spansion S34ML01G200TFI00 128MB NAND Flash" width="100%" /><br/>
      <sub><b>Right:</b> <b>Spansion <code>S34ML01G200TFI00</code></b> 1 Gbit (128 MB) SLC NAND Flash</sub>
    </td>
  </tr>
</table>

* **Main SoC**: **Realtek `RTL8954E`** (`K9M01P1 GK40 TAIWAN`, MIPS32 rel2 Big-Endian, RTL8198 SDK `2.4-r4145`, Linux 3.10).
* **NAND Flash**: **Spansion `S34ML01G200TFI00`** — 1 Gbit (**128 MB**) SLC NAND, dual-bank firmware layout (`Bank 1: v1.0.18`, `Bank 2: v1.0.15`).
* **Root Filesystem**: SquashFS 4.0 Little-Endian, `xz` compression, `131072`-byte block size, **773 inodes** (`539` regular files, `40` dirs, `134` symlinks, `60` `/dev` device nodes).
* **Web Server & i18n**: `/bin/webs` (MIPS32 dynamically linked) already includes compiled **Korean** (`0`) and **English** (`1`) translation tables in `getLang()` (`0x436720`) plus `/web/select_language.asp` and `/goform/formSelect_Language` (`0x48e824`) — it was simply omitted from the sidebar menus.

### Verified `JUART0` UART Pinout

Using a **DT-830B** digital multimeter (continuity `200 Ω` for `GND`, `DCV 20` for `VCC`/`TX`/`RX`), the exact 4-pin order of **`JUART0`** (left-to-right, with the barcode sticker above and the heatsink to the right) was mapped as follows:

![Annotated JUART0 UART Pinout](images/hardware/juart0-pinout-annotated.png)

| Pin (Left → Right) | Color Code | Signal | USB-to-TTL Connection | Notes |
| :---: | :---: | :---: | :--- | :--- |
| **Pin 1** | Black | **`GND`** | Connect to Adapter **`GND`** | Verified `~0 Ω` to USB port shield |
| **Pin 2** | Blue | **`TX`** | Connect to Adapter **`RX`** | Outputs `Welcome to H734GP` at `57600 8N1` |
| **Pin 3** | Yellow | **`RX`** | Connect to Adapter **`TX`** | Accepts `ESC` to enter `<RealTek>` prompt |
| **Pin 4** | Red | **`VCC (3.3V)`** | **DO NOT CONNECT** | Router is powered by its own DC adapter |

```mermaid
flowchart LR
    A["Linux Host\n(picocom + dump_tftp_all.py)"] -->|"UART 57600 8N1\n(JUART0: GND/TX/RX)"| B["HFR H734G Bootloader\n(&lt;RealTek&gt; NANDR + EW)"]
    B -->|"Ethernet TFTP GET\n8 x 16 MB Chunks"| C["full_nand_128mb.bin\n(128 MB Raw Dump)"]
    C -->|"sudo unsquashfs +\nbuild_mpm_firmware.py"| D["H734G_v1.0.18_lang_menu.bin\n(6.95 MB MPM 2060 Image)"]
    D -->|"Web UI Upload\n/goform/formUpload"| E["Router Dual-Bank Flash\n(mpm -> mtd5/mtd6 -> Reboot)"]
```

---

## Step-by-Step Reverse Engineering & Verification

### 1. UART Discovery & Entering `<RealTek>` Bootloader

- Probing `JUART0` with a multimeter (`200 Ω` continuity for `GND`, `DCV 20` for `3.3V` / `TX` / `RX`) confirmed the exact 4-pin layout above.
- Probing at `921600` produced no output; `115200` produced 2× oversampled framing garbage (`` ` ``, `f`, `x`, `~`), identifying the native baudrate as **`57600 8N1`**.
- Connecting with `sudo picocom -b 57600 /dev/ttyUSB0` displays the clean boot banner (`Welcome to H734GP`).
- Pressing **`ESC`** immediately after power-on halts Linux boot and drops into the `<RealTek>` bootloader command prompt (supporting `NANDR`, `LOADADDR`, `DW`, `EW`, and TFTP).

### 2. Full 128 MB NAND Dump via `NANDR` + TFTP GET

Rather than desoldering the TSOP-48 Spansion NAND chip, we dumped the entire 128 MB flash in eight 16 MB chunks directly from `<RealTek>` by reading each chunk into RAM (`0x81000000`) with `NANDR` and enabling the bootloader's internal TFTP GET state via `EW`:

```text
<RealTek>NANDR 0 81000000 1000000 1
--> Y
<RealTek>LOADADDR 81000000
<RealTek>EW a0017f5c 0
<RealTek>EW a0017de4 0
<RealTek>EW a0017de8 1000000
<RealTek>EW a0017f54 1
```

On the Linux host (~43 seconds per 16 MB chunk at ~380 KB/s):

```bash
curl --tftp-no-options -o nand_00.bin tftp://192.168.1.6/dump.bin
```

The remaining 7 chunks (`nand_01.bin`–`nand_07.bin`) were automated using [`scripts/dump_tftp_all.py`](scripts/dump_tftp_all.py) and concatenated into `full_nand_128mb.bin` (`134,217,728` bytes).

### 3. RootFS Extraction & Preserving All 773 Inodes

Scanning `full_nand_128mb.bin` with `binwalk` mapped both firmware banks:

| Flash Offset | Region | Details |
| :--- | :--- | :--- |
| `0x00002960` | Bootloader (`2960`) | `gzip`, 40 KB (backup copy at `0x079C2960`) |
| `0x00B00000` | **Bank 1 Kernel** (`mtd3`) | `cr6c` header + LZMA Linux 3.10 (`0x20e858` bytes, `ltnv1.0.18`) |
| `0x01000000` | **Bank 1 RootFS** (`mtd4`) | SquashFS 4.0 LE (`xz`, block `131072`, `v1.0.18`, `773` inodes) |
| `0x01F00000` | **Bank 2 Kernel** (`mtd5`) | `cr6c` header + LZMA Linux 3.10 (`ltnv1.0.15`) |
| `0x02400000` | **Bank 2 RootFS** (`mtd6`) | SquashFS 4.0 LE (`xz`, block `131072`, `v1.0.15`, `773` inodes) |
| `0x03D00000` | `firmware_info` (`mtd9`) | Active boot bank marker (`'1'` or `'2'`) + bank metadata |

> [!IMPORTANT]
> Extracting SquashFS as a non-root user skips all **60 `/dev` device nodes** (`28` block devices + `32` char devices including `/dev/console`, `/dev/null`, `/dev/mtdblock0..11`, `/dev/ttyS0`). Repacking without them will prevent the router from booting. Always extract and repack with `sudo unsquashfs` / `sudo mksquashfs ... -all-root` so all **773 / 773 inodes** are preserved.

### 4. Bootloader (`2960`) & MPM (`2060`) Format Reverse Engineering

Disassembling `/sbin/mpmupgrade`, the custom `mpm` applet inside `/bin/busybox` (`0x4411a8`–`0x4423a8`), `/lib/libap.so` (`0x6230`), and the bootloader (`2960` @ `0xa000fa54`–`0xa0010058`) revealed **three critical constraints** required for a Web-UI uploaded image to pass both `mpm` flashing and bootloader verification:

1. **MPM (`"2060"`) Header & Payload Order (`busybox` `0x441594` & `0x441e64`):**
   - If the uploaded image does **not** start with `"Salted__"`, `mpm` skips OpenSSL decryption and parses the 128-byte `"2060"` header directly.
   - **Payload order is strictly `[KERNEL] + [ROOTFS]`**: `mpm` writes `0x80 .. data_size - hdr[0x2c]` to `/dev/mtdblock3` or `/dev/mtdblock5` (**Kernel**), and `hdr[0x28] .. hdr[0x28] + hdr[0x2c]` to `/dev/mtdblock4` or `/dev/mtdblock6` (**RootFS**).
   - Both Header CRC32 (`hdr[0x08:0x0c]`) and Data CRC32 (`hdr[0x10:0x14]`) use `libap.so`'s `ap_crc32_accumulate(0, buf, len)` — standard IEEE 802.3 CRC32 table with `init = 0` and no final XOR (`zlib.crc32(buf, 0xffffffff) ^ 0xffffffff`).

2. **Bootloader RootFS Length Patch (`2960` `0xa000fafc`–`0xa000fb98`):**
   - Before booting Bank 2, the bootloader reads `uint32_be` at **SquashFS `superblock[8:12]`** (normally `mkfs_time`) and computes `check_len = *(uint32_be *)(sb + 8) + 0x282`.
   - It sums 16-bit big-endian words across `check_len` bytes and requires `sum16_be == 0x0000`.
   - Therefore, `superblock[8:12]` **must** be patched to `len(rootfs_padded) - 0x280` (big-endian) before appending the 2-byte two's-complement checksum — otherwise the bootloader rejects Bank 2 (`rootfs checksum error`) and safely falls back to Bank 1.

3. **Kernel Continuity:**
   - Because `mpm` verifies `bytes_written == data_size` across both kernel and rootfs writes, the original `cr6c` kernel (`0x00B00000`–`0x00D0E858`, `2,156,632` bytes) is included verbatim ahead of the modified rootfs.

### 5. Unlocking Hidden `Language Setup` & Live Web UI Flash

Three files in `/web/` were patched (see [`patches/`](patches/)):
* **[`menu_advanced_setting.asp`](patches/menu_advanced_setting.asp)** & **[`menu_advanced_setting_default.asp`](patches/menu_advanced_setting_default.asp)**: Added `<li><a href="select_language.asp" target="view" onfocus="blur();">Language <% getLang("setup"); %></a></li>` under **System Management** (`tree_sub_7`).
* **[`select_language.asp`](patches/select_language.asp)**: Fixed a latent vendor JS bug (`parent.frames.sta.location.reload()`, where frame `sta` does not exist in `home.asp`) that threw a `TypeError` before pre-selecting the active language radio button; replaced with a safe post-save reload of `code` and `top_menu` frames.

<table>
  <tr>
    <td align="center" width="50%">
      <img src="images/webui/webui-before-mod.jpg" alt="Web UI before modification" width="100%" /><br/>
      <sub><b>Before:</b> Sidebar under System Management ends with <code>LED off</code> &rarr; <code>Log out</code> (no language menu)</sub>
    </td>
    <td align="center" width="50%">
      <img src="images/webui/syslog-flash-log.jpg" alt="System and Flash Log after upgrade" width="100%" /><br/>
      <sub><b>Flash Log Verification:</b> <code>Upgrade Start by Web</code> &rarr; <code>Upgrade Success by Web</code> &rarr; <code>Reboot by Web</code> &rarr; <code>Warm Start</code></sub>
    </td>
  </tr>
</table>

*(For step-by-step upload screenshots, see [Installation (Pre-built Firmware Release)](#installation-pre-built-firmware-release).)*

### 6. Full Unlock & Single-Account Root Shell (`v1.0.18-full-unlocked`)

The `H734G_v1.0.18_full_unlocked.bin` build expands the initial language mod so that **every vendor-hidden Web UI menu, unlinked page, per-page option, and interactive root shell (SSH, Telnet, and Serial UART)** is accessible using **one username (`admin`) and one password** (your existing Web UI password, or per-device default `%02X%02X%02X_admin` derived from the last 3 MAC bytes).

#### What Was Unlocked

| Layer | Unlocked Items | Technical Implementation |
| :--- | :--- | :--- |
| **Web UI Backend (`/bin/webs`)** | Access to all 25 restricted URLs (`/ltech@@$^.asp`, `/telnetd.asp`, `/sshd.asp`, `/vlan.asp`, `/qos*.asp`, `/snmp.asp`, `/webs_port.asp`, `/webs_acl.asp`, `/ntp.asp`, `/rfshutoff.asp`, `/uhp.asp`, `/autoupgrade.asp`, `/wl*_wmm.asp`, `/stormctrl.asp`, `/port_restrict.asp`, `/wlredirection.asp`, `/menu_*.asp`, `/code.asp`), LAN port `80` access to `/igmp.asp` & `/netstat_ss.asp`, and saving `smartreset.asp` | Patched `/bin/webs`: `0x0040bdd0` (`beqz` → `b 0x40c0b4` in `websSecurityHandler` after session cookie check), `0x0041223c` (`beqz` → `b 0x41224c` setting internal role `"admin"`), and `0x004903dc` (`bnez` → `nop` in `formSmartReset`). |
| **Web UI Admin & Hidden Menus** | All 15 `class="admin"` / `class="admin_wan"` sidebar entries + `lg_oui.asp` (uncommented) + 30+ standalone unlinked pages (`ltech@@$^.asp`, `select_language.asp`, `saveconf.asp`, `ntp.asp`, `webs_port.asp`, `webs_acl.asp`, `diagnosis.asp`, `dumplog.asp`, `rfshutoff.asp`, `autoup.asp`, `autoupconf.asp`, `ddns.asp`, `dhcp_relay.asp`, `alg.asp`, `ipfilter.asp`, `portfilter.asp`, `ip_qos.asp`, `aclqos.asp`, `1pqos.asp`, `1pmark.asp`, `dscpqos.asp`, `dscpmark.asp`, `anyway.asp`, `igmppopup.asp`, `sta_info_kt.asp`, `wlbandmode.asp`, `wladvanced.asp`, `wlbasic.asp`, `wlsecurity2g.asp`, `wlsecurity5g.asp`, `wlsecurity_all.asp`, `wlsurvey.asp`) | Updated `menu_advanced_setting.asp` and `menu_advanced_setting_default.asp` so `MIB_USER_NAME` resolves to `"admin"` and all menu groups remain visible. |
| **Per-Page Hidden Controls (11 `.asp` pages + `top_menu.asp`)** | Hidden `#admin` / `#admin_only` / `#option_82` / `dhcpd_opt225_enabled` / MSSID `rate`/`wmm`/`access`/`rssi` / `vow_tr` / `ho_list` / `sr_*` panels | Updated client-side role checks in `top_menu.asp`, `tcpiplan.asp`, `tcpipwan.asp`, `wlbasic2g.asp`, `wlbasic5g.asp`, `wlmultipleap2g.asp`, `wlmultipleap5g.asp`, `wl1_handover.asp`, `easymesh.asp`, `vow.asp`, `autoreset.asp`, and `smartreset.asp`. |
| **SSH (`dropbear` on port `3022`)** | Interactive root shell (`uid=0`) using `admin` + Web UI password | Patched vendor-customized `dropbear_2014.63` (`0x004207f0` bypassed `/etc/passwd` and queried APMIB `0x3cf5`/`0x3cf6`): `0x00420844` (`0x3cf5` `SSH_NAME` → `0xb6` `USER_NAME`) and `0x00420858` (`0x3cf6` `SSH_PASSWORD` → `0xb7` `USER_PASSWORD`). |
| **Telnet (`telnetd` on port `3023`)** | Interactive root shell (`uid=0`) using `admin` + Web UI password | Updated `/bin/passwd.sh` to read `USER_NAME`/`USER_PASSWORD` from APMIB (`flash get`), create UID `0` `/bin/sh` entry, and lock `root` (`!`); `/bin/telnetd.sh` invokes `/bin/passwd.sh` on start. |
| **Serial UART (`JUART0` @ `57600 8N1`)** | Interactive root shell (`uid=0`) replacing `Welcome to H734GP` lock | Replaced `ttyS0::sysinit:/bin/dummysh` with `ttyS0::askfirst:/bin/login` in `/etc/inittab`. |

#### Connecting to SSH, Telnet, and UART

1. In the Web UI, enable **System Management → SSH Config** and/or **Telnet Config**, then click **Save & Apply** *(factory APMIB ports are `3022` for SSH and `3023` for Telnet, as the port `<input>` rows in `sshd.asp`/`telnetd.asp` are commented out by the vendor)*.
2. Because `dropbear_2014.63` only parses the first `20` (`0x14` at `0x0040ebbc`) host key algorithms in client proposals, pass `HostKeyAlgorithms=ssh-rsa` (with `=`, not `+`) on modern OpenSSH clients:

```bash
# SSH (port 3022)
ssh -o HostKeyAlgorithms=ssh-rsa -o PubkeyAcceptedAlgorithms=+ssh-rsa -p 3022 admin@192.168.35.1

# Telnet (port 3023)
telnet 192.168.35.1 3023

# Serial UART (57600 8N1, press Enter after boot)
sudo picocom -b 57600 /dev/ttyUSB0
```

<table>
  <tr>
    <td align="center" width="50%">
      <img src="images/webui/ssh-config-enabled.png" alt="Unlocked SSH Config in Web UI" width="100%" /><br/>
      <sub><b>Web UI:</b> Unlocked <b>SSH Config</b> (<code>sshd.asp</code>, port <code>3022</code>)</sub>
    </td>
    <td align="center" width="50%">
      <img src="images/webui/telnet-config-enabled.png" alt="Unlocked Telnet Config in Web UI" width="100%" /><br/>
      <sub><b>Web UI:</b> Unlocked <b>Telnet Config</b> (<code>telnetd.asp</code>, port <code>3023</code>)</sub>
    </td>
  </tr>
  <tr>
    <td align="center" width="50%">
      <img src="images/shell/telnet-neofetch.jpg" alt="Telnet login as admin on H734GP" width="100%" /><br/>
      <sub><b>Telnet (<code>3023</code>):</b> Logged in as <code>admin</code> (UID <code>0</code>) running standalone MIPS <code>/data/neofetch</code></sub>
    </td>
    <td align="center" width="50%">
      <img src="images/shell/uart-neofetch.jpg" alt="Serial UART login as admin at 57600 baud" width="100%" /><br/>
      <sub><b>UART (<code>57600 8N1</code>):</b> Interactive <code>/bin/login</code> shell as <code>admin</code> on <code>RTL8954E</code></sub>
    </td>
  </tr>
</table>

> **Note:** Full technical details are documented in [`docs/06-full-unlock-and-shell.md`](docs/06-full-unlock-and-shell.md). If you change the Web UI password via **Change Password** (`password.asp`), reboot (or re-apply Telnet) so `/etc/passwd` refreshes for Telnet & UART; SSH (`dropbear`) reads `MIB_USER_PASSWORD` directly.

---

## Scripts & Reproducible Firmware Build

```bash
# 1. Dump remaining 16MB NAND chunks automatically over UART + TFTP
sudo python3 scripts/dump_tftp_all.py --port /dev/ttyUSB0 --baud 57600 --ip 192.168.1.6 --out-dir .

# 2. Extract Bank 1 SquashFS preserving all 773 inodes (including 60 /dev nodes)
dd if=full_nand_128mb.bin of=sqfs_bank1.bin bs=1 skip=$((0x1000000)) count=5115030
sudo unsquashfs -d squashfs-root sqfs_bank1.bin

# 3. Apply patches to squashfs-root/web/ and repack as root
sudo cp patches/*.asp squashfs-root/web/
sudo chown root:root squashfs-root/web/*.asp
sudo mksquashfs squashfs-root rootfs_new.sqfs -comp xz -b 131072 -noappend -all-root

# 4. Assemble MPM "2060" Web-UI flashable image
python3 scripts/build_mpm_firmware.py \
    --nand full_nand_128mb.bin \
    --sqfs rootfs_new.sqfs \
    --out firmware/H734G_v1.0.18_lang_menu.bin
```

---

## Hidden Features & Unlinked Pages

Inspecting `/web/`, `/etc/profile`, `/bin/`, and `/bin/webs` revealed several built-in pages and developer utilities that are not linked in the default navigation menu:

| Category | Items Found in Firmware | Notes |
| :--- | :--- | :--- |
| **Hidden / Unlinked Diagnostic & Config Pages** | `ltech@@$^.asp`, `dumplog.asp`, `diagnosis.asp`, `saveconf.asp`, `webs_port.asp`, `webs_acl.asp`, `ntp.asp`, `rfshutoff.asp` | Present in `/web/` with active backend handlers in `/bin/webs` (bank/bootloader info, dump logs, Ping/DNS test, config backup/restore, web port, RF shutoff). |
| **Commented / Carrier-Specific Pages** | `lg_oui.asp`, `ddns.asp`, `dhcp_relay.asp`, `alg.asp`, `anyway.asp`, `autoupconf.asp` | `lg_oui.asp` is commented out in `menu_advanced_setting.asp`; others remain from Realtek SDK / carrier profiles. |
| **Admin-Only Sidebar Items** | `telnetd.asp`, `sshd.asp`, `snmp.asp`, `vlan.asp`, `easymesh.asp`, `qos.asp`, `stormctrl.asp`, `uhp.asp`, `autoupgrade.asp`, `igmp.asp`, `netstat_ss.asp` | Marked with `class="admin"` / `class="admin_wan"` in `menu_advanced_setting.asp` and hidden when logged in as a regular `user`. |
| **Developer & Factory Utilities** | `wdbg` alias (`/etc/profile`), `mp.sh`, `mp_98c.sh`, `kt_test_mode.sh`, legacy `goform` handlers (`formDualFirmware`, `formRoute`, `formSchedule`, `formWizard`) | `wdbg` copies `/web/` to `/var/tmp/web/` and launches a debug `webs` instance on port `8899`. |

---

## Additional Documentation

Deep-dive notes in Indonesian are also available in [`docs/`](docs/):
- [`docs/01-hardware-and-uart.md`](docs/01-hardware-and-uart.md)
- [`docs/02-nand-dump-and-extraction.md`](docs/02-nand-dump-and-extraction.md)
- [`docs/03-firmware-analysis.md`](docs/03-firmware-analysis.md)
- [`docs/04-language-menu-mod.md`](docs/04-language-menu-mod.md)
- [`docs/05-hidden-features.md`](docs/05-hidden-features.md)
- [`docs/06-full-unlock-and-shell.md`](docs/06-full-unlock-and-shell.md)
- [`docs/07-service-and-telemetry-audit.md`](docs/07-service-and-telemetry-audit.md)
- [`docs/08-binary-and-protocol-analysis.md`](docs/08-binary-and-protocol-analysis.md)
- [`docs/09-diagnostic-tools-cross-compile.md`](docs/09-diagnostic-tools-cross-compile.md)
- [`docs/10-qemu-userspace-emulation.md`](docs/10-qemu-userspace-emulation.md)
- [`docs/11-hardware-procfs-and-interfaces.md`](docs/11-hardware-procfs-and-interfaces.md)

---

## Disclaimer & Ethics

All hardware inspection, UART dumping, firmware reverse engineering, and custom firmware flashing were performed solely on **personally owned hardware** in a private lab environment for educational purposes, localization, and interoperability. No device-specific credentials or private ISP configurations are included in this repository.

## License

[MIT](LICENSE)
