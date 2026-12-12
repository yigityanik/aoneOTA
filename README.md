# aoneOTA

OTA manifests for AndroidOneExperience. Both erescue and UpdaterApp read
`<device>.json` from here through `ro.erescue.ota_url`:

```
https://raw.githubusercontent.com/yigityanik/aoneOTA/main/{device}.json
```

`{device}` is `ro.product.device`, e.g. `GM9PRO_sprout`.

## Format

```json
{
  "response": [
    {
      "version": "R.9PR.1211.A-s",
      "datetime": 1765411200,
      "filename": "aone-R.9PR.1211.A-s-GM9PRO_sprout-ota.zip",
      "url": "https://.../aone-R.9PR.1211.A-s-GM9PRO_sprout-ota.zip",
      "size": 1331691520,
      "sha256": "…",
      "security_patch": "2026-12-01",
      "changelog": "…"
    }
  ]
}
```

| Field | Used by | Notes |
| --- | --- | --- |
| `version` | both | Shown as the version. |
| `datetime` | both | `ro.build.date.utc` of the new build. UpdaterApp offers the entry only when this is newer than the running build. The newest entry wins. |
| `url` | both | Direct link to the full A/B OTA zip. The server must answer HTTP range requests (GitHub release assets do). |
| `size` | both | Bytes. Optional, read from the server when missing. |
| `sha256` | erescue | Checked after download in recovery. UpdaterApp relies on the payload's own signature instead. |
| `security_patch` | UpdaterApp | `YYYY-MM-DD`. Optional. |
| `changelog` | UpdaterApp | Plain text. Optional. |
| `filename` | erescue | Optional, taken from the URL when missing. |

An empty `response` means no update.

## Releasing

1. Upload the OTA zip as an asset of a release tagged with the version, e.g. `R.9PR.1220.A-s`.
2. `./add.sh out/…-release.zip R.9PR.1220.A-s "Değişiklik notları"`
   reads device, datetime and security patch from the zip's metadata, points `url` at the
   release asset (override with `URL=…`) and writes `<device>.json`. The version is the Android One
   Experience version (`androidone.experience.device.version`), not the build incremental.
3. Commit and push. Devices pick it up on the next check.

`example.json` shows a filled-in entry.
