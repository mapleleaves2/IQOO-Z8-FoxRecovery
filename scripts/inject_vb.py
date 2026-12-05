#!/usr/bin/env python3
"""Inject stock first-stage files into a vendor_boot v4 image, no magiskboot.

Usage: inject_vb.py <vendor_boot.img> <output.img> <device_tree_root>

The runner's AOSP magiskboot exits 3 on this image after printing its
VND_RAMDISK line. This script reads/writes the v4 header directly and uses
lz4 legacy blocks, both verified byte-for-byte against magiskboot locally.
"""
import os
import sys
import tempfile

import vb_repack as vb
from inject_fsr import main as inject_fsr_main


def read(path):
    return open(path, "rb").read()


def run(img_path, out_path, dt):
    with tempfile.TemporaryDirectory(prefix="ofox-vb-") as w:
        vr = os.path.join(w, "vendor_ramdisk.bin")
        dtb = os.path.join(w, "dtb.bin")
        table = os.path.join(w, "table.bin")
        raw_in = os.path.join(w, "in.cpio")
        raw_out = os.path.join(w, "out.cpio")

        vb.unpack(img_path, vr, dtb, table)
        raw = vb.decompress_lz4_legacy(read(vr))
        open(raw_in, "wb").write(raw)
        print("vendor_ramdisk: %d compressed -> %d raw bytes" %
              (os.path.getsize(vr), len(raw)))

        inject_fsr_main(raw_in, raw_out, dt)
        new_raw = read(raw_out)

        packed = vb.compress_lz4_legacy(new_raw)
        if vb.decompress_lz4_legacy(packed) != new_raw:
            raise SystemExit("lz4_legacy round-trip verification failed")
        vb.repack(img_path, packed, out_path)

        final = vb.parse(read(out_path))
        vr_final = read(out_path)[final["vr_off"]:final["vr_off"] + final["vr_size"]]
        if vb.decompress_lz4_legacy(vr_final) != new_raw:
            raise SystemExit("final vendor_boot verification failed")
        print("inject_vb OK: %s -> %s (%d bytes)" %
              (img_path, out_path, os.path.getsize(out_path)))


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit("usage: inject_vb.py <vendor_boot.img> <output.img> <device_tree_root>")
    run(sys.argv[1], sys.argv[2], sys.argv[3])
