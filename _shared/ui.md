# UI, state, and interaction reference

Stable rules for `src/main.blood` and its tests. Read with `../src/CONTEXT.md`.

## App state and grouping

- `main.blood` owns `AppState`, `Msg`, `Tab`/`SortKey`/`ResourceKind`/`SidebarTip`,
  `ProcGroup`, palette, grouping, Processes and Performance views, and placeholder view.
- `ProcGroup.key` is `a-<comm>` for Apps and `p-<pid>` for Background; `selected_key` and
  `confirm_key` use it.
- Apps are grouped by comm name with aggregated CPU/MEM/disk/threads, all PIDs, and
  `members: Vec<ProcessInfo>` for the expandable child list. Background processes are individual
  rows (count 1, no chevron).
- `ProcGroup.name` uses `ProcessInfo.app_name` when present (desktop `Name=`), falling back to
  comm; keys still use comm/pid. Filtering also matches the desktop name.
- `AppState.expanded_apps: Vec<str>` stores expanded `ProcGroup.key`s. Collapsed app rows show
  just `name`; expanded rows show `name (count)` and render `draw_child_row` (`sub-<key>-<pid>`)
  for each member. Only apps with `count > 1` render the clickable `expand` chevron;
  `Msg.ToggleExpand { key }` toggles membership.
- Performance state has `disk_histories`, `net_histories`, `core_histories`, `gpu_histories`,
  `perf_selected: ResourceKind` (`.Cpu`, `.Memory`, `.Gpu(i)`, `.Disk(i)`, `.Net(i)`),
  and `cpu_logical_view: bool`, synced by `sync_resource_histories` on every sample.
- Sidebar state: `sidebar_open` defaults **false** (56pt icon-only; expanded is 240pt),
  `hover_tip: SidebarTip`, `visible_tip: SidebarTip` (`.None`, `.Toggle`, `.Tab(tab)`).
- Palette helpers use one light theme for both tabs: sidebar `#f3f3f3`, content white, border
  `#e5e5e5`, accent `#0067c0`, teal heat-map `#55bcc8`, soft graph grid `#eeeeee`, blue plot
  `#0067c0`, memory purple, disk green, network orange, GPU teal. `c_graph_border`/
  `c_graph_grid`/`c_graph_blue` are modern gray/blue; keep Performance card styles aligned with
  Processes (white cards, `c_border`, 8pt radius).

## Blood / UI gotchas

- `main` uses `ui.app.Runner.open<Win, Msg>()` + `r.next(mut state, shell, draw, update)`;
  shell declares the window and `sh.every("refresh", std.time.millis(1000), Msg.Tick)` every
  turn. Initial window size is 1120×727, min 900×620, capacity 8192 (many grouped background
  rows). `update` takes `mut cmds: ui.Cmds<Msg>` for hover-tooltip timers (`Cmds.after`);
  the Runner closure forwards `mut cmds` and returns unit. `test_on` returns `cmds` for
  `input_with`.
- The app does not draw window chrome: no titlebar row/app icon/name/min/max/close buttons; the
  window title passed to `sh.window_with` is for the compositor.
- `draw` is pure/repeatable; state is immutable there. `v.width()` is read for column/graph
  sizing and marks resize rebuilds.
- `Msg` is non-Copy (`Select { key: str }`, `FilterChanged { text: str }`); matched with `move`.
  `ResourceKind` is Copy+Eq; `Msg.SelectResource(kind)` drives the Performance detail pane and
  `Msg.ToggleCpuLogical` flips `cpu_logical_view`. CPU header has key `cpu-mode-toggle`; logical
  mode replaces the big graph with `core-scroll` / `core-row-<r>` / `core-<idx>` cells.
  GPU tile/keys: `res-gpu-<i>`, detail `gpu-graph-box`; Network labels use `Wi-Fi`/`Ethernet`
  from `NetStat.is_wifi`.
- Root is a `v.stack("root", ...)`: its `shell` column holds `body` (`sidebar` + `side-rule` +
  `content`) starting at the window's content origin, and an overlay `nav-toast-layer`/
  `nav-toast` drawn on top when `visible_tip` is non-empty. Both tabs render in this same shell;
  no custom title bar, menu bar, top tab strip, or footer exists. Processes paths are
  `root/shell/body/content/processes`; Performance paths are
  `root/shell/body/content/performance/perf-toolbar` and `.../perf-body` containing
  `perf-resources`/`res-scroll`/`res-cpu|res-memory|res-gpu-<i>|res-disk-<i>|res-net-<i>`
  and `perf-detail`/`perf-detail-scroll`. Switch tabs via sidebar `nav-*` or `sidebar-toggle`.
