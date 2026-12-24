"""Make a copy of Starscape.exe that runs at a widescreen size, e.g. Starscape_1280x720.exe.

Usage: python patch_widescreen.py [width height]     (default 1280 720)
Starscape.exe is only read. To undo, delete the generated Starscape_<W>x<H>.exe.
"""
import hashlib
import pathlib
import struct
import sys

BASE = 0x400000  # image base; in this exe, file offset == address - BASE
HERE = pathlib.Path(__file__).resolve().parent


def set_size(width, height):
    """mov dword [ecx+44h], width ; mov dword [ecx+48h], height"""
    return (b"\xc7\x41\x44" + struct.pack("<I", width) +
            b"\xc7\x41\x48" + struct.pack("<I", height))


def patches(width, height):
    # The two routines that force any other size back to 640x480 / 800x600.
    return [
        # (address, bytes expected there, length of region, replacement)
        (0x48B219, bytes.fromhex("8b514456"), 0x48B258 - 0x48B219,
         set_size(width, height) + b"\xc3"),
        (0x48F2EF, bytes.fromhex("8b4144ba80020000"), 0x48F31A - 0x48F2EF,
         set_size(width, height) + b"\xc6\x41\x58\x01\xc3"),
    ]


def main():
    width, height = map(int, sys.argv[1:3]) if len(sys.argv) > 2 else (1280, 720)
    data = bytearray((HERE / "Starscape.exe").read_bytes())
    for address, expected, length, code in patches(width, height):
        start = address - BASE
        if data[start:start + len(expected)] != expected:
            sys.exit(f"Starscape.exe differs from the expected version at {address:#x}")
        data[start:start + length] = code.ljust(length, b"\xcc")
    out = HERE / f"Starscape_{width}x{height}.exe"
    out.write_bytes(data)
    print(f"wrote {out.name} for {width}x{height}, sha256 {hashlib.sha256(data).hexdigest()[:16]}")


if __name__ == "__main__":
    main()
