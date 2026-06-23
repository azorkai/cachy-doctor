# cachy-doctor

**A CachyOS performance health checker. Find out, in one command, whether your CachyOS install is actually using the optimizations it ships with, and get a 0 to 100 score plus a one line fix for everything that is not tuned.**

[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-0.2.0-blue.svg)](https://github.com/azorkai/cachy-doctor/releases)
[![Shell: Bash](https://img.shields.io/badge/shell-bash-1f425f.svg)](https://www.gnu.org/software/bash/)
[![Platform: CachyOS / Arch Linux](https://img.shields.io/badge/platform-CachyOS%20%7C%20Arch-1793D1.svg)](https://cachyos.org)
[![Dependencies: none](https://img.shields.io/badge/dependencies-none-success.svg)](#requirements)

`cachy-doctor` is a fast, zero dependency Bash tool that audits your
[CachyOS](https://cachyos.org) (and most Arch Linux) system for performance.
It checks your kernel, CPU scheduler, optimized `x86-64-v3` / `x86-64-v4`
repositories, memory and swap tuning, btrfs mount options, the gaming stack and
general system hygiene, then prints a clear, color coded health score. It is
**read only**: it never changes anything, it only tells you the exact command to
run.

There is also an optional **KDE Plasma 6 panel widget** that keeps your score
live in the taskbar.

```
  cachy-doctor v0.2.0  CachyOS performance health  [profile: balanced]
  ███████████████████████░  99/100  (Excellent)
  35 ok · 3 warn · 0 fail · 11 info
  Kernel 100  Repos 100  Tuning 100  Memory/FS 100  Hygiene 90

  Kernel (100/100)
   ✔ CachyOS kernel             7.0.10-2-cachyos (CONFIG_CACHY, clang/LTO build)
   ✔ Tick rate (HZ)             CONFIG_HZ=1000 (responsive)
   ✔ Transparent HugePages      THP = always
  Repos (100/100)
   ✔ Repo tier vs CPU           CPU supports v3, v3 repos enabled (match)
   ℹ Optimized packages         1010/1362 installed pkgs from cachyos repos (~74%)
  Memory/FS (100/100)
   ✔ Btrfs compression          root mounted with compress=zstd:1
   ✔ zswap vs zram              zswap off (zram in use)
   ...
```

> Replace this block with a real screenshot (`docs/screenshot.png`) before
> publishing. A screenshot of a colorful score is the single best thing for
> sharing the project.

## Table of contents

- [Why cachy-doctor](#why-cachy-doctor)
- [Features](#features)
- [Install](#install)
- [Usage](#usage)
- [Profiles](#profiles)
- [What it checks](#what-it-checks)
- [KDE Plasma panel widget](#kde-plasma-panel-widget)
- [How the score works](#how-the-score-works)
- [Why the results are accurate](#why-the-results-are-accurate)
- [FAQ](#faq)
- [Requirements](#requirements)
- [Contributing](#contributing)
- [License](#license)

## Why cachy-doctor

CachyOS is one of the fastest Linux distributions because it ships a lot of
performance engineering out of the box: optimized kernels, microarchitecture
specific package repositories, the BORE and sched-ext schedulers, zram, tuned
sysctls, ananicy-cpp, btrfs with zstd compression and more.

The problem: **nothing tells you whether your machine is actually getting all of
it.** It is very common to install CachyOS and unknowingly leave performance on
the table, for example:

- running a **stock kernel** instead of `linux-cachyos`
- a CPU that supports **`x86-64-v4`** while only the **v3** repositories are enabled
- cachyos repositories sitting **below** `[core]`, so stock packages win
- **zram**, **ananicy-cpp** or **cachyos-settings** missing or inactive
- the wrong **I/O scheduler**, **Transparent HugePages** disabled, missing
  **lib32 Vulkan** drivers that silently break Proton games

`cachy-doctor` catches all of these in one second and tells you how to fix them.

## Features

- **One number you can act on**: a weighted 0 to 100 health score, plus per
  category sub scores.
- **49+ checks** across 7 categories (kernel, scheduler, repos, tuning, memory
  and filesystem, gaming and GPU, hygiene).
- **Profiles**: `balanced` (default), `gaming`, and `server`, each with a
  different weighting so the score matches how you use the machine.
- **Actionable fixes**: every warning comes with a copy paste command. Generate
  a full fix plan with `--fix`.
- **Read only and safe**: it inspects, it never modifies your system.
- **Zero dependencies**: pure Bash plus standard CachyOS tools. Single file.
- **Machine readable**: `--json` for scripting and for the panel widget.
- **Shareable**: `--share` prints a tidy summary block for forums and Reddit.
- **Trend tracking**: remembers your last score and shows the delta.
- **Live mode**: `--watch` refreshes continuously in the terminal.
- **KDE Plasma 6 widget**: your score, live, in the panel.

## Install

### Arch / CachyOS package (recommended)

```bash
git clone https://github.com/azorkai/cachy-doctor
cd cachy-doctor/packaging
makepkg -si
```

This installs the `cachy-doctor` command and the Plasma widget system wide.

### Quick local install (no root)

```bash
git clone https://github.com/azorkai/cachy-doctor
cd cachy-doctor
./install.sh
```

This puts the script in `~/.local/bin` and installs the Plasma widget for your
user.

### Single file, manual

```bash
sudo install -Dm755 cachy-doctor /usr/bin/cachy-doctor
cachy-doctor
```

## Usage

```text
cachy-doctor                  Pretty report (default)
cachy-doctor --profile gaming Score with a gaming oriented weighting
cachy-doctor --json           Machine readable output (used by the widget)
cachy-doctor --score          Print only the numeric score
cachy-doctor --share          Print a shareable summary block
cachy-doctor --fix            Print a copy paste fix plan (does not run it)
cachy-doctor --fix plan.sh    Write the fix plan to a file
cachy-doctor --watch [SEC]    Re-run continuously (default every 5s)
cachy-doctor --verbose        Also show skipped checks
cachy-doctor --no-color       Disable ANSI colors
cachy-doctor --help           Show help
```

## Profiles

The same machine can be tuned for different goals, so the score adapts:

| Profile    | Scores                                            | Use it when |
|------------|---------------------------------------------------|-------------|
| `balanced` | core checks only (default)                         | general desktop |
| `gaming`   | core checks plus the gaming and sched-ext checks  | you game on this machine |
| `server`   | core checks plus server oriented checks           | headless or server box |

Checks that are out of profile are still shown, tagged with their scope, but
they do not affect the score. Nothing is hidden, nothing is penalized unfairly.

## What it checks

| Category   | Checks |
|------------|--------|
| **Kernel** | CachyOS kernel (`CONFIG_CACHY` + Clang/LTO build), tick rate `HZ=1000`, full/dynamic preemption, Clang LTO, Transparent HugePages |
| **Scheduler** | active scheduler (sched-ext / BORE / EEVDF), scx tooling and a running gaming scheduler |
| **Repos** | CPU microarchitecture level (`v2`/`v3`/`v4`) vs enabled repo tier, repo priority order vs `[core]`, optimized package coverage, mirror freshness |
| **Tuning** | cachyos-settings, zram swap, swappiness, vfs_cache_pressure, I/O schedulers, CPU governor and pstate, ananicy-cpp, systemd-oomd, power-profiles-daemon, vm.max_map_count |
| **Memory / FS** | btrfs zstd compression, noatime, space_cache=v2, discard=async, /home compression, tmpfs on /tmp, fstrim.timer, zswap vs zram, THP shrinker, vm.dirty_bytes, page-cluster, compaction_proactiveness, KSM |
| **Gaming / GPU** | gamemode, MangoHud, ntsync, split lock mitigation, vendor specific Vulkan drivers (AMD RADV / Intel / NVIDIA + lib32), proton-cachyos, CPU mitigations status |
| **Hygiene** | CPU microcode loaded early, fallback kernel, NMI watchdog, failed systemd units, pending `.pacnew` merges, orphan packages, persistent journal, boot time, TCP congestion control, bootloader |

## KDE Plasma panel widget

The widget runs `cachy-doctor --json` on a timer and shows your score as a badge
in the panel. Click it for the full categorized report and a re-scan button.

Install it with the package or `install.sh`, then right click your panel, choose
**Add Widgets**, and search for **CachyOS Doctor**. In the widget settings you
can pick the refresh interval and the scoring profile.

## How the score works

Each scored check has a weight. `OK` earns the full weight, `WARN` earns half,
`FAIL` earns zero. `INFO` and `SKIP` checks, and checks outside the active
profile, never affect the score. The final score is the weighted percentage, and
each category gets its own sub score the same way.

This means the score reflects real, fixable configuration, not opinions. A
feature that is genuinely optional (for example a sched-ext gaming scheduler on a
desktop you do not game on) is reported as information, never as a penalty.

## Why the results are accurate

A lot of online "Arch tweak" advice is wrong or outdated. `cachy-doctor` was
built against the actual CachyOS sources and verified on real hardware:

- **It reads live runtime values, not config files.** For example swappiness is
  raised to 150 by a udev rule after sysctl runs, so grepping the file would
  report the wrong number.
- **It is hardware gated.** It will not complain about `amd_pstate` on a pre Zen 3
  CPU, about NVMe schedulers on a machine with no NVMe, or about NVIDIA drivers
  on an AMD GPU.
- **It is locale proof.** Package detection uses set intersection instead of
  grepping pacman output for an English word, so it works in any language.
- **It knows current defaults.** For example CachyOS moved the default NVMe I/O
  scheduler to `kyber`, does not enable BBR, and proves microcode via the kernel
  log rather than a `/boot` file (which does not exist on UKI/Limine setups).
- **It is honest about tradeoffs.** Disabling CPU mitigations or split lock
  detection is reported as information with the security tradeoff spelled out,
  never recommended blindly.

## FAQ

**Does cachy-doctor change my system?**
No. It is strictly read only. Even `--fix` only prints a plan for you to review.

**Does it work on plain Arch Linux or other Arch based distros?**
Mostly yes. CachyOS specific checks (cachyos repos, cachyos-settings, the
CachyOS kernel) will report as not present, which is accurate. The kernel,
memory, filesystem, gaming and hygiene checks are useful on any Arch system.

**Why is my score not 100?**
Open the report. Every non `OK` line explains what is suboptimal and gives the
fix. Run `cachy-doctor --fix` to get them all as a plan.

**Is a low gaming score bad if I do not game?**
No. Use the default `balanced` profile and gaming checks will not count.

**How do I get the score in my panel or status bar?**
Install the KDE Plasma widget (see above). For other panels (Waybar, polybar)
you can call `cachy-doctor --score` from a custom module.

## Requirements

- CachyOS or Arch Linux (most checks work on any modern Linux)
- `bash`, `coreutils`, `pacman`, `systemd` (all present by default)
- Optional: KDE Plasma 6 for the panel widget

## Contributing

Detection rules live in the `check_*` functions in the `cachy-doctor` script.
Each rule is a few lines: detect a value, classify it, then call
`add <category> <name> <status> <message> <weight> <fix> [scope]`. Pull requests
for new checks are welcome. Please cite a source (the CachyOS wiki or the
CachyOS-Settings repository) for the expected value, and prefer reading live
runtime state over config files.

## License

MIT. See [LICENSE](LICENSE).