- Performance layout: `RES_PANE_W = 204`; right detail receives
  `right_w = vw - sidebar_width(s) - 49.0 - RES_PANE_W - 12.0 - 8.0` (content padding, rule, gap,
  scrollbar allowance) and canvases use `graph_w = right_w - 24.0` to stay inside the card's
  border/padding. Detail functions: `draw_cpu_detail` (with `draw_cpu_header` +
  `draw_core_grid`; toggle key `cpu-mode-toggle`, grid key `core-scroll`/`core-row-<r>`/`core-<idx>`),
  `draw_memory_detail`, `draw_gpu_detail`, `draw_disk_detail`, `draw_net_detail`; shared
  `draw_graph_box`/`draw_plot` and `draw_mini_graph`. `stats_two_col` lays stats side by side
  at `right_w >= 580` (left 300pt) and stacks them below at narrower widths; the whole detail
  body is inside `perf-detail-scroll`, so min-size windows scroll instead of overlapping. Plots
  stretch current history across the full width when fewer than 60 samples exist, then scroll.
- Sidebar collapse + toast: `draw_sidebar` renders `sidebar_toggle` + `nav_item`; `nav_item`
  attaches `v.on_input` **after** closing the row (calling it inside an open row before any
  child is a no-op; `mark_input_last` needs `last_closed`). InputKind `.Move` sends
  `Msg.NavHover(tip)` and `.Leave` sends `Msg.NavLeave(tip)`; `update` dedups hover, schedules
  `Msg.NavTipShow(tip)` via `cmds.after(650ms)`, and only allows tips for collapsed tabs or
  the toggle. `draw_nav_toast` draws a dark non-blocking overlay at `sidebar_width(s)+10` and
  `sidebar_tip_top(...)` (offsets assume body starts at y=0); tooltips use action text (`Show Processes`,
  `Expand sidebar`, etc.). Content width calculations must use `sidebar_width(s)` (56 or 240),
  never `SIDEBAR_W` directly.
- Processes table: fixed metric widths (`W_STATUS/W_CPU/W_MEM/W_DISK/W_NET`) plus computed
  `name_w`/`name_text_w`; keep total widths within the 900pt min window. Name cells use a
  clipping `name_cell_st` and `name_ink` with `skip_text_measure: true` on a fixed-size
  `text_box` so long names never wrap and fail `ContentOverflow` lint. App rows get chevrons;
  background rows keep the same left indent.
- Heat-map cells: `heat_bg(norm)` / `metric_cell`; CPU normalized by 15%, memory by 2000 MB,
  disk by 1000 KiB/s, network always 0. Values are real aggregates for Apps and single-process
  values for Background.
- Header: `name_header`, `status_header`, `metric_header`; metric header shows live system
  totals above labels and sorts on click. Toolbar: `toolbar_button` (disabled styling when
  `enabled=false`); filter field is hidden until `/` (`ToggleFilter`) or filter text exists.
- Dialog: `ui.kit.dialog` with `.Light`; `confirm_key`/`confirm_name`; End task kills every PID
  in the group with SIGTERM (15). Never test against the test process.
- Sidebar placeholders (`draw_placeholder`) exist for tabs beyond Processes/Performance.
- Tests that mutate state outside a message must call `w.invalidate()` before `w.step_with`.
  After a click that changes available actions (e.g. selecting a row enables End task), call
  `w.step_with` before clicking the newly enabled control.
- Layout lint must stay 0 at default and minimum sizes for both views; rerun after layout edits.
- Avoid `.clone()` on literals and 4+ adjacent `str` params (`blood lint`); group strings in
  small structs (e.g. `ResourceTileText`, `GraphLabels`). Plot functions take borrowed
  `Vec<f32>` histories; clone via `.clone()` when selecting among owned vectors.
- Canvas graph rule: `MAX_HISTORY == 60` gives 118 fill triangles (<128); do not exceed 65
  samples without splitting/dropping fill. Mini graphs draw only border+line strokes (~63),
  well under 256 strokes.

## Stable keys

`root`, `shell`, `body`, `sidebar`, `sidebar-toggle`, `nav-*`, `content`, `processes`,
`toolbar`, `filter`, `run-new-task`, `end-task`, `efficiency`, `view-menu`, `proc-scroll`,
`section-apps`, `section-bg`, row keys `grp-a-<name>` / `grp-p-<pid>`, child row keys
`sub-a-<name>-<pid>`, chevron key `expand` under `grp-*/name-cell`, `performance`,
`perf-toolbar`, `perf-body`, `perf-resources`, `res-scroll`, `perf-detail`,
`perf-detail-scroll`, `perf-title-row`, `cpu-mode-toggle`, `core-scroll`,
`nav-toast-layer`/`nav-toast`, `end-task-dialog`.

## Tests

- `src/main_tests.blood` — grouping/sorting/filtering, desktop name precedence, update
  messages, sidebar collapse/hover toast, headless `Scene` + `FakeShell` + `OutlineText`
  navigation/selection/resource-switching/dialog, and layout-lint at 1180×760 and 900×620
  (Processes with expanded apps plus Performance CPU, GPU, logical-processor, collapsed and
  expanded sidebar states).
- `src/sysinfo_tests.blood` — parser/formatter unit tests, desktop-entry resolution tests, and
  live `/proc` smoke tests.

## Check

`blood test .` passes 21 tests and layout lint stays 0 after UI/layout edits; run the full
sequence in `commands.md`.
