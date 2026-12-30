# scripts - native build plumbing

One job: stage Clang/wgpu-native inside the vendored `ui` package and wrap Clang for Blood's
native dependency build.

## Inputs

- Reference (every run): `ui-clang` — Clang wrapper passed through `BLOOD_CC`
- Reference (every run): `setup-ui-toolchain.sh` — stages headers and wgpu-native into `../vendor/ui/.toolchain`
- Working (this run): `../vendor/ui/.toolchain/` — staged toolchain copy (gitignored)
- Reference (every run): `../_shared/vendoring.md` — why staging must stay inside `vendor/ui`

Do NOT load: vendored package sources unless debugging native linking.

## Process

1. On a fresh checkout or when `../vendor/ui/.toolchain` is missing, run `scripts/setup-ui-toolchain.sh` from the workspace root.
2. Set `BLOOD_CC="$PWD/scripts/ui-clang"` before running Blood commands from `../_shared/commands.md`.
3. Keep `.toolchain` under `vendor/ui`; Blood rejects C dependency paths outside the package root.
4. Do not edit vendored package sources.

## Outputs

- `../vendor/ui/.toolchain/clang-resource/` — Clang resource headers
- `../vendor/ui/.toolchain/wgpu/` — wgpu-native headers and shared library
- `ui-clang` — wrapper pointing Clang at those staged paths

## Check

From the workspace root, `bash -n scripts/ui-clang scripts/setup-ui-toolchain.sh` exits 0, and
`blood check .` succeeds with `BLOOD_CC="$PWD/scripts/ui-clang"` after staging.
