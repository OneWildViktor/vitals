# Commands and environment

Exact developer workflow for this workspace. Run every command from the workspace root.

## Inputs

- Reference (every run): `../scripts/CONTEXT.md` — toolchain staging and Clang wrapper contract
- Reference (every run): `../scripts/ui-clang`
- Reference (every run): `../scripts/setup-ui-toolchain.sh`

## Process

1. Put Blood on `PATH`, select the project's `v0.0.25` toolchain, and point native builds at the Clang wrapper:

   ```sh
   export PATH="$HOME/.blood/bin:$PATH"
   export BLOOD_TOOLCHAIN=0.0.25
   export BLOOD_CC="$PWD/scripts/ui-clang"
   ```

2. On a fresh checkout or when `vendor/ui/.toolchain` is missing, stage toolchain files:

   ```sh
   scripts/setup-ui-toolchain.sh
   ```

3. Run checks from the workspace root:

   ```sh
   blood check .
   blood test .
   blood lint src/main.blood src/sysinfo.blood src/main_tests.blood src/sysinfo_tests.blood
   blood build
   ```

4. Run the built app:

   ```sh
   ./vitals
   ```

5. Finish with `blood test . && blood check . && blood lint src/main.blood src/sysinfo.blood src/main_tests.blood src/sysinfo_tests.blood && blood build`.

## Outputs

- `../vitals` — built executable

## Check

All four verification commands above succeed: 21 tests pass (19 headless + 2 live `/proc`),
check is clean, lint reports 0 findings, and build produces `./vitals`.

## Notes and pitfalls

- Linux needs Wayland or X11 and `pkg/ui` desktop development libraries (Wayland, XCB,
  xkbcommon, FreeType, HarfBuzz, Fontconfig).
- This project targets Blood `v0.0.25` because its vendored `pkg/ui` packages are pinned to `v0.0.25`; the latest installed Blood is `v0.0.27` (`~/.blood/bin/blood`). `BLOOD_TOOLCHAIN=0.0.25` selects the compatible compiler for this workspace.
- Clang 23 and unpacked wgpu-native v29 live under `$HOME/.local/clang` and
  `$HOME/.local/wgpu-native`; override with `BLOOD_CLANG` / `WGPU_NATIVE_PREFIX`.
- Lint only our four files: workspace lint also scans `vendor/`. `blood test` exits 2 on zero matches.
- Do not run `blood pkg update`/`pkg lock` against `vendor/` without re-checking manifests;
  `package.lock` is empty.
- Build plumbing and vendoring constraints live in `vendoring.md`.
