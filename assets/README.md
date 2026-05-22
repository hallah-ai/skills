# Assets

Brand assets used by the Halai Skills repo.

| File | Purpose |
|---|---|
| `icon.svg` | Vector wordmark icon — preferred by marketplaces that accept SVG. |
| `icon.png` | Raster icon (101×100 PNG, 2.7 KB). Synced from the canonical Halai CDN copy. |
| `logo.png` | Wordmark logo. Currently identical to `icon.png`; replace with a wider wordmark if/when one is produced. |

The canonical hosted Halai icon lives at:

```
https://media.hallah.ai/cms/static/icon-h.png
```

If the brand changes, update three places in lockstep:

1. The CDN file at the URL above.
2. `assets/icon.png` and `assets/logo.png` in this repo.
3. `assets/icon.svg` (the vector fallback).

The `.claude-plugin/`, `.codex-plugin/`, and `.cursor-plugin/` manifests point at `./assets/icon.svg` and `./assets/logo.png` — keep those filenames stable so the marketplaces don't break on the next sync.
