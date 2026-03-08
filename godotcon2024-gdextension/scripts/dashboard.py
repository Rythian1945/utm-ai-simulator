#!/usr/bin/env python3
"""Simple local dashboard for watching synced simulation outputs.

Usage:
  python dashboard.py --images-dir ../runs --telemetry-path ../runs/latest/metrics.json

Point your browser to http://127.0.0.1:8765 (default port) and leave the
page open; it auto-refreshes every few seconds.
"""
from __future__ import annotations

import argparse
import base64
import http.server
import json
import mimetypes
import os
import socketserver
import time
from pathlib import Path
from typing import Dict, Iterable, Optional

IMAGE_EXTS = (".png", ".jpg", ".jpeg", ".webp")


def _latest_file(directory: Path, exts: Iterable[str]) -> Optional[Path]:
    if not directory.exists():
        return None
    newest: Optional[Path] = None
    newest_mtime = -1.0
    for ext in exts:
        for candidate in directory.rglob(f"*{ext}"):
            try:
                mtime = candidate.stat().st_mtime
            except FileNotFoundError:
                continue
            if mtime > newest_mtime:
                newest = candidate
                newest_mtime = mtime
    return newest


def _load_image_b64(image_path: Path) -> Optional[str]:
    try:
        payload = image_path.read_bytes()
    except (FileNotFoundError, PermissionError):
        return None
    encoded = base64.b64encode(payload).decode("ascii")
    mime, _ = mimetypes.guess_type(image_path.name)
    mime = mime or "image/png"
    return f"data:{mime};base64,{encoded}"


def _load_metrics(path: Optional[Path]) -> Dict[str, str]:
    if not path or not path.exists():
        return {}
    try:
        text = path.read_text().strip()
    except (FileNotFoundError, UnicodeDecodeError, PermissionError):
        return {}
    if not text:
        return {}
    try:
        data = json.loads(text)
        if isinstance(data, dict):
            return {str(k): str(v) for k, v in data.items()}
        if isinstance(data, list):
            return {str(idx): str(val) for idx, val in enumerate(data)}
    except json.JSONDecodeError:
        pass
    # Fallback: treat as plain text and expose last line
    last_line = text.splitlines()[-1]
    return {"raw": last_line}


def _render_page(config) -> str:
    images_dir = config.images_dir
    telemetry_path = config.telemetry_path

    latest_image = _latest_file(images_dir, IMAGE_EXTS)
    img_b64 = _load_image_b64(latest_image) if latest_image else None
    metrics = _load_metrics(telemetry_path)

    metric_rows = "\n".join(
        f"<tr><td>{key}</td><td>{value}</td></tr>" for key, value in sorted(metrics.items())
    ) or "<tr><td colspan=2>No telemetry yet</td></tr>"

    image_section = (
        f"<img src=\"{img_b64}\" alt=\"latest frame\" style=\"max-width:100%;height:auto;border:1px solid #333;border-radius:8px;\">"
        if img_b64
        else "<div style=\"padding:2rem;text-align:center;\">No images found yet.</div>"
    )

    refreshed_at = time.strftime("%Y-%m-%d %H:%M:%S", time.localtime())

    return f"""<!DOCTYPE html>
<html lang=\"en\">
<head>
  <meta charset=\"utf-8\">
  <meta http-equiv=\"refresh\" content=\"{config.refresh_seconds}\">
  <title>UTM Remote Run Dashboard</title>
  <style>
    body {{ font-family: 'Segoe UI', sans-serif; background:#0f172a; color:#e2e8f0; margin:0; padding:2rem; }}
    h1 {{ margin-top:0; }}
    table {{ border-collapse: collapse; width:100%; max-width:480px; margin-top:1rem; }}
    td {{ border:1px solid #1e293b; padding:0.5rem; }}
    th {{ text-align:left; border:1px solid #1e293b; padding:0.5rem; background:#1e293b; }}
    .grid {{ display:grid; grid-template-columns:2fr 1fr; gap:2rem; align-items:start; }}
    @media (max-width:900px) {{ .grid {{ grid-template-columns: 1fr; }} }}
  </style>
</head>
<body>
  <h1>UTM Remote Run Dashboard</h1>
  <p>Watching {images_dir} &middot; refreshed {refreshed_at}</p>
  <div class=\"grid\">
    <div>
      <h2>Latest Frame</h2>
      {image_section}
      <p style=\"font-size:0.9rem;color:#94a3b8;\">Source: {latest_image or '—'}</p>
    </div>
    <div>
      <h2>Telemetry</h2>
      <table>
        <tbody>
          {metric_rows}
        </tbody>
      </table>
    </div>
  </div>
</body>
</html>
"""


def _make_handler(config):
    class DashboardHandler(http.server.BaseHTTPRequestHandler):
        def do_GET(self):  # noqa: N802 (BaseHTTPRequestHandler naming)
            if self.path not in ("/", "/index.html"):
                self.send_error(404, "Not Found")
                return
            body = _render_page(config).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def log_message(self, format: str, *args):  # noqa: A003 (python builtins)
            # Keep console noise down; comment out to debug HTTP requests.
            return

    return DashboardHandler


def main():
    parser = argparse.ArgumentParser(description="Tiny dashboard for remote Godot runs.")
    parser.add_argument("--images-dir", type=Path, default=Path("../runs"), help="Directory to scan for PNG/JPEG frames.")
    parser.add_argument("--telemetry-path", type=Path, default=None, help="Optional telemetry file (JSON/CSV/plain).")
    parser.add_argument("--port", type=int, default=8765, help="Local port for the HTTP server.")
    parser.add_argument("--refresh-seconds", type=int, default=5, help="Browser auto-refresh interval.")
    args = parser.parse_args()

    args.images_dir = args.images_dir.expanduser().resolve()
    if args.telemetry_path:
        args.telemetry_path = args.telemetry_path.expanduser().resolve()

    Handler = _make_handler(args)
    with socketserver.TCPServer(("127.0.0.1", args.port), Handler) as httpd:
        print(f"Dashboard serving http://127.0.0.1:{args.port} (Ctrl+C to quit)")
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\nShutting down…")


if __name__ == "__main__":
    main()
