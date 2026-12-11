# slurm-j (`j`)

A clean, fast, zero-dependency Slurm job status dashboard for Linux HPC clusters.

[中文文档](README_zh.md)

```text
╭─ cluster-gpu · alice ─────────────────────────────────────────────────────────────────────────── 2026-05-12 14:22:10 ─╮
│  ● 2 Running   ◔ 1 Pending                       68 CPU · 4 GPU · 384G RAM                                   login-01 │
╰───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────╯

  ACTIVE QUEUE (3)
  JOBID      STATE   NAME               PART        RESOURCES     TIME / LIM    PROGRESS       NODE / INFO  WORKDIR
  ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
  482190     ● RUN   train-vit-l16      gpu-h100    32c·4×GPU·256G  3h12m / 12h  ━━╸─────  27%  gpu-node-04  …/runs/vit_l16
  482205     ● RUN   dft-relax-bulk     cpu-std     36c·128G       18m40s / 6h  ╸───────   5%  cpu-node-19  …/dft/bulk_relax
  482218     ◔ PD    md-nvt-300k        gpu-h100    16c·2×GPU·128G  -- / 24h    wait 6m12s     Resources    …/md/nvt_300k

  RECENT HISTORY · last 24h   ✓ 4  ✗ 1  ⊘ 1
  JOBID      STATE   NAME               PART        RESOURCES     ELAPSED       ENDED          NODE / EXIT  WORKDIR
  ───────────────────────────────────────────────────────────────────────────────────────────────────────────────────────
  481994     ✓ DONE  eval-checkpoint    gpu-h100    8c·1×GPU·64G   42m10s / 2h  1h ago 13:18   gpu-node-02  …/runs/vit_l16
  481951     ✗ FAIL  preprocess-shards  cpu-std     16c·64G        1m04s / 1h   2h ago 12:05   exit 1       …/data/shards
  481902     ⊘ CANC  smoke-test         debug       4c·1×GPU·32G   0s / 30m     3h ago 11:10   cancelled    …/sandbox/smoke
```

## Features

- **Zero external dependencies**: Single executable using only the Python 3 standard library (compatible with Python 3.6+ found on CentOS/Rocky/Alma/Ubuntu login nodes).
- **Cluster summary banner**: Running/Pending job counts and aggregated active CPU, GPU, and RAM usage at a glance.
- **Live progress bars**: Color-coded runtime progress (green → orange → red as wall-time approaches the limit) plus wait duration and pending reasons.
- **Working directory always visible**: Shows shortened `WORKDIR` inline on standard/wide terminals, automatically wraps onto a subtle `↳` sub-line on narrow screens, or displays full paths with `j -p`.
- **Recent job history (`sacct`)**: Displays recently completed, failed (with exit code), timed-out, OOM, and cancelled jobs right below the active queue — with automatic 7-day fallback when your queue is idle.
- **Single-job inspection card (`j <JOBID>`)**: Combines `scontrol` and `sacct` to show full `WorkDir`, `Command`, `StdOut`/`StdErr` paths (with file size and mtime), TRES, timestamps, and exit status.
- **Direct stdout live reader (`j -l <JOBID>`)**: Polls and re-opens the job's `StdOut` (or `StdErr` with `-e`) every 5s by default (`-i SEC` to customize), bypassing `inotify` limitations on parallel/network filesystems like GPFS, Lustre, and NFS where `tail -f` can stall.
- **Respectful watch mode (`j -w`)**: Auto-refreshes with a configurable minimum interval to stay friendly to shared Slurm controllers.

## Installation

Clone the repository and run the Bash installer:

```bash
git clone https://github.com/<your-username>/slurm-j.git
cd slurm-j
./install.sh
```

By default, `install.sh` installs to `~/.local/bin/j`. You can customize the directory or command name:

```bash
./install.sh --prefix ~/bin --name jobs
```

### Shell Completions (Optional)

**Bash** (add to `~/.bashrc`):
```bash
source /path/to/slurm-j/completions/j.bash
```

**Zsh** (add to `~/.zshrc`):
```zsh
fpath=(/path/to/slurm-j/completions $fpath)
autoload -Uz compinit && compinit
```

### Uninstall

```bash
./uninstall.sh
```

## Usage

```bash
j                # Active queue + recent 24h history with working directories
j 482190         # Full detail card for job 482190 (alias for: j -d 482190)
j -l 482190      # Live-follow job stdout directly (polls every 5s, GPFS/NFS-safe)
j -l 482190 -i 2 # Live-follow stdout with a custom 2s refresh interval
j -l 482190 -e   # Live-follow job stderr instead of stdout
j -l 482190 -N 80 -1  # Print last 80 lines once and exit
j -q             # Active queue only (skip sacct, fastest)
j -p             # Show full untruncated working directory under each job
j -W             # Hide working directory for ultra-compact tables
j -H 168         # Show recent history for the past 7 days (168 hours)
j -n 20          # Show up to 20 recent history rows
j -a             # Show all recent jobs without row limit
j -w             # Live watch mode (refresh every 15s)
j -w 30          # Live watch mode with 30s refresh interval
j -u alice       # Inspect another user's jobs
j --no-color     # Disable ANSI colors
```

## Configuration

Customize behavior via environment variables in your `~/.bashrc` or `~/.zshrc`:

| Variable | Default | Description |
| --- | --- | --- |
| `J_CLUSTER` | `$SLURM_CLUSTER_NAME` or hostname | Custom cluster label shown in the top banner |
| `J_COLOR` | `cyan` | Banner accent color (`cyan`, `magenta`, `blue`, `green`, `yellow`) |
| `J_HISTORY_HOURS` | `24` | Default `sacct` history lookback window in hours |
| `J_HISTORY_LIMIT` | `8` | Default maximum number of history rows shown |
| `J_LOG_INTERVAL` | `5` | Default stdout polling interval (seconds) for `j -l` |
| `J_WATCH_INTERVAL` | `15` | Default refresh interval (seconds) for `j -w` |
| `J_WATCH_MIN` | `5` | Minimum allowed watch interval (seconds) |
| `NO_COLOR` | unset | Disable ANSI color output when set ([no-color.org](https://no-color.org)) |

For example, if you work across multiple clusters, you can color-code each one in its `~/.bashrc`:

```bash
export J_CLUSTER="GPU-Cluster"
export J_COLOR="magenta"
```

## Requirements

- Linux / Unix environment with Slurm (`squeue`, `sacct`, `scontrol`)
- Python `>= 3.6` (standard library only; no `pip` packages needed)

## License

[MIT](LICENSE)
