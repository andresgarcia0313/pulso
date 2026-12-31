"""Arma recursos/pulso.ico a partir del SVG (necesita rsvg-convert)."""
import struct
import subprocess
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
LADOS = (16, 20, 24, 32, 48, 64, 256)

fotos = [subprocess.run(["rsvg-convert", "-w", str(n), RAIZ / "empaque/co.andres.Pulso.svg"],
                        check=True, capture_output=True).stdout for n in LADOS]
indice, sitio = b"", 6 + 16 * len(LADOS)
for lado, foto in zip(LADOS, fotos, strict=True):
    indice += struct.pack("<BBBBHHII", lado % 256, lado % 256, 0, 0, 1, 32, len(foto), sitio)
    sitio += len(foto)
(RAIZ / "interfaz/recursos/pulso.ico").write_bytes(struct.pack("<HHH", 0, 1, len(LADOS)) + indice + b"".join(fotos))
