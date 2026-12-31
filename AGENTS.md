# Vitals

Linux desktop clone of Windows 11 Task Manager, written in Blood `v0.0.25` on `pkg/ui`.
The workspace builds `./vitals`; source and tests live under `src/`.

Read local `CONTEXT.md` first when starting, resuming, or handing off lead work. It is
gitignored in this public repo and holds scope, verification commands, handoff state, role
ownership, and model/effort policy.

## Where things live

| Path | What it holds |
|---|---|
| `CONTEXT.md` | Local lead context and handoff state (gitignored; read first when present) |
| `src/` | Blood app and tests; contract in `src/CONTEXT.md` |
| `scripts/` | Native build wrapper and toolchain staging; contract in `scripts/CONTEXT.md` |
| `_shared/` | Stable engineering references; index in `_shared/CONTEXT.md` |
| `assets/` | Vitals app icon source and rendered PNG; contract in `assets/CONTEXT.md` |
| `_tools/links.py` | Validates documentation links and contract input paths |
| `vendor/` | Pinned Blood `v0.0.25` packages; do not edit |
| `README.md` | Minimal product description, icon, and collapsed screenshots |
| `CHANGELOG.md` | Dated public release history; current version lives in `package.blood` |

## Route by task

| If | Read first | Then |
|---|---|---|
| Starting, resuming, or handing off lead work | `CONTEXT.md` | its roles, checks, and handoff state |
| Understanding the workspace | `CONTEXT.md` when present, then this file | the folder named there |
| Changing UI, state, grouping, Processes, Performance, or sidebar | `_shared/ui.md` | `src/CONTEXT.md` |
| Changing `/proc` sampling, metrics, `.desktop` names, or formatters | `_shared/sampling.md` | `src/CONTEXT.md` |
| Building, testing, linting, or fixing toolchain commands | `_shared/commands.md` | — |
| Touching vendored packages, native linking, or workspace members | `_shared/vendoring.md` | `scripts/CONTEXT.md` |

Do not draw custom window decorations: the compositor owns the window frame and controls.
