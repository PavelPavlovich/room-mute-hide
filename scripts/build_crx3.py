#!/usr/bin/env python3
"""Create stable-identity CRX3 packages from browser ZIPs.

Requires CRX_PRIVATE_KEY_PEM_B64: base64-encoded PEM RSA private key.
Keep the same key in protected CI secrets for every release.
"""
import base64
import hashlib
import os
import struct
import zipfile
from pathlib import Path

from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding, rsa

ROOT = Path(__file__).resolve().parents[1]
DIST = ROOT / "dist"
TARGETS = ("chrome", "edge", "brave", "opera", "vivaldi", "yandex")


def varint(value: int) -> bytes:
    out = bytearray()
    while value > 0x7F:
        out.append((value & 0x7F) | 0x80)
        value >>= 7
    out.append(value)
    return bytes(out)


def field_bytes(number: int, value: bytes) -> bytes:
    return varint((number << 3) | 2) + varint(len(value)) + value


def extension_id(public_key_der: bytes) -> str:
    digest = hashlib.sha256(public_key_der).digest()[:16]
    return "".join(
        chr(ord("a") + (byte >> 4)) + chr(ord("a") + (byte & 15))
        for byte in digest
    )


def main() -> None:
    encoded = os.environ.get("CRX_PRIVATE_KEY_PEM_B64", "")
    if not encoded:
        raise SystemExit(
            "Missing CRX_PRIVATE_KEY_PEM_B64; refusing to create unsigned or unstable CRX packages."
        )
    try:
        pem = base64.b64decode(encoded, validate=True)
        private_key = serialization.load_pem_private_key(pem, password=None)
    except Exception as exc:
        raise SystemExit(f"CRX signing key is not valid base64-encoded PEM: {exc}")
    if not isinstance(private_key, rsa.RSAPrivateKey) or private_key.key_size < 2048:
        raise SystemExit("CRX3 requires an RSA private key of at least 2048 bits.")

    public_der = private_key.public_key().public_bytes(
        serialization.Encoding.DER,
        serialization.PublicFormat.SubjectPublicKeyInfo,
    )
    crx_id = hashlib.sha256(public_der).digest()[:16]
    signed_data = field_bytes(1, crx_id)

    # CRX3 protobuf: signed_header_data is field 10000; RSA proof is field 2.
    signed_header = field_bytes(10000, signed_data)
    signature_size = private_key.key_size // 8
    proof_placeholder = field_bytes(1, public_der) + field_bytes(2, b"\0" * signature_size)
    header_placeholder = signed_header + field_bytes(2, proof_placeholder)
    header_size = len(header_placeholder)
    signature_prefix = (
        b"CRX3 SignedData\0"
        + struct.pack("<I", header_size)
        + signed_header
    )

    for target in TARGETS:
        zip_path = DIST / f"room-mute-hide-{target}.zip"
        if not zip_path.is_file():
            raise SystemExit(f"Missing browser ZIP: {zip_path}")
        archive = zip_path.read_bytes()
        signature = private_key.sign(
            signature_prefix + archive,
            padding.PKCS1v15(),
            hashes.SHA256(),
        )
        proof = field_bytes(1, public_der) + field_bytes(2, signature)
        header = signed_header + field_bytes(2, proof)
        if len(header) != header_size:
            raise SystemExit("Internal CRX3 header length mismatch.")

        output = DIST / f"room-mute-hide-{target}.crx"
        output.write_bytes(
            b"Cr24" + struct.pack("<I", 3) + struct.pack("<I", len(header)) + header + archive
        )
        print(f"Signed {output.name}; extension ID {extension_id(public_der)}")


if __name__ == "__main__":
    main()
