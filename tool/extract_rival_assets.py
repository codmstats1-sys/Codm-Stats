#!/usr/bin/env python3
"""Extract the approved embedded RIVAL artwork into standalone Flutter assets.

The HTML is used only as a build-time source of the original bytes. Flutter
runtime code loads the generated WebP files and JSON manifest directly.
"""
from __future__ import annotations

import base64
import json
import re
from pathlib import Path

HTML = Path("index.html")
MAP_DIR = Path("assets/maps")
TROPHY_OUT = Path("assets/trophy_animation.webp")

def decode_data_uri(data_uri: str) -> tuple[bytes, str]:
    match = re.fullmatch(r"data:image/([a-zA-Z0-9.+-]+);base64,([A-Za-z0-9+/=\r\n]+)", data_uri)
    if not match:
        raise SystemExit("Unexpected embedded image data URI.")
    mime = match.group(1).lower()
    try:
        raw = base64.b64decode(re.sub(r"\s+", "", match.group(2)), validate=True)
    except Exception as exc:
        raise SystemExit(f"Invalid Base64 image payload: {exc}") from exc
    if len(raw) < 1000:
        raise SystemExit("Embedded image payload is unexpectedly small.")
    ext = "jpg" if mime in ("jpeg", "jpg") else "webp" if mime == "webp" else None
    if ext is None:
        raise SystemExit(f"Unsupported map image MIME type: {mime}")
    return raw, ext

def main() -> None:
    if not HTML.is_file():
        raise SystemExit("index.html build-time source is missing.")
    html = HTML.read_text(encoding="utf-8")

    trophy = re.search(
        r'class="premium-trophy-animation"[^>]*src="(data:image/webp;base64,[^"]+)"',
        html,
    )
    if not trophy:
        raise SystemExit("Could not locate the approved trophy animation in index.html.")
    trophy_bytes, trophy_ext = decode_data_uri(trophy.group(1))
    if trophy_ext != "webp":
        raise SystemExit("Trophy animation must remain WebP.")
    TROPHY_OUT.parent.mkdir(parents=True, exist_ok=True)
    TROPHY_OUT.write_bytes(trophy_bytes)

    declaration = html.find("var FOTOS_MAPAS=")
    if declaration < 0:
        raise SystemExit("Could not locate FOTOS_MAPAS in index.html.")
    object_start = html.find("{", declaration)
    object_end = html.find("};", object_start)
    if object_start < 0 or object_end < 0:
        raise SystemExit("FOTOS_MAPAS object is incomplete.")
    source = html[object_start:object_end + 1]
    pattern = re.compile(
        r'"([^"]+)"\s*:\s*"(data:image/[^;]+;base64,[^"]+)"',
        re.DOTALL,
    )
    MAP_DIR.mkdir(parents=True, exist_ok=True)
    manifest: dict[str, str] = {}
    for index, match in enumerate(pattern.finditer(source), start=1):
        name, data_uri = match.groups()
        raw, ext = decode_data_uri(data_uri)
        filename = f"map_{index:02d}.{ext}"
        (MAP_DIR / filename).write_bytes(raw)
        manifest[name.upper()] = f"assets/maps/{filename}"

    if len(manifest) != 14:
        raise SystemExit(
            f"Expected exactly 14 original map thumbnails; extracted {len(manifest)}."
        )
    (MAP_DIR / "maps_manifest.json").write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(
        f"Extracted {len(manifest)} original map thumbnails and "
        f"{len(trophy_bytes)} trophy-animation bytes without image recompression."
    )

if __name__ == "__main__":
    main()
