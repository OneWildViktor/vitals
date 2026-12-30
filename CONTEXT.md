# Vitals - workspace map

One flow: `src/sysinfo.blood` samples `/proc` into `Snapshot` -> `src/main.blood` builds
`ProcGroup` rows, updates `AppState`, and draws Processes/Performance -> `blood build`
produces `./vitals`.

## Where things live

| Path | Contract | Job |
|---|---|---|
| `src/` | [src/CONTEXT.md](src/CONTEXT.md) | Blood app, `/proc` sampling, and tests |
| `scripts/` | [scripts/CONTEXT.md](scripts/CONTEXT.md) | Clang/wgpu toolchain staging and compiler wrapper |
| `_shared/` | [_shared/CONTEXT.md](_shared/CONTEXT.md) | Stable engineering references, loaded by task only |
| `assets/` | [assets/CONTEXT.md](assets/CONTEXT.md) | Vitals icon source (`icon.svg`) and 1024×1024 render (`icon.png`) |
| `_tools/` | — | `links.py` checks documentation links and contract inputs |
| `vendor/` | — | Pinned Blood `v0.0.25` workspace packages; do not modify |
| `README.md` | — | One-line product description |

## Inputs

- Reference (every run): `AGENTS.md` — task router
- Reference (every run): `_shared/commands.md` — exact build, test, lint, and check commands
- Reference (every run): `_shared/ui.md` — UI/state rules when editing `src/main.blood`
- Reference (every run): `_shared/sampling.md` — `/proc` and desktop-name rules when editing `src/sysinfo.blood`
- Reference (every run): `_shared/vendoring.md` — dependency and native-build constraints
- Reference (every run): `README.md` — product tagline

## Process

1. Route the task from `AGENTS.md`; read only the matching `_shared` reference.
2. Make changes under `src/` unless the task explicitly changes `scripts/`, manifests, or docs.
3. Run the check sequence in `_shared/commands.md` from the workspace root.
4. Update `README.md` or the relevant `CONTEXT.md`/`_shared` reference if a path, key, command, or public behavior changes.

## Outputs

- `src/*.blood` — application, sampler, and tests
- `vitals` — built executable at workspace root (ignored by git)

## Check

From the workspace root, the commands in `_shared/commands.md` must all pass:
`blood check .`, `blood test .`, `blood lint src/main.blood src/sysinfo.blood src/main_tests.blood src/sysinfo_tests.blood`,
and `blood build`. Also run `python3 -I _tools/links.py`; exit code 0 confirms every
documentation link and contract input path resolves.
