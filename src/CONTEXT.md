# src - Blood application and tests

One job: implement `/proc` sampling in `sysinfo.blood`, UI/state/grouping in `main.blood`, and
keep their tests alongside.

## Inputs

- Working (this run): `main.blood` — app state, messages, grouping, Processes/Performance views, placeholder views, dialog
- Working (this run): `sysinfo.blood` — `/proc` parsers/samplers, `.desktop` names, formatters
- Working (this run): `main_tests.blood` — grouping, state, headless UI, layout-lint tests
- Working (this run): `sysinfo_tests.blood` — parser/formatter and live `/proc` tests
- Reference (every run): `../_shared/ui.md` — UI/state contracts and Blood gotchas
- Reference (every run): `../_shared/sampling.md` — sampling and desktop-resolution reference
- Reference (every run): `../_shared/commands.md` — exact verification commands
- Reference (every run): `../_shared/vendoring.md` — dependency/native-build constraints

Do NOT load: `../vendor/` sources unless the task changes dependencies or native build plumbing; do not load the whole `_shared/` folder when one reference answers the task.

## Process

1. Read the matching `_shared` reference named by `AGENTS.md` before editing.
2. Keep `sysinfo.blood` service-explicit; callers needing `sample`, `refresh_data`, `init_state`, or `update` must hold the required `std.sys.Fs`, `std.sys.Process`, and `std.sys.Env` services.
3. Keep `draw` pure and repeatable; keep stable view keys and layout-lint coverage described in `../_shared/ui.md`.
4. Do not add custom window decorations; the compositor owns window chrome.
5. If a public path, command, or contract key changes, update `../package.blood`, `../README.md`, and the owning docs in the same change.

## Outputs

- `main.blood` — `AppState`, `Msg`, `ProcGroup`, grouping, Processes and Performance views
- `sysinfo.blood` — `Snapshot` sampler, parsers, formatters, desktop-entry resolution
- `main_tests.blood` — headless navigation/selection/dialog and layout-lint tests
- `sysinfo_tests.blood` — parser/formatter unit tests and live `/proc` smoke tests
- `../vitals` — built executable (ignored)

## Check

From the workspace root, with the environment from `../_shared/commands.md`, run:

`blood check . && blood test . && blood lint src/main.blood src/sysinfo.blood src/main_tests.blood src/sysinfo_tests.blood && blood build`

Expect 21 tests passing, 0 lint findings, and 0 layout-lint findings at default and minimum
window sizes.
