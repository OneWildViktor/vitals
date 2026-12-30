# assets - product branding

One job: hold static branding assets for Vitals.

## Inputs

- Working (this run): `icon.svg` — editable Glass Display icon source
- Reference (every run): `icon.png` — 1024×1024 full-bleed PNG rendered from `icon.svg`

## Process

1. Edit `icon.svg` for icon changes.
2. Render the PNG with `rsvg-convert -w 1024 -h 1024 icon.svg -o icon.png`.

## Outputs

- `icon.svg` — vector source
- `icon.png` — 1024×1024 iOS-style app icon

## Check

`file icon.png` reports a 1024×1024 PNG and `rsvg-convert -w 1024 -h 1024 icon.svg -o /tmp/vitals-icon-check.png` exits 0.
