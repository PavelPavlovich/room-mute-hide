#!/usr/bin/env python3
"""Create stable-identity CRX3 packages from browser ZIPs.

Requires CRX_PRIVATE_KEY_PEM_B64: base64-encoded PEM RSA private key.
The same key must be retained for every release or the extension ID changes.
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
    return "".join(chr(ord("a") + (byte >> 4)) + chr(ord("a") + (byte & 15)) for byte in digest)


def main() -> None:
    encoded = os.environ.get("CRX_PRIVATE_KEY_PEM_B64", "")
    if not encoded:
        raise SystemExit("Missing CRX_PRIVATE_KEY_PEM_B64; refusing to create unsigned or unstable CRX packages.")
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
    archive_prefix = b"Cr24" + struct.pack("<I", 3)
    # Header contains the signed-data length and both proof fields.
    signed_header = field_bytes(1, signed_data)
    # The signature input includes the final header length; construct once with a placeholder
    # because the RSA signature has a fixed length for this key.
    signature_placeholder = b"\0" * (private_key.key_size // 8)
    proof_placeholder = field_bytes(1, public_der) + field_bytes(2, signature_placeholder)
    header_placeholder = signed_header + field_bytes(2, proof_placeholder)
    signature_input = b"CRX3 SignedData\0" + struct.pack("<I", len(header_placeholder)) + header_placeholder
    # CRX3 signs the archive bytes as well; build the per-package signature below.
    for target in TARGETS:
        zip_path = DIST / f"room-mute-hide-{target}.zip"
        if not zip_path.is_file():
            raise SystemExit(f"Missing browser ZIP: {zip_path}")
        archive = zip_path.read_bytes()
        signed_input = signature_prefix + archive
        signature = private_key.sign(signed_input, padding.PKCS1v15(), hashes.SHA256())
        proof = field_bytes(1, public_der) + field_bytes(2, signature)
        header = signed_header + field_bytes(2, proof)
        if len(header) != len(header_placeholder):
            raise SystemExit("Internal CRX3 header length mismatch.")
        output = DIST / f"room-mute-hide-{target}.crx"
        output.write_bytes(archive_prefix + struct.pack("<I", len(header)) + header + archive)
        print(f"Signed {output.name}; extension ID {extension_id(public_der)}")


if __name__ == "__main__":
    main()
