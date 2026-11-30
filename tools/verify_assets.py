#!/usr/bin/env python3
"""Recheck manifest asset hashes and decode BLPs in memory, using local CASC only.

Optional audit tool, not a game/runtime dependency. Requires CascLib and Pillow.
No images are exported, game files modified, or CDN downloads requested.
"""
from pathlib import Path
import argparse
import ctypes as C
import hashlib
import io
import json

ROOT = Path(__file__).resolve().parent.parent


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--storage", required=True, type=Path, help="WoW directory containing Data and .build.info")
    parser.add_argument("--casclib", required=True, help="compiled CascLib shared library")
    args = parser.parse_args()
    from PIL import Image
    audit = json.loads((ROOT / "docs/evidence/audit-manifest.json").read_text())
    lines = (args.storage / ".build.info").read_text().splitlines()
    columns = [field.split("!")[0] for field in lines[0].split("|")]
    builds = [dict(zip(columns, line.split("|"))) for line in lines[1:] if line.strip()]
    active = [row["Version"] for row in builds if row.get("Active") == "1" and row.get("Product") == "wowf"]
    verified = {"1.60.1." + str(build) for build in audit["verifiedForeverBuilds"]}
    assert len(active) == 1 and active[0] in verified, "verify/audit the active Forever build first"
    library = C.CDLL(args.casclib)
    library.CascOpenStorage.argtypes = [C.c_char_p, C.c_uint32, C.POINTER(C.c_void_p)]
    library.CascOpenStorage.restype = C.c_bool
    library.CascOpenFile.argtypes = [C.c_void_p, C.c_void_p, C.c_uint32, C.c_uint32, C.POINTER(C.c_void_p)]
    library.CascOpenFile.restype = C.c_bool
    library.CascGetFileSize.argtypes = [C.c_void_p, C.c_void_p]
    library.CascGetFileSize.restype = C.c_uint32
    library.CascReadFile.argtypes = [C.c_void_p, C.c_void_p, C.c_uint32, C.POINTER(C.c_uint32)]
    library.CascReadFile.restype = C.c_bool
    library.CascCloseFile.argtypes = [C.c_void_p]
    library.CascCloseStorage.argtypes = [C.c_void_p]
    records = json.loads((ROOT / "docs/evidence/resources.json").read_text())
    storage = C.c_void_p()
    # Local storage, esES=0x80; file ID=3 and STRICT_DATA_CHECK=0x10.
    assert library.CascOpenStorage(str(args.storage).encode(), 0x80, C.byref(storage)), "cannot open local CASC"

    def read_file(query, flags):
        file = C.c_void_p()
        assert library.CascOpenFile(storage, query, 0x80, flags, C.byref(file)), "missing local asset"
        try:
            size = library.CascGetFileSize(file, None)
            assert 0 < size < 16 * 1024 * 1024, "unexpected asset size"
            buffer, read = C.create_string_buffer(size), C.c_uint32()
            assert library.CascReadFile(file, buffer, size, C.byref(read)) and read.value == size
            return buffer.raw[:size]
        finally:
            library.CascCloseFile(file)

    try:
        for key, record in sorted(records.items()):
            data = read_file(C.c_void_p(int(key)), 3 | 0x10)
            native_path = C.c_char_p(record["nativePath"].encode("ascii"))
            assert read_file(C.cast(native_path, C.c_void_p), 0x10) == data, "native path content differs: " + key
            assert data[:4] == b"BLP2" and hashlib.sha256(data).hexdigest() == record["sha256"], "asset differs: " + key
            with Image.open(io.BytesIO(data)) as image:
                image.load()
                assert image.size == (record["width"], record["height"])
            if record.get("retailCKey"):
                assert hashlib.md5(data).hexdigest() == record["retailCKey"], "retail CKey differs: " + key
    finally:
        library.CascCloseStorage(storage)
    comparisons = sum(bool(record.get("retailCKey")) for record in records.values())
    print("Local CASC: %d paths, hashes and BLP decodes match; %d retail CKeys match; no files exported" % (len(records), comparisons))


if __name__ == "__main__":
    main()
