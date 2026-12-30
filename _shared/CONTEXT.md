# _shared - stable engineering references

One job: hold rules and reference material that stay stable across changes, so each task loads
only the one reference it needs.

## Inputs

- Reference (every run): `commands.md` — environment, toolchain staging, build/test/lint commands
- Reference (every run): `ui.md` — `src/main.blood` state, grouping, views, keys, UI gotchas
- Reference (every run): `sampling.md` — `src/sysinfo.blood` `/proc` readers, `.desktop` names, limits
- Reference (every run): `vendoring.md` — vendored packages and native build plumbing

Do NOT load: other `_shared` files by default, or `../vendor/` source unless dependency or native-link work requires it.

## Process

1. Pick the single reference matching the current task from `../AGENTS.md`.
2. Follow its constraints together with `../src/CONTEXT.md`.
3. If a stable rule changes, update its one home here or in the owning `CONTEXT.md`.

## Outputs

- Reference documents only; no generated run artifacts.

## Check

`python3 -I _tools/links.py` from the workspace root exits 0, confirming every link and contract
input path in `_shared/` resolves.
