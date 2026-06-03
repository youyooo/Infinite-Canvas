#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")"

PYTHON_BIN="${PYTHON_BIN:-.venv/bin/python}"
PYINSTALLER_BIN="${PYINSTALLER_BIN:-.venv/bin/pyinstaller}"
APP_NAME="Infinite-Canvas"
DMG_PATH="dist/${APP_NAME}-macOS.dmg"
ICON_PATH=".venv/lib/python3.13/site-packages/PyInstaller/bootloader/images/icon-windowed.icns"

if [ ! -x "$PYTHON_BIN" ]; then
  PYTHON_BIN="python3"
fi

if [ ! -x "$PYINSTALLER_BIN" ]; then
  "$PYTHON_BIN" -m pip install pyinstaller
  PYINSTALLER_BIN="$PYTHON_BIN -m PyInstaller"
fi

ICON_PATH="$("$PYTHON_BIN" - <<'PY'
from pathlib import Path
import PyInstaller

path = Path(PyInstaller.__file__).resolve().parent / "bootloader" / "images" / "icon-windowed.icns"
print(path if path.exists() else "")
PY
)"

"$PYTHON_BIN" - <<'PY'
import importlib.util
import subprocess
import sys

missing = [
    package
    for package, module in {
        "pywebview": "webview",
        "fastapi": "fastapi",
        "uvicorn": "uvicorn",
        "requests": "requests",
        "pydantic": "pydantic",
        "python-multipart": "multipart",
        "httpx": "httpx",
        "pillow": "PIL",
    }.items()
    if importlib.util.find_spec(module) is None
]

if missing:
    subprocess.check_call([sys.executable, "-m", "pip", "install", *missing])
PY

rm -rf "build/${APP_NAME}" "dist/${APP_NAME}" "dist/${APP_NAME}.app" "$DMG_PATH"

PYINSTALLER_CMD=("$PYINSTALLER_BIN")
if [ "$PYINSTALLER_BIN" != ".venv/bin/pyinstaller" ] && [ "$PYINSTALLER_BIN" != "pyinstaller" ]; then
  read -r -a PYINSTALLER_CMD <<< "$PYINSTALLER_BIN"
fi

PYINSTALLER_ARGS=(
  --noconfirm \
  --clean \
  --windowed \
  --onedir \
  --name "$APP_NAME" \
)

if [ -n "$ICON_PATH" ]; then
  PYINSTALLER_ARGS+=(--icon "$ICON_PATH")
fi

PYINSTALLER_ARGS+=(
  --add-data "static:static" \
  --add-data "workflows:workflows" \
  --add-data "packages:packages" \
  --add-data "VERSION:." \
  --add-data "data/api_providers.json:data" \
  --add-data "data/asset_library.json:data" \
  --add-data "data/prompt_libraries.json:data" \
  --add-data "data/gpt_image_prompts.json:data" \
  desktop_launcher.py
)

"${PYINSTALLER_CMD[@]}" "${PYINSTALLER_ARGS[@]}"

hdiutil create \
  -volname "$APP_NAME" \
  -srcfolder "dist/${APP_NAME}.app" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

echo "Built dist/${APP_NAME}.app"
echo "Built $DMG_PATH"
