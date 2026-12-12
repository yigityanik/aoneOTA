#!/bin/sh
# Usage: ./add.sh <ota.zip> <version> [changelog]
# Writes <device>.json with the zip as the only entry. The zip must already be uploaded as an asset
# of the release tagged <version>; set URL=... to point somewhere else.
set -e
zip=$1 version=$2 log=$3
[ -f "$zip" ] && [ -n "$version" ] || { echo "usage: $0 <ota.zip> <version> [changelog]" >&2; exit 1; }

meta=$(unzip -p "$zip" META-INF/com/android/metadata)
get() { printf '%s\n' "$meta" | sed -n "s/^$1=//p"; }

device=$(get pre-device)
datetime=$(get post-timestamp)
patch=$(get post-security-patch-level)
[ -n "$device" ] && [ -n "$datetime" ] || { echo "no OTA metadata in $zip" >&2; exit 1; }
unzip -l "$zip" payload.bin >/dev/null 2>&1 || { echo "$zip is not an A/B OTA (no payload.bin)" >&2; exit 1; }

name=$(basename "$zip")
url=${URL:-https://github.com/yigityanik/aoneOTA/releases/download/$version/$name}
size=$(wc -c < "$zip" | tr -d ' ')
sha=$(sha256sum "$zip" | cut -d' ' -f1)
esc() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; }

cat > "$device.json" <<JSON
{
  "response": [
    {
      "version": "$(esc "$version")",
      "datetime": $datetime,
      "filename": "$(esc "$name")",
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
code=$(curl -sIL -o /dev/null -w '%{http_code}' "$url" 2>/dev/null || true)
[ "$code" = 200 ] || echo "warning: $url answers HTTP ${code:-?}; upload the release asset before pushing" >&2
