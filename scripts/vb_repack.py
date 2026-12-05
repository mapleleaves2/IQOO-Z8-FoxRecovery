"""Pure-Python vendor_boot v4 unpack/repack with lz4_legacy support.

Avoids magiskboot on the cloud runner: the AOSP-provided magiskboot in the
build tree exits 3 on this vendor_boot (after printing VND_RAMDISK ...),
while this script only touches header fields it can verify locally.
"""
import struct
import lz4.block
import lz4.frame

MAGIC = b"VNDRBOOT"
HDR_VER_OFF = 8
PAGE_OFF = 12
VR_SIZE_OFF = 24
CMDLINE_OFF = 28
CMDLINE_SIZE = 2048
TAGS_OFF = CMDLINE_OFF + CMDLINE_SIZE
NAME_OFF = TAGS_OFF + 4
NAME_SIZE = 16
HDR_SIZE_OFF = NAME_OFF + NAME_SIZE
DTB_SIZE_OFF = HDR_SIZE_OFF + 4
DTB_ADDR_OFF = DTB_SIZE_OFF + 4
TABLE_SIZE_OFF = DTB_ADDR_OFF + 8
TABLE_NUM_OFF = TABLE_SIZE_OFF + 4
TABLE_ENTRY_OFF = TABLE_NUM_OFF + 4
BOOTCONFIG_SIZE_OFF = TABLE_ENTRY_OFF + 4
V4_FIXED_END = BOOTCONFIG_SIZE_OFF + 4  # 2128


def align(n, a):
    return (n + a - 1) // a * a


def u32(b, off):
    return struct.unpack_from("<I", b, off)[0]


def set_u32(b, off, val):
    struct.pack_into("<I", b, off, val)


def parse(img):
    hdr = img[:V4_FIXED_END]
    if hdr[:8] != MAGIC:
        raise ValueError("not vendor_boot")
    page = u32(hdr, PAGE_OFF)
    vr_size = u32(hdr, VR_SIZE_OFF)
    dtb_size = u32(hdr, DTB_SIZE_OFF)
    table_size = u32(hdr, TABLE_SIZE_OFF)
    bc_size = u32(hdr, BOOTCONFIG_SIZE_OFF)
    entries = u32(hdr, TABLE_NUM_OFF)
    esize = u32(hdr, TABLE_ENTRY_OFF)

    vr_off = align(page, page)  # header is padded to one page
    dtb_off = align(vr_off + vr_size, page)
    table_off = align(dtb_off + dtb_size, page)
    bc_off = align(table_off + table_size, page)
    return {
        "header": hdr,
        "page": page,
        "vr_size": vr_size,
        "vr_off": vr_off,
        "dtb_size": dtb_size,
        "dtb_off": dtb_off,
        "dtb": img[dtb_off:dtb_off + dtb_size],
        "table_size": table_size,
        "table_off": table_off,
        "table": img[table_off:table_off + table_size],
        "bc_size": bc_size,
        "bc_off": bc_off,
        "bootconfig": img[bc_off:bc_off + bc_size],
        "entries": entries,
        "entry_size": esize,
    }


LEGACY_MAGIC = struct.pack("<I", 0x184C2102)
LEGACY_BLOCK = 8 * 1024 * 1024  # 0x184C2102 implies 8 MiB blocks


def decompress_lz4_legacy(data):
    if data[:4] != LEGACY_MAGIC:
        raise ValueError("not lz4_legacy frame")
    out = bytearray()
    off = 4
    while off + 4 <= len(data):
        n = struct.unpack_from("<I", data, off)[0]
        off += 4
        if n == 0:
            break
        out += lz4.block.decompress(data[off:off + n], uncompressed_size=LEGACY_BLOCK)
        off += n
    return bytes(out)


def compress_lz4_legacy(raw, block=LEGACY_BLOCK):
    # high_compression/12 matches stock lz4_legacy density closely enough to
    # stay well inside the vendor_boot partition (fast mode is ~12 MB larger).
    out = bytearray(LEGACY_MAGIC)
    for i in range(0, len(raw), block):
        chunk = raw[i:i + block]
        c = lz4.block.compress(
            chunk, mode="high_compression", compression=12, store_size=False)
        out += struct.pack("<I", len(c))
        out += c
    out += struct.pack("<I", 0)
    return bytes(out)


def unpack(img_path, vr_path, dtb_path, table_path):
    img = open(img_path, "rb").read()
    m = parse(img)
    open(vr_path, "wb").write(img[m["vr_off"]:m["vr_off"] + m["vr_size"]])
    open(dtb_path, "wb").write(m["dtb"])
    open(table_path, "wb").write(m["table"])
    return m


def repack(orig_path, new_vr, out_path):
    img = open(orig_path, "rb").read()
    m = parse(img)
    page = m["page"]
    hdr = bytearray(m["header"])

    set_u32(hdr, VR_SIZE_OFF, len(new_vr))
    set_u32(hdr, DTB_SIZE_OFF, m["dtb_size"])
    set_u32(hdr, TABLE_SIZE_OFF, m["table_size"])
    set_u32(hdr, BOOTCONFIG_SIZE_OFF, m["bc_size"])

    # Update the single/multiple vendor ramdisk table entries: each entry is
    # ramdisk_size, ramdisk_offset, ramdisk_type, name[32], board_id[64].
    table = bytearray(m["table"])
    esize = m["entry_size"]
    for i in range(m["entries"]):
        off = i * esize
        if off + 8 > len(table):
            break
        set_u32(table, off, len(new_vr))
        set_u32(table, off + 4, 0)

    out = bytearray(hdr)
    out += b"\0" * (align(len(hdr), page) - len(hdr))
    out += new_vr
    out += b"\0" * (align(len(new_vr), page) - len(new_vr))
    out += m["dtb"]
    out += b"\0" * (align(len(m["dtb"]), page) - len(m["dtb"]))
    out += table
    out += b"\0" * (align(len(table), page) - len(table))
    out += m["bootconfig"]
    out += b"\0" * (align(len(m["bootconfig"]), page) - len(m["bootconfig"]))
    open(out_path, "wb").write(out)
    print("repack:", len(out), "bytes; vr", len(new_vr), "entries", m["entries"])
