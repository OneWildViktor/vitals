# Vendoring and native build plumbing

Stable rules for `vendor/`, `workspace.blood`, `package.blood`, and `scripts/`. Read with
`../scripts/CONTEXT.md` when changing build/package plumbing.

## Constraints

- Blood rejects modified fetched packages (hash-checked) and confines native C compilation of a
  dependency to that dependency's package root. Clang resource headers and wgpu-native live
  under `$HOME/.local` here, so they are staged into the vendored package.
- `vendor/` holds pinned Blood `v0.0.25` copies of `ui`, `ui.app`, `abi`, `color`, `gpu`,
  `motion`, `ui.authority`, `ui.doc`, `ui.handoff`, `ui.render_plan`, `ui.tokens`.
  `workspace.blood` lists them plus `.` as members.
- Vendored copies are trimmed: `*_tests.blood` removed; test batches and `verify` test dep
  removed from `vendor/ui/package.blood` and `vendor/abi/package.blood`; deps resolve as
  workspace members without `.Blood` sources.
- `vendor/ui/.toolchain/` (gitignored) holds Clang resource `include/` plus wgpu-native
  `include/` and `lib/libwgpu_native.so`, staged by `scripts/setup-ui-toolchain.sh`.
  `scripts/ui-clang` passes `-resource-dir`, include/lib paths, `-DUI_LINUX_HAS_WGPU=1`, and
  rpath; `$HOME/.local/clang/usr/lib` stays in `LD_LIBRARY_PATH`.
- Keep `.toolchain` inside `vendor/ui` (the C package root); do not move or symlink it outside,
  or Blood rejects clang's depfile paths as outside the package root.
- `package.blood` has `src: "src"`, `ffi: Ffi {}` and two workspace deps (`ui`, `ui.app`); local
  workspace deps cannot use `allow_callbacks`, so `blood_ui_live_relayout_cb` is omitted.
- The pinned `vendor/` packages target Blood `v0.0.25`; set `BLOOD_TOOLCHAIN=0.0.25` as shown in
  `commands.md` when building this workspace with a newer Blood default installed.
- Do not run `blood pkg update`/`pkg lock` against `vendor/` without re-checking manifests;
  `package.lock` is empty.

## Check

`bash -n scripts/ui-clang scripts/setup-ui-toolchain.sh` exits 0, and the full verification
sequence in `commands.md` passes after any plumbing change.
