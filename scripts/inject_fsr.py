#!/usr/bin/env python3
"""Inject stock first_stage_ramdisk + module loader lists into vendor_ramdisk cpio.

Why post-build instead of make rules:
  * PRODUCT_COPY_FILES rejects ELF under */bin, */lib, */lib64 paths
    (AOSP 12 core/Makefile:74-77 -> copy-non-elf-file-checked -> error).
  * Hand-written rules for those paths collide with base_rules.mk:524 install
    rules ("overriding commands").
  * So the stock files are merged into the finished vendor_ramdisk cpio after
    mka, using the same cpio pipeline already validated on-device (stockfix18).

Usage: inject_fsr.py <input_newc> <output_newc> <device_tree_root>
"""
import hashlib
import os
import sys

MAGIC = b"070701"


def parse_cpio(data):
    out = []
    off = 0
    while off < len(data):
        if data[off:off + 6] != MAGIC:
            off += 1
            continue
        try:
            f = [int(data[off + 6 + i * 8:off + 14 + i * 8], 16) for i in range(13)]
        except ValueError:
            off += 1
            continue
        namesize, filesize = f[11], f[6]
        if namesize <= 0 or namesize > 4096:
            off += 1
            continue
        name = data[off + 110:off + 110 + namesize - 1].decode("utf-8", "replace")
        doff = (off + 110 + namesize + 3) & ~3
        content = data[doff:doff + filesize]
        out.append({"f": f, "name": name, "data": content})
        off = (doff + filesize + 3) & ~3
        if name == "TRAILER!!!":
            break
    return out


def serialize(ents):
    out = bytearray()
    maxino = max((e["f"][0] for e in ents), default=0)
    nxt = [maxino]
    for e in ents:
        if e["name"] == "TRAILER!!!":
            # parse_cpio keeps the trailer as an entry; serialize must write
            # exactly one trailer at the very end. Writing it here would
            # truncate every entry appended after it.
            continue
        f = list(e["f"])
        name = e["name"].encode()
        if e.get("newino"):
            nxt[0] += 1
            f[0] = nxt[0]
        f[6] = len(e["data"])
        f[11] = len(name) + 1
        hdr = MAGIC + b"".join(b"%08X" % v for v in f)
        blob = hdr + name + b"\0"
        out += blob + b"\0" * ((-len(blob)) % 4)
        out += e["data"] + b"\0" * ((-len(e["data"])) % 4)
    name = b"TRAILER!!!"
    f = [0] * 13
    f[11] = len(name) + 1
    blob = MAGIC + b"".join(b"%08X" % v for v in f) + name + b"\0"
    out += blob + b"\0" * ((-len(blob)) % 4)
    out += MAGIC + b"\0" * (110 - 6 + 4)
    return bytes(out)


def new_entry(name, data, ino, isdir=False):
    f = [0] * 13
    f[0] = ino
    f[1] = 0o40755 if isdir else 0o100644
    f[4] = 1
    f[5] = 0
    f[6] = 0 if isdir else len(data)
    f[11] = len(name) + 1
    return {"f": f, "name": name, "data": b"" if isdir else data, "newino": True}


def md5(d):
    return hashlib.md5(d).hexdigest()


def main(inp, outp, dt):
    ents = parse_cpio(open(inp, "rb").read())
    if not ents:
        raise SystemExit("no cpio entries parsed from " + inp)
    idx = {e["name"]: i for i, e in enumerate(ents)}
    maxino = max(e["f"][0] for e in ents)
    pairs = []

    # stock first-stage files: prebuilt/first_stage_ramdisk/<rel> -> first_stage_ramdisk/<rel>
    fsr_root = os.path.join(dt, "prebuilt", "first_stage_ramdisk")
    for base, dirs, files in os.walk(fsr_root):
        dirs.sort()
        for fn in sorted(files):
            src = os.path.join(base, fn)
            rel = os.path.relpath(src, fsr_root).replace(os.sep, "/")
            pairs.append(("first_stage_ramdisk/" + rel, src))

    # loader lists: prebuilt/modules/modules.load* -> lib/modules/modules.load*
    mod_root = os.path.join(dt, "prebuilt", "modules")
    for fn in sorted(os.listdir(mod_root)):
        if fn.startswith("modules.load") or fn in ("modules.alias", "modules.dep", "modules.softdep"):
            pairs.append(("lib/modules/" + fn, os.path.join(mod_root, fn)))

    if not pairs:
        raise SystemExit("no prebuilt files found under " + dt)

    # Ensure parent directory entries exist before file entries.
    parents = set()
    for dest, _ in pairs:
        parts = dest.split("/")[:-1]
        for i in range(1, len(parts) + 1):
            parents.add("/".join(parts[:i]))
    for d in sorted(parents, key=lambda x: (x.count("/"), x)):
        if d not in idx:
            maxino += 1
            ents.append(new_entry(d, b"", maxino, isdir=True))
            idx[d] = len(ents) - 1

    replaced, added = 0, 0
    for dest, src in pairs:
        data = open(src, "rb").read()
        if dest in idx:
            e = ents[idx[dest]]
            e["data"] = data
            replaced += 1
        else:
            maxino += 1
            ents.append(new_entry(dest, data, maxino))
            idx[dest] = len(ents) - 1
            added += 1

    # Verify every injected entry byte-for-byte matches its source.
    for dest, src in pairs:
        got = ents[idx[dest]]["data"]
        if md5(got) != md5(open(src, "rb").read()):
            raise SystemExit("verification failed for " + dest)

    raw = serialize(ents)
    open(outp, "wb").write(raw)

    # Re-parse output and verify again through the real cpio reader.
    check = {e["name"]: e["data"] for e in parse_cpio(raw)}
    for dest, src in pairs:
        if dest not in check or md5(check[dest]) != md5(open(src, "rb").read()):
            raise SystemExit("post-serialize verification failed for " + dest)

    print("inject_fsr OK: %d files (%d replaced, %d added), %d entries, %d bytes" %
          (len(pairs), replaced, added, len(check), len(raw)))


if __name__ == "__main__":
    if len(sys.argv) != 4:
        raise SystemExit("usage: inject_fsr.py <in.cpio> <out.cpio> <device_tree_root>")
    main(sys.argv[1], sys.argv[2], sys.argv[3])
