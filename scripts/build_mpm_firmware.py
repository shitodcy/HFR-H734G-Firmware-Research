#!/usr/bin/env python3
"""
Build a Web-UI flashable MPM ("2060") firmware image for HFR H734G / H734GP.

Requires:
  - Original 128MB NAND dump (for kernel blob + 128-byte rootfs trailer tag)
  - Modified rootfs SquashFS (built with: sudo mksquashfs squashfs-root rootfs.sqfs -comp xz -b 131072 -noappend -all-root)

Verified against:
  - /bin/busybox (mpm applet): [128B "2060" header] + [KERNEL -> mtdblock3/5] + [ROOTFS -> mtdblock4/6]
  - /lib/libap.so (ap_crc32_accumulate): IEEE 802.3 table, init=0, no final XOR
  - Bootloader (2960): rootfs check_len = *(u32_be*)(sb+8) + 0x282, sum16_be == 0
"""

import argparse
import struct
import zlib


def ap_crc32(buf: bytes) -> int:
    """Matches libap.so ap_crc32_accumulate(0, buf, len)."""
    return zlib.crc32(buf, 0xFFFFFFFF) ^ 0xFFFFFFFF


def sum16_be(buf: bytes) -> int:
    return sum(int.from_bytes(buf[i : i + 2], "big") for i in range(0, len(buf), 2)) & 0xFFFF


def main() -> None:
    parser = argparse.ArgumentParser(description="Build HFR H734G MPM Web UI firmware image")
    parser.add_argument("--nand", required=True, help="Path to original 128MB NAND dump (full_nand_128mb.bin)")
    parser.add_argument("--sqfs", required=True, help="Path to repacked SquashFS 4.0 xz rootfs image")
    parser.add_argument("--out", required=True, help="Output firmware .bin path")
    args = parser.parse_args()

    with open(args.nand, "rb") as f:
        nand = f.read()
    with open(args.sqfs, "rb") as f:
        sqfs = bytearray(f.read())

    # 1. Pad SquashFS to 4KB boundary
    pad_len = (-len(sqfs)) % 0x1000
    if pad_len == 0:
        pad_len = 0x1000
    rootfs_padded = bytearray(sqfs + (b"\x00" * pad_len))

    # 2. Patch SquashFS superblock[8:12] (mkfs_time) with BE(len(rootfs_padded) - 0x280)
    #    so bootloader (2960) calculates check_len = sb[8:12] + 0x282 == len(rootfs_padded) + 2
    sb_len_field = len(rootfs_padded) - 0x280
    rootfs_padded[8:12] = struct.pack(">I", sb_len_field)

    # 3. Append 2-byte big-endian Realtek two's-complement checksum + original 128-byte bank1 tag
    csum16 = (-sum16_be(rootfs_padded)) & 0xFFFF
    bank1_tag = nand[0x14E1002:0x14E1082]
    assert len(bank1_tag) == 128 and bank1_tag[:4] == b"2060", "Invalid bank1 trailer in NAND dump"
    rootfs_blob = bytes(rootfs_padded) + struct.pack(">H", csum16) + bank1_tag

    # Verify bootloader rootfs check
    assert sum16_be(rootfs_blob[: sb_len_field + 0x282]) == 0

    # 4. Extract original Bank 1 kernel (cr6c header + LZMA kernel + sum16 + 68-byte ltnv1.0.18 trailer)
    kernel_blob = nand[0xB00000:0xD0E858]
    assert kernel_blob[:4] == b"cr6c", "Invalid kernel cr6c header in NAND dump"

    # 5. Assemble MPM payload in [KERNEL] + [ROOTFS] order
    payload = kernel_blob + rootfs_blob
    data_size = len(payload)
    data_crc = ap_crc32(payload)

    # 6. Build 128-byte MPM header ("2060")
    hdr = bytearray(128)
    hdr[0x00:0x04] = b"2060"
    hdr[0x08:0x0C] = struct.pack(">I", 0)
    hdr[0x0C:0x10] = struct.pack(">I", data_size)
    hdr[0x10:0x14] = struct.pack(">I", data_crc)
    hdr[0x1C:0x20] = struct.pack(">I", 3)                     # flags: allow model/customer check bypass
    hdr[0x20:0x24] = struct.pack(">I", 0x01001200)            # version 1.0.18
    hdr[0x24:0x28] = b"\xFF\xFF\xFF\xFF"                      # model=0xffff, customer=0xffff
    hdr[0x28:0x2C] = struct.pack(">I", 0x80 + len(kernel_blob))  # rootfs offset in .bin
    hdr[0x2C:0x30] = struct.pack(">I", len(rootfs_blob))         # rootfs size

    hdr_crc = ap_crc32(bytes(hdr))
    hdr[0x08:0x0C] = struct.pack(">I", hdr_crc)

    fw = bytes(hdr) + payload
    with open(args.out, "wb") as f:
        f.write(fw)

    print(f"Built {args.out} ({len(fw)} bytes / {len(fw)/1024/1024:.2f} MB)")
    print(f"  Kernel @ 0x80      : {len(kernel_blob)} bytes")
    print(f"  Rootfs @ 0x{0x80+len(kernel_blob):x} : {len(rootfs_blob)} bytes (sb+8=0x{sb_len_field:08x}, sum16=0x{csum16:04x})")
    print(f"  Header CRC32       : 0x{hdr_crc:08x}")
    print(f"  Data   CRC32       : 0x{data_crc:08x}")


if __name__ == "__main__":
    main()
