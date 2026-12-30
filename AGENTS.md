# Vitals

Linux desktop clone of Windows 11 Task Manager, written in Blood `v0.0.25` on `pkg/ui`.
The workspace builds `./vitals`; source and tests live under `src/`.

## Where things live

| Path | What it holds |
|---|---|
| `CONTEXT.md` | Workspace map, change flow, and folder routing |
| `src/` | Blood app and tests; contract in `src/CONTEXT.md` |
| `scripts/` | Native build wrapper and toolchain staging; contract in `scripts/CONTEXT.md` |
| `_shared/` | Stable engineering references; index in `_shared/CONTEXT.md` |
| `assets/` | Vitals app icon source and rendered PNG; contract in `assets/CONTEXT.md` |
| `_tools/links.py` | Validates documentation links and contract input paths |
| `vendor/` | Pinned Blood `v0.0.25` packages; do not edit |
| `README.md` | One-line product description |

## Route by task

| If | Read first | Then |
|---|---|---|
| Understanding the workspace | `CONTEXT.md` | the folder named there |
| Changing UI, state, grouping, Processes, Performance, or sidebar | `_shared/ui.md` | `src/CONTEXT.md` |
| Changing `/proc` sampling, metrics, `.desktop` names, or formatters | `_shared/sampling.md` | `src/CONTEXT.md` |
| Building, testing, linting, or fixing toolchain commands | `_shared/commands.md` | — |
| Touching vendored packages, native linking, or workspace members | `_shared/vendoring.md` | `scripts/CONTEXT.md` |

Do not draw custom window decorations: the compositor owns the window frame and controls.
