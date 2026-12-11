# slurm-j (`j`)

轻量、美观、零依赖的 Slurm 集群任务状态终端面板工具。

[English README](README.md)

## 特性

- **零外部依赖**：单文件可执行脚本，仅使用 Python 3 标准库（兼容 Python 3.6+，适用于各类离线/老旧登录节点）。
- **顶部概览卡片**：汇总当前 Running / Pending 任务数及活跃占用的 `CPU · GPU · RAM` 总量。
- **动态耗时进度条**：根据已运行时间与时间上限比例自动绿 → 橙 → 红变色；排队任务展示等待时长与原因。
- **始终可见工作目录**：常规/宽屏终端直接在表格最右侧显示 `WORKDIR`，窄屏自动在任务下方以 `↳` 副行展示；支持 `j -p` 显示完整路径。
- **近期任务历史 (`sacct`)**：默认展示过去 24 小时已结束任务（完成、失败与退出码、超时、OOM、取消）；当前空闲时自动回溯最近 7 天。
- **单任务详情卡片 (`j <JOBID>`)**：结合 `scontrol` 与 `sacct`，查看完整 `WorkDir`、`Command`、`StdOut`/`StdErr` 日志路径（含大小与更新时间）及 TRES 信息。
- **直接轮询读取 StdOut (`j -l <JOBID>`)**：默认每 5 秒重新 `stat`/`open` 读取任务的标准输出（可用 `-i SEC` 自定义秒数，`-e` 切到 `StdErr`），解决 GPFS / Lustre / NFS 等并行存储上 `tail -f` 因 `inotify` 失效而不更新的问题。
- **友好的实时刷新 (`j -w`)**：支持自动刷新并限制最小间隔，避免给 Slurm 调度器造成压力。

## 安装

```bash
git clone https://github.com/<your-username>/slurm-j.git
cd slurm-j
./install.sh
```

默认安装到 `~/.local/bin/j`，也支持自定义路径和命令名：

```bash
./install.sh --prefix ~/bin --name jobs
```

卸载：

```bash
./uninstall.sh
```

## 常用命令

```bash
j                # 默认视图：概览卡片 + 活跃队列 + 最近24h历史（含工作目录）
j 482190         # 查看单个任务完整详情（等价于 j -d 482190）
j -l 482190      # 直接读取并每 5 秒刷新该任务的 stdout（支持无 JobID 时自动选唯一运行中任务）
j -l 482190 -i 2 # 自定义每 2 秒刷新一次 stdout
j -l 482190 -e   # 读取并跟踪 stderr
j -l 482190 -N 80 -1  # 仅打印最后 80 行 stdout 后退出
j -q             # 仅查看当前活跃队列（不查 sacct，最快）
j -p             # 在每条任务下方显示完整未截断的工作目录路径
j -W             # 隐藏工作目录列
j -H 168         # 查看过去 7 天（168 小时）的历史任务
j -a             # 显示全部历史任务（不限制行数）
j -w             # 实时刷新模式（默认每 15 秒刷新）
j -u alice       # 查看指定用户的任务
```

## 环境变量配置

可在 `~/.bashrc` 或 `~/.zshrc` 中自定义外观与默认参数：

```bash
export J_CLUSTER="GPU-Cluster"   # 顶部标题显示的集群名（默认取 SLURM_CLUSTER_NAME 或主机名）
export J_COLOR="magenta"         # 主题色：cyan / magenta / blue / green / yellow
export J_HISTORY_HOURS=24        # 默认历史回溯小时数
export J_HISTORY_LIMIT=8         # 默认历史最大展示行数
export J_LOG_INTERVAL=5          # -l 默认 stdout 刷新秒数
export J_WATCH_INTERVAL=15       # -w 默认刷新秒数
export J_WATCH_MIN=10            # -w 最小刷新秒数
```

## 许可证

[MIT](LICENSE)
