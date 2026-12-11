#!/bin/sh
# Usage: ./add.sh <ota.zip> <url> <security_patch> <changelog>
# Writes <device>.json with the zip as the only entry.
set -e
zip=$1 url=$2 patch=$3 log=$4
[ -f "$zip" ] && [ -n "$url" ] || { echo "usage: $0 <ota.zip> <url> <security_patch> <changelog>" >&2; exit 1; }

meta=$(unzip -p "$zip" META-INF/com/android/metadata)
get() { printf '%s\n' "$meta" | sed -n "s/^$1=//p"; }

device=$(get pre-device)
datetime=$(get post-timestamp)
version=$(get post-build-incremental)
[ -n "$device" ] && [ -n "$datetime" ] || { echo "no OTA metadata in $zip" >&2; exit 1; }
unzip -l "$zip" payload.bin >/dev/null 2>&1 || { echo "$zip is not an A/B OTA (no payload.bin)" >&2; exit 1; }

size=$(wc -c < "$zip" | tr -d ' ')
sha=$(sha256sum "$zip" | cut -d' ' -f1)
esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

cat > "$device.json" <<JSON
{
  "response": [
    {
      "version": "$(esc "$version")",
      "datetime": $datetime,
      "filename": "$(basename "$zip")",
      "url": "$(esc "$url")",
      "size": $size,
      "sha256": "$sha",
      "security_patch": "$(esc "$patch")",
      "changelog": "$(esc "$log")"
    }
  ]
}
JSON
echo "wrote $device.json"
