#!/usr/bin/env python3
"""Automate full 128MB NAND dump via <RealTek> NANDR + TFTP GET (~5 min total)."""

import argparse
import os
import subprocess
import sys
import time
import serial

CHUNK_SIZE = 0x01000000  # 16 MB
RAM_BUF = 0x81000000


def read_until(ser, token, timeout=30.0):
    buf = bytearray()
    deadline = time.time() + timeout
    while time.time() < deadline:
        c = ser.read(ser.in_waiting or 1)
        if c:
            buf.extend(c)
            if token in buf:
                return buf.decode("ascii", errors="ignore")
    raise TimeoutError(f"Timeout waiting for {token!r}. Tail: {buf[-120:]!r}")


def send_cmd(ser, cmd, timeout=15.0):
    ser.write((cmd + "\r").encode())
    return read_until(ser, b"<RealTek>", timeout=timeout)


def main():
    p = argparse.ArgumentParser(description="Dump Realtek 128MB NAND in 16MB TFTP chunks")
    p.add_argument("--port", default="/dev/ttyUSB0")
    p.add_argument("--baud", type=int, default=57600)
    p.add_argument("--ip", default="192.168.1.6")
    p.add_argument("--start-part", type=int, default=1, help="First 16MB part index (0..7, default 1)")
    p.add_argument("--end-part", type=int, default=7, help="Last 16MB part index (0..7, default 7)")
    p.add_argument("--out-dir", default="/home/azunya/Downloads")
    args = p.parse_args()

    ser = serial.Serial(args.port, args.baud, timeout=0.5)
    send_cmd(ser, "")

    for idx in range(args.start_part, args.end_part + 1):
        offset = idx * CHUNK_SIZE
        out_path = os.path.join(args.out_dir, f"nand_{idx:02d}.bin")
        print(f"\n=== Part {idx}/7: NAND 0x{offset:08X} -> {out_path} ===")

        ser.write(f"NANDR {offset:X} {RAM_BUF:X} {CHUNK_SIZE:X} 1\r".encode())
        read_until(ser, b"-->", timeout=15.0)
        ser.write(b"Y\r")
        resp = read_until(ser, b"<RealTek>", timeout=45.0)
        if "Successed" not in resp:
            sys.exit(f"NANDR failed at 0x{offset:08X}: {resp}")

        send_cmd(ser, f"LOADADDR {RAM_BUF:X}")
        send_cmd(ser, "EW a0017f5c 0")
        send_cmd(ser, "EW a0017de4 0")
        send_cmd(ser, f"EW a0017de8 {CHUNK_SIZE:X}")
        send_cmd(ser, "EW a0017f54 1")

        rc = subprocess.run(
            ["curl", "--tftp-no-options", "-o", out_path, f"tftp://{args.ip}/dump.bin"],
            check=False,
        ).returncode
        # Wait for bootloader to finish printing .Success! and return to prompt
        try:
            read_until(ser, b"<RealTek>", timeout=10.0)
        except TimeoutError:
            send_cmd(ser, "")

        if rc != 0 or not os.path.exists(out_path) or os.path.getsize(out_path) != CHUNK_SIZE:
            sys.exit(f"Download failed for {out_path} (rc={rc})")

    print("\nAll requested parts downloaded!")


if __name__ == "__main__":
    main()
