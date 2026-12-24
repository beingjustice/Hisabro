"""Writes how to turn one version of the app file into the next.

    python3 tool/make_patch.py old.apk new.apk out.patch

Most parts of the file, such as Flutter itself, are the same in the next
version. The phone copies those from the app it already has and downloads only
the rest. lib/features/update/patch.dart puts the file together and compares
its sha256, so a mistake here can never install a broken app.

Format: "HSP1", then steps until the end, numbers big-endian:
  0, offset (4 bytes), length (4 bytes): copy from the old file
  1, length (4 bytes), bytes: these bytes
"""
import hashlib
import struct
import sys
import zipfile


def parts(path):
    """The compressed content of each file inside, as (offset, length)."""
    data = open(path, "rb").read()
    found = []
    with zipfile.ZipFile(path) as z:
        for i in z.infolist():
            name, extra = struct.unpack_from("<HH", data, i.header_offset + 26)
            start = i.header_offset + 30 + name + extra
            if i.compress_size >= 64:
                found.append((start, i.compress_size))
    return data, sorted(found)


def main(old_path, new_path, out_path):
    old, old_parts = parts(old_path)
    new, new_parts = parts(new_path)
    known = {hashlib.sha256(old[s : s + n]).digest(): s for s, n in old_parts}
    steps = [b"HSP1"]
    done = 0

    def literal(end):
        if end > done:
            steps.append(struct.pack(">BI", 1, end - done) + new[done:end])

    for start, length in new_parts:
        same = known.get(hashlib.sha256(new[start : start + length]).digest())
        if same is None:
            continue
        literal(start)
        steps.append(struct.pack(">BII", 0, same, length))
        done = start + length
    literal(len(new))
    with open(out_path, "wb") as f:
        f.write(b"".join(steps))


main(*sys.argv[1:])
