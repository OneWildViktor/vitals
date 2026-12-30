# Sampling, metrics, and desktop-name reference

Stable rules for `src/sysinfo.blood`. Read with `../src/CONTEXT.md`.

## `/proc` and system reads

- `sysinfo.blood` reads `/proc/stat`, `/proc/meminfo`, `/proc/loadavg`, `/proc/uptime` (integer
  and ms), `/proc/diskstats` (system `parse_disk_io_ms` plus per-device `read_disks` with I/O,
  sector/rate deltas, `/sys/block` model/rotational/size), `/proc/net/dev` (`read_nets` for
  non-loopback interfaces), `/proc/cpuinfo` (`read_cpuinfo_meta` for model, MHz, sockets, cores,
  virtualization, base speed), `/sys/devices/system/cpu/cpu0/cache/index*` (`cache_level_kb`
  → L1/L2/L3), and `/proc/sys/fs/file-nr` (handles).
- Per-process inputs: `/proc/<pid>/stat`, `cmdline`, `io` (`parse_proc_io`), `/proc/<pid>/maps`
  (`parse_proc_graphics_maps`), and `/proc` listing.
- `read_is_app` classifies GUI apps by mapped graphics libs and excludes known shell/system
  helpers (`is_system_gui_helper`); cached per PID in `Sampler.prev_app`. Sampler also retains
  `prev_disks`/`prev_nets`/`prev_core_total`/`prev_core_idle` for per-device/core deltas.
- `parse_core_times` reads `cpuN` lines into `Snapshot.core_pcts`; `parse_cpu_times` stays for
  the aggregate line. CPU temp comes from `/sys/class/hwmon` (`read_cpu_temp_c`).
- `.desktop` resolution (`parse_desktop_entry`, `resolve_desktop_app`, `load_desktop_apps`)
  scans XDG/user/system application directories and Flatpak exports, matching
  comm/cmdline/Exec/TryExec/StartupWMClass/file-name keys to fill `ProcessInfo.app_name`
  (empty fallback to comm).
- GPU metrics come from `nvidia-smi` (`read_gpus` → `parse_nvidia_smi`, `Snapshot.gpus`);
  `sample` and its callers need `std.sys.Process` in addition to `std.sys.Fs` and `std.sys.Env`.
- `NetStat.is_wifi` is derived from `/sys/class/net/<iface>/uevent` (`DEVTYPE=wlan`).
- `sanitize_text` strips C0/C1 controls from names/commands (no external terminal dependency).
- Formatters mirror Windows strings: `fmt_mem_mb` (`1,812.5 MB`), `fmt_disk_rate` (`0.2 MB/s`),
  `fmt_cpu_pct` (`0%` or `12.2%`), `fmt_ghz` (`1.26 GHz`), `fmt_uptime_clock` (`0:03:31:09`),
  `fmt_kbps` (`8.0 Kbps`), `fmt_gpu_gib` (`1.47 GiB`), `fmt_watts` (`29.5 W`), `fmt_mhz`
  (`487 MHz`), `fmt_gib`.

## Limits and data sources

- Process CPU/RSS/disk rates are delta-based; the first frame after launch shows 0 values until
  the next sample.
- Apps are detected by mapped graphics libraries (`libwayland-client`, `libX11`, `libgtk`,
  `libQt`, etc.) and cached per PID; common desktop-shell helpers are excluded. Background
  processes are individual entries, matching Windows Task Manager.
- Per-process network bytes need privileged kernel tracing, so Network shows `0 Mbps` (system
  total `0%`) for now.
- Disk column uses `/proc/<pid>/io` read/write byte deltas; system Disk % and Performance disk
  tiles use whole-device `/proc/diskstats` I/O-time and sector deltas.
- Performance CPU metadata comes from `/proc/cpuinfo`, `/proc/stat` per-`cpuN` lines,
  `/sys/class/hwmon` (temperature), `/sys/devices/system/cpu/cpu0/cache`,
  `/sys/devices/system/cpu/cpu0/cpufreq`, and `/proc/sys/fs/file-nr`. When the CPU model has no
  `@ frequency`, Base speed falls back to the maximum advertised frequency. CPU package power is
  shown as `N/A` when RAPL is not readable by the user.
- GPU tiles/detail run `nvidia-smi --query-gpu=...`; machines without `nvidia-smi` simply show no
  GPU tile. TX/RX PCIe rates are shown as `N/A` because `nvidia-smi` does not expose them here.
- Network tiles read `/proc/net/dev` throughput deltas and classify interfaces as Wi-Fi or
  Ethernet from `/sys/class/net/<iface>/uevent` (`DEVTYPE=wlan`). Windows drive letters and
  adapter friendly names are not available, so Linux device/interface names are shown.
- End task sends `SIGTERM` to the selected group's PIDs; it does not kill descendants outside
  the group.
- Performance graphs keep the last 60 samples (118 fill triangles, inside `pkg/ui`'s
  128-triangle canvas limit).

## Check

`blood test .` passes the parser/formatter/desktop tests and the live `/proc` smoke tests; see
`commands.md` for the full verification sequence.
