#!/usr/bin/env python3
"""Self-test the CRX3 encoder with a disposable key; never exports the key."""
import base64
import os
import struct
import tempfile
import zipfile
from pathlib import Path

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding, rsa

from build_crx3 import DIST, TARGETS, main


def read_varint(data, offset):
    value = shift = 0
    while True:
        byte = data[offset]
        offset += 1
        value |= (byte & 0x7F) << shift
        if not byte & 0x80:
            return value, offset
        shift += 7


def fields(data):
    offset = 0
    while offset < len(data):
        tag, offset = read_varint(data, offset)
        length, offset = read_varint(data, offset)
        if tag & 7 != 2:
            raise AssertionError("Unexpected protobuf wire type")
        value = data[offset:offset + length]
        offset += length
        yield tag >> 3, value


def verify_package(path):
    raw = path.read_bytes()
    assert raw[:4] == b"Cr24"
    version, header_size = struct.unpack("<II", raw[4:12])
    assert version == 3
    header = raw[12:12 + header_size]
    archive = raw[12 + header_size:]
    top = list(fields(header))
    signed_header = next(value for number, value in top if number == 10000)
    proof = next(value for number, value in top if number == 2)
    proof_fields = list(fields(proof))
    public_der = next(value for number, value in proof_fields if number == 1)
    signature = next(value for number, value in proof_fields if number == 2)
    public_key = serialization.load_der_public_key(public_der)
    signed_input = b"CRX3 SignedData\0" + struct.pack("<I", header_size) + signed_header + archive
    public_key.verify(signature, signed_input, padding.PKCS1v15(), hashes.SHA256())
    with tempfile.NamedTemporaryFile(suffix=".zip") as temp:
        Path(temp.name).write_bytes(archive)
        with zipfile.ZipFile(temp.name) as zf:
            assert "manifest.json" in zf.namelist()


def main_test():
    original = DIST.exists()
    with tempfile.TemporaryDirectory() as temp_dir:
        temp_dist = Path(temp_dir)
        import build_crx3
        build_crx3.DIST = temp_dist
        key = rsa.generate_private_key(public_exponent=65537, key_size=2048)
        pem = key.private_bytes(
            serialization.Encoding.PEM,
            serialization.PrivateFormat.PKCS8,
            serialization.NoEncryption(),
        )
        os.environ["CRX_PRIVATE_KEY_PEM_B64"] = base64.b64encode(pem).decode("ascii")
        try:
            for target in TARGETS:
                with zipfile.ZipFile(temp_dist / f"room-mute-hide-{target}.zip", "w") as archive:
                    archive.writestr("manifest.json", '{"manifest_version":3,"name":"test","version":"1.0"}')
            main()
            for target in TARGETS:
                verify_package(temp_dist / f"room-mute-hide-{target}.crx")
        finally:
            os.environ.pop("CRX_PRIVATE_KEY_PEM_B64", None)
            build_crx3.DIST = DIST
    print("CRX3 self-test passed for all Chromium targets.")


if __name__ == "__main__":
    main_test()
