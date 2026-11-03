# Learn Linux 🐧

<div align="center">

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Linux Kernel](https://img.shields.io/badge/Linux_kernel-6.12_LTS+-FCC624.svg?logo=linux&logoColor=black)](https://www.kernel.org/)
[![CI](https://github.com/TheLearningHubOrg/learn-linux/actions/workflows/ci.yml/badge.svg)](https://github.com/TheLearningHubOrg/learn-linux/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/TheLearningHubOrg/learn-linux)](https://github.com/TheLearningHubOrg/learn-linux/releases)
[![Bash](https://img.shields.io/badge/Examples-Bash_5-4EAA25.svg?logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![systemd](https://img.shields.io/badge/Init-systemd-purple.svg)](https://systemd.io/)

**A hands-on path from your first shell command to staff-level Linux systems engineering and SRE work.**  
Kernel and boot, the filesystem hierarchy, permissions and sudo, processes and signals, pipes and Bash scripting, systemd, storage, networking, firewalls, SSH, memory management, containers and the interview questions that test all of it.

[Getting Started](#1-stage-1-kernel-boot-filesystem-hierarchy--the-shell) • [Permissions](#2-stage-2-permissions-ownership-users--sudo) • [Processes](#3-stage-3-processes-signals--job-control) • [Pipes & Scripting](#4-stage-4-streams-pipes-text-processing--bash-scripting) • [systemd & Storage](#5-stage-5-systemd-logging-scheduling--storage) • [Networking & SSH](#6-stage-6-networking-firewalls-ssh--kernel-tuning) • [Interview Prep](#7-stage-7-staff-linux-sre-interview-handbook--cheatsheet)

<br/>

<a href="https://www.buymeacoffee.com/manthanank">
  <img src="public/bmc-button.svg" alt="Buy Me A Coffee" width="180">
</a>

</div>

---

## 🗺️ 7-Stage Pedagogical Roadmap

```mermaid
flowchart LR
    S1["Stage 1: Kernel, Boot & Filesystem"] --> S2["Stage 2: Permissions & Users"]
    S2 --> S3["Stage 3: Processes & Signals"]
    S3 --> S4["Stage 4: Pipes & Bash Scripting"]
    S4 --> S5["Stage 5: systemd & Storage"]
    S5 --> S6["Stage 6: Networking & SSH"]
    S6 --> M["Masterclasses M1-M2"]
    M --> S7["Stage 7: Staff Interview Handbook"]
```

| Stage | Focus Domain | Core Concepts & Engineering Outcomes |
| :--- | :--- | :--- |
| **Stage 1** | **Kernel, Boot, Filesystem Hierarchy & the Shell** | Kernel vs user space and system calls, UEFI → GRUB → kernel → initramfs → `switch_root` → systemd, the FHS and merged `/usr`, inodes with hard and symbolic links, `type`/`command -v` and `PATH` lookup, globs vs `find -print0 \| xargs -0`. You can navigate any Linux box and explain where every file lives. |
| **Stage 2** | **Permissions, Ownership, Users & sudo** | The owner/group/other access check, octal and symbolic `chmod` (including `X`), setuid/setgid/sticky (`s`, `S`, `t`), `umask`, `/etc/passwd`, `/etc/shadow`, `/etc/group`, `visudo` and `sudoers.d`, `setfacl`/`getfacl` and the ACL mask, `setcap cap_net_bind_service`. You can lock down a shared server without `chmod 777`. |
| **Stage 3** | **Processes, Signals & Job Control** | `fork`/`execve`/`wait`, process states R/S/D/T/Z read from `/proc/PID/status`, `ps -o`, `pgrep`, `lsof`, SIGTERM vs SIGKILL vs SIGHUP, exit status 128+N, `trap` with `sleep & wait`, `nohup`/`disown`/`setsid`, `wait -n` and `xargs -P`, `nice`/`ionice`, `strace -c`. You can stop, reload and debug any process cleanly. |
| **Stage 4** | **Streams, Pipes, Text Processing & Bash Scripting** | File descriptors 0/1/2, `>`, `>>`, `2>&1`, `&>`, pipelines, `grep`, `sed`, `awk`, `sort \| uniq -c`, strict mode `set -euo pipefail`, `trap cleanup EXIT`, `getopts`. You can turn a log file into a report and write scripts that fail safely. |
| **Stage 5** | **systemd, Logging, Scheduling & Storage** | Units and targets, a hardened `.service` (`ProtectSystem=strict`, `NoNewPrivileges=`, `MemoryMax=`), `journalctl -u -p -b`, cron vs `.timer` with `Persistent=true`, LVM `pvcreate`/`vgcreate`/`lvextend`, inode exhaustion with `df -i`. You can run a service in production and grow its disk online. |
| **Stage 6** | **Networking, Firewalls, SSH & Kernel Tuning** | `ip addr`, `ip route`, `ss -tulpn`, `dig +trace`, Netfilter hooks and an `nftables` ruleset, Ed25519 keys and a hardened `sshd_config`, `sysctl.d` tuning, SELinux and eBPF, `vmstat`/`iostat` triage. You can expose a host safely and find why it is slow. |
| **Masterclasses** | **Memory management and the OOM killer; containers from namespaces and cgroups v2** | Page tables and the page cache, `oom_score_adj`, PID/NET/MNT/USER namespaces, `cgroup.procs` and `memory.max`. |
| **Stage 7** | **Staff Interview Handbook** | Interview Q&As grouped by core concepts, internals, architecture and live debugging scenarios, plus a one-page cheatsheet. |

---

## 🆕 Linux Versions, What's New & Migration

Linux is a kernel plus a userland chosen by a distribution, so "which version" has three answers: the kernel, the distribution release, and the versions of systemd, OpenSSH and the core utilities it ships. This guide targets kernel 6.12 LTS or newer and systemd 255 or newer, which covers Debian 13, Ubuntu 24.04 and later, RHEL 10 and current Fedora. Where an older release behaves differently, the section says so.

### V.1 Release Timeline

```mermaid
timeline
    title Kernel releases that change how this guide works
    section 4.5 (Mar 2016)
      cgroup v2 unified hierarchy : one tree for every controller
    section 5.6 (Mar 2020)
      /dev/random stops blocking : urandom and random behave the same once seeded
    section 6.1 LTS (Dec 2022)
      Rust support and MGLRU : first Rust code paths, better page reclaim
    section 6.6 LTS (Oct 2023)
      EEVDF scheduler : replaces CFS for normal tasks
    section 6.12 LTS (Nov 2024)
      sched_ext and PREEMPT_RT : BPF schedulers, real-time in mainline
    section Current stable
      New mainline every 9-10 weeks : stable point releases weekly
```

The kernel ships a new mainline release roughly every nine to ten weeks. One release per year becomes a long-term support (LTS) branch that receives fixes for several years, and distributions build their enterprise releases on those branches. Check the branch list and end-of-life dates on [kernel.org](https://www.kernel.org/category/releases.html) before you plan a fleet upgrade, because the projected dates change.

```bash
uname -r                        # running kernel, e.g. 6.12.48-1-amd64
cat /etc/os-release             # distribution name, version and codename
systemctl --version | head -n1  # systemd version
ssh -V                          # OpenSSH version (prints to stderr)
```

### V.2 Compatibility Matrix

| Distribution | Released | Standard support until | Kernel | systemd | Notes |
| --- | --- | --- | --- | --- | --- |
| Debian 12 "bookworm" | Jun 2023 | Jun 2026, LTS to Jun 2028 | 6.1 | 252 | Merged `/usr` by default, `nftables` backend for `iptables` |
| Debian 13 "trixie" | Aug 2025 | Aug 2028, LTS to 2030 | 6.12 | 257 | `/tmp` is a tmpfs by default |
| Ubuntu 22.04 LTS | Apr 2022 | Apr 2027 | 5.15 | 249 | cgroup v2 by default |
| Ubuntu 24.04 LTS | Apr 2024 | Apr 2029 | 6.8 | 255 | Baseline for most cloud images |
| Ubuntu 26.04 LTS | Apr 2026 | Apr 2031 | current at release | current at release | Ships `sudo-rs` and Rust coreutils (first done in 25.10) |
| RHEL 9 (Alma, Rocky) | May 2022 | May 2027, maintenance to 2032 | 5.14 | 252 | SELinux enforcing, `firewalld` over nftables |
| RHEL 10 (Alma, Rocky) | May 2025 | 2030, maintenance to 2035 | 6.12 | 257 | x86-64-v3 baseline CPU |
| Alpine 3.22 | May 2025 | May 2027 | 6.12 | none (OpenRC) | musl libc, BusyBox; used by the examples image with GNU tools added |

Two practical rules follow from the table. Containers share the host kernel, so `uname -r` inside a container reports the host's kernel and a container image cannot give you newer kernel features. And a feature in a kernel version is not available until your distribution ships that kernel or a backport, which is why RHEL 9 has features newer than its 5.14 version string suggests.

### V.3 What's New in Current Linux Systems

#### `ip` and `ss` replace `ifconfig`, `netstat` and `route`

The net-tools package is unmaintained and is not installed by default on most current distributions. `iproute2` talks to the kernel over netlink and shows everything, including secondary addresses that `ifconfig` hides.

```bash
# Before (net-tools)
ifconfig eth0
netstat -tulpn
route -n

# After (iproute2)
ip -brief addr show dev eth0
ss -tulpn
ip route show
```

#### nftables replaces the legacy iptables backend

Current distributions install `iptables-nft`, which accepts the old syntax but writes nftables rules. New rulesets should be written in nftables syntax directly, which handles IPv4 and IPv6 in one `inet` table and uses sets instead of one rule per port.

```bash
# Before: one rule per port, per address family
iptables  -A INPUT -p tcp --dport 22  -j ACCEPT
iptables  -A INPUT -p tcp --dport 443 -j ACCEPT
ip6tables -A INPUT -p tcp --dport 22  -j ACCEPT

# After: one rule, both families
nft add rule inet filter input tcp dport '{ 22, 443 }' accept
```

#### cgroup v2 only

systemd 258 removed support for the legacy cgroup v1 hierarchy, and every current distribution boots with the unified v2 tree. Tools and scripts that read per-controller paths break.

```bash
# Before (v1): one tree per controller
cat /sys/fs/cgroup/memory/mygroup/memory.limit_in_bytes

# After (v2): one tree, controller files side by side
stat -fc %T /sys/fs/cgroup            # prints cgroup2fs on a v2 system
cat /sys/fs/cgroup/system.slice/nginx.service/memory.max
```

#### EEVDF and sched_ext change scheduler tuning

Kernel 6.6 replaced the Completely Fair Scheduler's pick logic with EEVDF (Earliest Eligible Virtual Deadline First). Nice values still work the same way, but old CFS tunables such as `sched_latency_ns` and `sched_min_granularity_ns` are gone. Kernel 6.12 added `sched_ext`, which lets a BPF program act as the scheduler.

```bash
# Before (CFS era): tuning knobs under /proc/sys/kernel or debugfs
sysctl kernel.sched_min_granularity_ns

# After (EEVDF): adjust per-task weight with nice, or per-cgroup with cpu.weight
renice -n 5 -p 4242
echo 50 | sudo tee /sys/fs/cgroup/batch.slice/cpu.weight
```

#### `grep -E` and `grep -F` replace `egrep` and `fgrep`

GNU grep 3.8 made `egrep` and `fgrep` print a warning on every call. They will eventually go away.

```bash
# Before
egrep 'error|fatal' app.log

# After
grep -E 'error|fatal' app.log
```

#### systemd timers and `run0` replace older habits

Timers log to the journal, catch up after downtime with `Persistent=true`, and show their next run in `systemctl list-timers`. systemd 256 added `run0`, a sudo alternative that starts the command as a transient service instead of using a setuid binary.

```bash
# Before
sudo crontab -e        # 0 2 * * * /opt/scripts/backup.sh
sudo systemctl restart nginx

# After
systemctl list-timers backup.timer
run0 systemctl restart nginx
```

#### Rust rewrites of core tools on Ubuntu

Ubuntu 25.10 replaced `sudo` with `sudo-rs` and GNU coreutils with the Rust `uutils` implementation by default, and 26.04 LTS keeps that choice. Command-line flags are meant to be compatible, but scripts that depend on unusual GNU behaviour should be tested. The original `sudo` stays available as `sudo.ws`.

```bash
sudo --version | head -n1   # shows sudo-rs on Ubuntu 25.10 and later
ls --version | head -n1     # shows uutils or GNU coreutils
```

### V.4 Migration Guide (older releases → current stable)

Check what the host runs today before you change anything:

```bash
stat -fc %T /sys/fs/cgroup              # cgroup2fs means v2; tmpfs means v1 or hybrid
update-alternatives --display iptables  # Debian/Ubuntu: legacy or nft backend
ls /etc/init.d/                         # SysV scripts that still need unit files
crontab -l; ls /etc/cron.d/             # cron jobs to consider moving to timers
```

Translate an existing iptables ruleset to nftables and load it:

```bash
sudo iptables-save > rules.v4
iptables-restore-translate -f rules.v4 > rules.nft
sudo nft -c -f rules.nft                # -c checks syntax without loading
sudo nft -f rules.nft
sudo nft list ruleset > /etc/nftables.conf
sudo systemctl enable --now nftables
```

Upgrade a distribution in place:

```bash
# Debian 12 -> 13: point APT at trixie, upgrade in two steps
sudo sed -i 's/bookworm/trixie/g' /etc/apt/sources.list /etc/apt/sources.list.d/*
sudo apt update
sudo apt upgrade --without-new-pkgs
sudo apt full-upgrade

# Ubuntu LTS -> next LTS (offered once the first point release is out)
sudo do-release-upgrade

# RHEL 9 -> 10 (also AlmaLinux with its ELevate packages)
sudo dnf install leapp-upgrade
sudo leapp preupgrade        # read /var/log/leapp/leapp-report.txt first
sudo leapp upgrade
sudo reboot
```

Take a snapshot or a tested backup before any of these, and do it on one host before the fleet.

### V.5 Deprecations & Breaking Changes

| Version | Deprecated / removed | Replacement | What breaks and how to fix it |
| --- | --- | --- | --- |
| net-tools (unmaintained) | `ifconfig`, `netstat`, `route`, `arp` | `ip addr`, `ss`, `ip route`, `ip neigh` | `command not found` on fresh installs. Rewrite scripts with `ip -json` and `jq` for stable parsing. |
| GNU grep 3.8 | `egrep`, `fgrep` | `grep -E`, `grep -F` | Warning on stderr breaks scripts that treat any stderr as failure. |
| Kernel 4.12 | `net.ipv4.tcp_tw_recycle` | `net.ipv4.tcp_tw_reuse` | `sysctl: cannot stat /proc/sys/net/ipv4/tcp_tw_recycle`. Delete the line. |
| Kernel 5.6 | Blocking `/dev/random` | `/dev/urandom` or `getrandom()` | Nothing breaks; code that read `/dev/random` "for safety" no longer stalls. |
| Kernel 6.6 | CFS tunables (`sched_latency_ns` and friends) | `nice`, `cpu.weight`, `sched_ext` | Tuning scripts fail to write the sysctl. Remove them and use cgroup weights. |
| systemd 258 | cgroup v1 hierarchy | cgroup v2 | Old container runtimes and agents that hard-code `/sys/fs/cgroup/memory/` fail. Upgrade them. |
| systemd (being phased out) | SysV init scripts in `/etc/init.d` | Native `.service` units | The compatibility generator is deprecated; write a unit file for each script. |
| OpenSSH 7.6 | SSH protocol 1 and the `Protocol` option | Protocol 2 only | `Protocol 2` lines are ignored; remove them. |
| OpenSSH 9.0 | Legacy SCP wire protocol as default | SFTP under `scp` | Remote globs and some quoting behave differently. `scp -O` forces the old protocol. |
| OpenSSH 10.0 | DSA keys | Ed25519 keys | `ssh-dss` keys stop working. Generate `ssh-keygen -t ed25519`. |

---

## 📋 Table of Contents

- [🆕 Linux Versions, What's New & Migration](#-linux-versions-whats-new--migration)
- [1. Stage 1: Kernel, Boot, Filesystem Hierarchy & the Shell](#1-stage-1-kernel-boot-filesystem-hierarchy--the-shell)
  - [1.1 What Linux Is: Kernel vs Operating System](#11-what-linux-is-kernel-vs-operating-system)
  - [1.2 Distributions, Getting a Shell & Running the Examples](#12-distributions-getting-a-shell--running-the-examples)
  - [1.3 The Boot Sequence](#13-the-boot-sequence)
  - [1.4 The Filesystem Hierarchy Standard (FHS)](#14-the-filesystem-hierarchy-standard-fhs)
  - [1.5 Navigation & File Operations](#15-navigation--file-operations)
  - [1.6 Inodes, Hard Links & Symbolic Links](#16-inodes-hard-links--symbolic-links)
  - [1.7 The Shell: Command Lookup, Help & Quoting](#17-the-shell-command-lookup-help--quoting)
  - [1.8 Finding Files: Globs vs `find`](#18-finding-files-globs-vs-find)
  - [1.9 Inspecting Files and Disk Space](#19-inspecting-files-and-disk-space)
  - [1.10 Pitfalls](#110-pitfalls)
  - [1.11 Best Practices](#111-best-practices)
  - [1.12 Hands-on Exercise](#112-hands-on-exercise)
- [2. Stage 2: Permissions, Ownership, Users & sudo](#2-stage-2-permissions-ownership-users--sudo)
  - [2.1 The POSIX Permission Model](#21-the-posix-permission-model)
  - [2.2 Octal Notation and the 4-2-1 Rule](#22-octal-notation-and-the-4-2-1-rule)
  - [2.3 Symbolic `chmod`, `chown` and `chgrp`](#23-symbolic-chmod-chown-and-chgrp)
  - [2.4 Special Bits: setuid, setgid & Sticky](#24-special-bits-setuid-setgid--sticky)
  - [2.5 Permission Hardening Recipes](#25-permission-hardening-recipes)
  - [2.6 `umask` and Default Modes](#26-umask-and-default-modes)
  - [2.7 Users, Groups & the Account Databases](#27-users-groups--the-account-databases)
  - [2.8 `sudo` and Privilege Escalation](#28-sudo-and-privilege-escalation)
  - [2.9 POSIX Access Control Lists](#29-posix-access-control-lists)
  - [2.10 Linux Capabilities: Splitting Root](#210-linux-capabilities-splitting-root)
  - [2.11 Pitfalls](#211-pitfalls)
  - [2.12 Best Practices](#212-best-practices)
  - [2.13 Hands-on Exercise](#213-hands-on-exercise)
- [3. Stage 3: Processes, Signals & Job Control](#3-stage-3-processes-signals--job-control)
  - [3.1 The Process Lifecycle: `fork()`, `exec()` and `wait()`](#31-the-process-lifecycle-fork-exec-and-wait)
  - [3.2 Process States & `/proc`](#32-process-states--proc)
  - [3.3 Inspecting Processes: `ps`, `top`, `pgrep` & `lsof`](#33-inspecting-processes-ps-top-pgrep--lsof)
  - [3.4 Signals: SIGTERM vs SIGKILL vs SIGHUP](#34-signals-sigterm-vs-sigkill-vs-sighup)
  - [3.5 Exit Codes & 128+N](#35-exit-codes--128n)
  - [3.6 Handling Signals in Bash with `trap`](#36-handling-signals-in-bash-with-trap)
  - [3.7 Job Control: Foreground, Background, `nohup` & `disown`](#37-job-control-foreground-background-nohup--disown)
  - [3.8 Parallel Work with `wait`, `wait -n` and `xargs -P`](#38-parallel-work-with-wait-wait--n-and-xargs--p)
  - [3.9 Priorities: `nice`, `renice`, `ionice` & CPU Affinity](#39-priorities-nice-renice-ionice--cpu-affinity)
  - [3.10 Tracing System Calls with `strace`](#310-tracing-system-calls-with-strace)
  - [3.11 Pitfalls](#311-pitfalls)
  - [3.12 Best Practices](#312-best-practices)
  - [3.13 Hands-on Exercise](#313-hands-on-exercise)
- [4. Stage 4: Streams, Pipes, Text Processing & Bash Scripting](#4-stage-4-streams-pipes-text-processing--bash-scripting)
  - [4.1 The Three Standard Streams: stdin (0), stdout (1), stderr (2)](#41-the-three-standard-streams-stdin-0-stdout-1-stderr-2)
  - [4.2 I/O Redirection Syntax](#42-io-redirection-syntax)
  - [4.3 Text Processing Pipelines: grep, sed, awk, cut and sort](#43-text-processing-pipelines-grep-sed-awk-cut-and-sort)
  - [4.4 Line-by-Line Breakdown: Log Parsing Pipeline](#44-line-by-line-breakdown-log-parsing-pipeline)
  - [4.5 `awk`, `sed` and `grep` Recipes](#45-awk-sed-and-grep-recipes)
  - [4.6 Production Bash Scripting: Error Traps & Safe Defaults](#46-production-bash-scripting-error-traps--safe-defaults)
  - [4.7 Script Template: Logging and Option Parsing](#47-script-template-logging-and-option-parsing)
- [5. Stage 5: systemd, Logging, Scheduling & Storage](#5-stage-5-systemd-logging-scheduling--storage)
  - [5.1 systemd as PID 1 & Target Dependencies](#51-systemd-as-pid-1--target-dependencies)
  - [5.2 Writing a Production systemd Service Unit](#52-writing-a-production-systemd-service-unit)
  - [5.3 Line-by-Line Breakdown: Production systemd Unit](#53-line-by-line-breakdown-production-systemd-unit)
  - [5.4 A Hardened Daemon Variant & Managing Services](#54-a-hardened-daemon-variant--managing-services)
  - [5.5 Structured Logging with journalctl](#55-structured-logging-with-journalctl)
  - [5.6 Automated Scheduling: Cron & systemd Timers](#56-automated-scheduling-cron--systemd-timers)
  - [5.7 LVM (Logical Volume Manager)](#57-lvm-logical-volume-manager)
  - [5.8 Troubleshooting Inode Exhaustion & Disk Pressure](#58-troubleshooting-inode-exhaustion--disk-pressure)
- [6. Stage 6: Networking, Firewalls, SSH & Kernel Tuning](#6-stage-6-networking-firewalls-ssh--kernel-tuning)
  - [6.1 Network Configuration & Socket Inspection (ip, ss, dig)](#61-network-configuration--socket-inspection-ip-ss-dig)
  - [6.2 Packet Filtering with nftables](#62-packet-filtering-with-nftables)
  - [6.3 SSH Key Authentication & Server Hardening](#63-ssh-key-authentication--server-hardening)
  - [6.4 Line-by-Line Breakdown: Hardened sshd_config](#64-line-by-line-breakdown-hardened-sshd_config)
  - [6.5 Kernel Parameter Tuning with sysctl](#65-kernel-parameter-tuning-with-sysctl)
  - [6.6 Mandatory Access Control & eBPF Observability](#66-mandatory-access-control--ebpf-observability)
  - [6.7 Performance Triage: CPU, Memory and Disk I/O](#67-performance-triage-cpu-memory-and-disk-io)
- [M1. Masterclass: Memory Management, the Page Cache & the OOM Killer](#m1-masterclass-memory-management-the-page-cache--the-oom-killer)
  - [M1.1 How Linux Manages Memory](#m11-how-linux-manages-memory)
- [M2. Masterclass: Containers from Scratch with Namespaces & cgroups v2](#m2-masterclass-containers-from-scratch-with-namespaces--cgroups-v2)
  - [M2.1 Container Primitives](#m21-container-primitives)
- [7. Stage 7: Staff Linux SRE Interview Handbook & Cheatsheet](#7-stage-7-staff-linux-sre-interview-handbook--cheatsheet)
  - [7.1 Core Concepts (Q1-Q10)](#71-core-concepts-q1-q10)
  - [7.2 Internals & Performance (Q11-Q20)](#72-internals--performance-q11-q20)
  - [7.3 Architecture & Design (Q21-Q22)](#73-architecture--design-q21-q22)
  - [7.4 Scenario & Debugging Questions (Q23-Q25)](#74-scenario--debugging-questions-q23-q25)
  - [7.5 Staff Cheatsheet](#75-staff-cheatsheet)
- [🧪 Example Projects](#-example-projects)
- [📝 Cheat Sheets](#-cheat-sheets)
- [📚 Resources](#-resources)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)
- [🙏 Acknowledgments](#-acknowledgments)
- [🌐 Connect with me](#-connect-with-me)
- [☕ Support](#-support)

---

## 1. Stage 1: Kernel, Boot, Filesystem Hierarchy & the Shell

This stage explains what the kernel does, how a machine gets from power-on to a login prompt, where files live, and how the shell finds and runs a command. You need nothing but a terminal. Afterwards you can move around any distribution, explain what an inode is, and find files by name, age or size without guessing.

```mermaid
flowchart LR
    Power["Power on"] --> Boot["Firmware, bootloader, kernel"]
    Boot --> Init["systemd as PID 1"]
    Init --> Login["Login and shell"]
    Login --> Lookup["Shell finds the command"]
    Lookup --> Syscall["Program calls the kernel"]
    Syscall --> FS["Kernel reads the filesystem"]
```

### 1.1 What Linux Is: Kernel vs Operating System

**Linux** is a kernel: a monolithic, multitasking, Unix-like kernel that Linus Torvalds started in 1991. A distribution adds everything else you think of as "the OS": a C library (glibc or musl), an init system (usually systemd), shells, core utilities and a package manager.

- **The kernel** runs with full hardware privilege. It schedules CPU time, manages virtual memory, drives devices, implements filesystems and the network stack, and exposes all of that through **system calls**.
- **User space** is everything else: the shell, `ls`, nginx, your application. On x86-64 it runs in CPU ring 3 and cannot touch hardware directly. To read a file it puts arguments in registers and executes the `syscall` instruction, which switches the CPU into kernel mode (ring 0), runs the kernel's handler, and returns. Older 32-bit code used the `int 0x80` software interrupt for the same job.

```mermaid
flowchart TD
    UserApps["User space: bash, nginx, python, your app"] --> Libc["C library: glibc or musl"]
    Libc --> Syscalls["System call interface: read, write, openat, clone, execve"]
    Syscalls --> Kernel["Linux kernel, ring 0"]
    subgraph KernelSubs["Kernel subsystems"]
        Sched["Process scheduler (EEVDF)"]
        VM["Virtual memory and page cache"]
        VFS["VFS: ext4, XFS, btrfs, procfs"]
        Net["Network stack and Netfilter"]
        Drivers["Device drivers"]
    end
    Kernel --> KernelSubs
    KernelSubs --> Hardware["Hardware: CPU, RAM, NVMe, NIC"]
```

| Layer | Runs as | Examples | How it fails |
| --- | --- | --- | --- |
| Kernel | Ring 0, one shared address space | scheduler, ext4, e1000e driver | A bug can panic the whole machine |
| C library | Inside every process | `printf`, `getaddrinfo`, `malloc` | A bug crashes the process that called it |
| System daemons | Separate processes, often root or a service user | systemd, sshd, journald | Restarted by systemd; the kernel keeps running |
| Applications | Unprivileged processes | bash, nginx, postgres | Killed or crash without affecting others |

You can watch the boundary from user space. `strace -c ls /` runs `ls` and prints a table of every system call it made, how often and how long each took; Stage 3 covers `strace` in depth.

### 1.2 Distributions, Getting a Shell & Running the Examples

Distributions differ mostly in package format, release cadence, C library and defaults. The commands in this guide work on all of them unless a note says otherwise.

| Family | Examples | Package tools | Init | libc | Release model |
| --- | --- | --- | --- | --- | --- |
| Debian | Debian, Ubuntu, Linux Mint | `apt`, `dpkg` (`.deb`) | systemd | glibc | Fixed releases; Ubuntu LTS every two years |
| Red Hat | RHEL, Fedora, AlmaLinux, Rocky | `dnf`, `rpm` | systemd | glibc | RHEL major about every three years, Fedora every six months |
| SUSE | SLES, openSUSE Leap, Tumbleweed | `zypper`, `rpm` | systemd | glibc | Fixed (Leap) or rolling (Tumbleweed) |
| Arch | Arch Linux | `pacman` | systemd | glibc | Rolling |
| Alpine | Alpine Linux | `apk` | OpenRC | musl | Fixed, every May and November; common in containers |

Ways to get a Linux shell if you are not already on one:

```bash
# Windows 10/11: WSL 2 runs a real Linux kernel in a lightweight VM
wsl --install -d Ubuntu-24.04

# Any OS with Docker: a throwaway Ubuntu shell, deleted on exit
docker run --rm -it ubuntu:24.04 bash

# macOS or Linux: a full Ubuntu VM with systemd
multipass launch --name lab 24.04 && multipass shell lab
```

A container is fine for Stages 1 to 4. Stages 5 and 6 need systemd, real network interfaces and root, so use a VM or WSL there.

**Examples in this repo.** Every example is a Bash script under [`examples/`](examples/). Bash is the default shell on nearly every distribution, and what you type at the prompt is exactly what goes into a script, so the examples double as commands you can paste into a terminal. Each script works in a temporary directory, removes it on exit, and checks its own output with small assertions from [`examples/lib/assert.sh`](examples/lib/assert.sh). CI lints them with ShellCheck and runs them as a non-root user.

```bash
git clone https://github.com/TheLearningHubOrg/learn-linux.git
cd learn-linux
bash examples/run-all.sh                       # needs Linux, WSL or a Linux container

# Or run them in the same Alpine image CI uses
docker build -t learn-linux-examples .
docker run --rm learn-linux-examples
```

The output is one line per assertion, for example `ok   hard link shares the inode`, and the run ends with `All examples passed.`

### 1.3 The Boot Sequence

When a physical or virtual machine powers on, Linux reaches a login prompt through five hand-offs. Each stage loads the next and then gets out of the way.

```mermaid
flowchart LR
    B1["1. UEFI firmware"] --> B2["2. Bootloader: GRUB or systemd-boot"]
    B2 --> B3["3. Kernel init"]
    B3 --> B4["4. initramfs"]
    B4 --> B5["5. systemd (PID 1)"]
    B5 --> B6["default.target reached"]
```

| Phase | Component | Responsibilities & mechanism |
| :--- | :--- | :--- |
| **1. Firmware** | **UEFI** (BIOS on old hardware) | Runs the power-on self test, initialises memory and devices, then reads the EFI System Partition (ESP, a small FAT32 partition) and starts the bootloader file it finds there. With Secure Boot, a signed `shim` runs first and verifies the next stage. |
| **2. Bootloader** | **GRUB 2** or **systemd-boot** | Shows the boot menu (`/boot/grub/grub.cfg` on Debian/Ubuntu, `/boot/grub2/grub.cfg` on RHEL/Fedora), loads the compressed kernel (`vmlinuz`) and the initial RAM disk (`initramfs`) into memory, and passes the kernel command line (`root=`, `ro`, `quiet`). Some distributions now boot a Unified Kernel Image (UKI), one signed EFI file that bundles kernel, initramfs and command line. |
| **3. Kernel init** | **vmlinuz** | Decompresses itself, sets up paging and interrupts, initialises built-in drivers, and unpacks the initramfs into a RAM-backed root filesystem. |
| **4. Early user space** | **initramfs** | Loads the modules needed to reach the real root disk (NVMe, RAID, LVM, LUKS encryption, network storage), mounts it, and calls `switch_root` to make it `/`. The initramfs contents are freed. |
| **5. Init** | **systemd (PID 1)** | The first user-space process. Mounts `/proc`, `/sys` and the entries in `/etc/fstab`, starts services in parallel according to unit dependencies, and stops when `default.target` (usually `multi-user.target` on servers) is reached. |

Commands to inspect a boot after the fact:

```bash
cat /proc/cmdline                     # the command line the kernel received
systemd-analyze                       # time spent in firmware, loader, kernel, user space
systemd-analyze critical-chain        # the slowest dependency chain to default.target
systemd-analyze blame | head          # units sorted by start-up time
journalctl -b -p warning              # warnings and worse from this boot
journalctl --list-boots               # previous boots; journalctl -b -1 shows the last one
lsinitramfs /boot/initrd.img-"$(uname -r)" | head   # Debian/Ubuntu (lsinitrd on RHEL)
```

If a machine stops in the initramfs with a `dracut` or `(initramfs)` emergency prompt, the kernel booted but could not find or mount the root filesystem. The usual causes are a wrong `root=` UUID after a disk change, a missing storage driver in the initramfs, or an LVM or LUKS volume that did not unlock.

### 1.4 The Filesystem Hierarchy Standard (FHS)

Linux has no drive letters. Every disk, partition, network share and virtual filesystem is attached somewhere under one tree that starts at `/`. The FHS, maintained by the Linux Foundation, says what goes where, and distributions follow it closely.

```mermaid
flowchart TD
    Root["/ (root)"] --> Usr["/usr: programs and libraries"]
    Usr --> UsrBin["/usr/bin and /usr/sbin"]
    Root --> Bin["/bin and /sbin: symlinks into /usr"]
    Root --> Etc["/etc: host configuration"]
    Root --> Var["/var: logs, spools, databases"]
    Root --> Home["/home: user files"]
    Root --> Run["/run: runtime state, tmpfs"]
    Root --> Tmp["/tmp: temporary files"]
    Root --> Proc["/proc: processes, virtual"]
    Root --> Sys["/sys: devices and kernel objects, virtual"]
    Root --> Dev["/dev: device nodes"]
    Root --> Opt["/opt and /srv: add-on software, served data"]
```

| Directory | What it holds | Real-world use |
| :--- | :--- | :--- |
| `/` | **Root** of the single tree | Every other filesystem is mounted somewhere below it. |
| `/etc` | **Host-specific configuration**, plain text | `/etc/fstab`, `/etc/passwd`, `/etc/ssh/sshd_config`, `/etc/nginx/nginx.conf`. Back this up. |
| `/usr` | **Installed software**, read-only in normal operation | `/usr/bin`, `/usr/lib`, `/usr/share/man`. Owned by the package manager; do not hand-edit. |
| `/bin`, `/sbin`, `/lib` | Historical locations, now **symlinks into `/usr`** on merged-`/usr` systems | `ls -ld /bin` prints `/bin -> usr/bin` on Debian 12+, Ubuntu, Fedora, RHEL 9+ and Arch. |
| `/usr/local` | Software you build or install **outside the package manager** | `make install` defaults to `/usr/local/bin`, which comes before `/usr/bin` in `PATH`. |
| `/var` | **Variable data** that grows at runtime | `/var/log`, `/var/lib/postgresql`, `/var/cache/apt`, `/var/spool/cron`. Give it its own filesystem on busy servers. |
| `/run` | **Runtime state** since boot, on tmpfs | PID files, sockets such as `/run/docker.sock`, `/run/user/1000`. Empty after every reboot. `/var/run` is a symlink to it. |
| `/tmp` | **Temporary files** for any user, sticky bit set | A tmpfs (RAM-backed, cleared on reboot) by default on Fedora, Arch and Debian 13. Use `/var/tmp` for temporary files that must survive a reboot. |
| `/home`, `/root` | **Home directories** for users and for root | `/home/alex/.bashrc`. Root's home is separate so it works even if `/home` fails to mount. |
| `/proc` | **Process and kernel information**, generated on read | `/proc/cpuinfo`, `/proc/meminfo`, `/proc/<PID>/status`, `/proc/sys` for tunables. |
| `/sys` | **Kernel objects**: devices, drivers, cgroups | `/sys/class/net/eth0/`, `/sys/block/nvme0n1/queue/scheduler`, `/sys/fs/cgroup`. |
| `/dev` | **Device nodes**, managed by udev | `/dev/nvme0n1` (disk), `/dev/null` (discards writes), `/dev/urandom` (random bytes), `/dev/tty`. |
| `/boot` | **Kernel, initramfs and bootloader files** | `vmlinuz-*`, `initrd.img-*`. Often a separate small partition; running out of space here breaks kernel updates. |
| `/opt`, `/srv` | **Self-contained add-on packages** and **data this host serves** | `/opt/google/chrome`, `/srv/www`, `/srv/git`. |
| `/mnt`, `/media` | **Temporary mounts** by an admin, and **removable media** mounted automatically | `mount /dev/sdb1 /mnt`; USB sticks appear under `/media/<user>/`. |

The same split applies to systemd unit files and many other configs: the package ships defaults in `/usr/lib/...`, and the administrator overrides them in `/etc/...`. For example, `nginx.service` lives in `/usr/lib/systemd/system/` and your changes go in `/etc/systemd/system/nginx.service.d/override.conf`, so a package upgrade never overwrites them.

```bash
ls -ld /bin /sbin /lib            # merged /usr: three symlinks
findmnt -no FSTYPE /tmp           # tmpfs or the root filesystem type
df -h / /var /boot                # which filesystems back which paths
mount | grep -E ' /(proc|sys|run) '  # the virtual filesystems systemd mounts at boot
```

### 1.5 Navigation & File Operations

A path that starts with `/` is **absolute** and means the same thing from anywhere. Any other path is **relative** to the current working directory, which every process has (shown by `pwd` and stored in `$PWD`). Three shorthands appear everywhere: `.` is the current directory, `..` is its parent, and `~` is your home directory (expanded by the shell, not the kernel).

```bash
pwd                         # print the working directory
cd /var/log                 # absolute path
cd ../lib                   # relative: up one level, then into lib -> /var/lib
cd -                        # jump back to the previous directory ($OLDPWD)
cd                          # no argument: go home
pwd -P                      # physical path with symlinks resolved

ls -laht /var/log           # long format, hidden files, human sizes, newest first
mkdir -p /opt/acme/backend/config            # create every missing parent
cp -av /opt/acme/backend /opt/acme/backup    # copy a tree, keep modes, owners, times
mv /opt/acme/backend/config/old.json /opt/acme/backend/config/app.json
rm -ri /opt/acme/scratch    # recursive, asks before each file
touch /opt/acme/backend/.env               # create an empty file or bump its mtime
ln -s /opt/acme/backend/config/app.json /etc/acme-app.json   # symbolic link
```

The `/opt` paths need root or a directory you own. [`examples/01-filesystem/navigation.sh`](examples/01-filesystem/navigation.sh) runs the same operations inside a temporary directory and checks each result:

```bash
mkdir -p app/config app/logs
assert_status 0 "mkdir -p on an existing tree succeeds" mkdir -p app/config
assert_status 1 "plain mkdir on an existing dir fails" mkdir app/config

printf '{"port": 8080}\n' > app/config/old.json
chmod 640 app/config/old.json
touch -d '2024-01-02 03:04:05' app/config/old.json
cp -a app app-backup
assert_eq "$(stat -c %Y app/config/old.json)" "$(stat -c %Y app-backup/config/old.json)" "cp -a preserves mtime"

inode_before="$(stat -c %i app/config/old.json)"
mv app/config/old.json app/config/app.json
assert_eq "$inode_before" "$(stat -c %i app/config/app.json)" "mv keeps the inode (rename, not copy)"
```

| Command / flag | Role | What happens at runtime |
| :--- | :--- | :--- |
| `ls -laht` | **List a directory** | `-l` long format (mode, links, owner, size, mtime); `-a` includes dotfiles such as `.bashrc`; `-h` prints `14M` instead of bytes; `-t` sorts newest first. |
| `mkdir -p <dir>` | **Create a path** | Creates each missing parent and exits 0 if the directory already exists. Plain `mkdir` fails with `File exists`, which is what you want when the directory acts as a lock. |
| `cp -a <src> <dest>` | **Archive copy** | Recursive, copies symlinks as symlinks, and keeps mode bits, ownership (when run as root), timestamps and, with GNU cp, extended attributes. Plain `cp -r` gives the copies your umask and the current time. |
| `mv <a> <b>` | **Rename or move** | On the same filesystem it calls `rename()`: one atomic metadata change, the inode stays the same, and it is instant for any size. Across filesystems it copies the data and then deletes the source. |
| `rm -ri <path>` | **Remove interactively** | `-r` descends into directories; `-i` asks before each removal. `rm` has no undo and no trash can. |
| `touch <file>` | **Create or bump** | Creates an empty file or updates the access and modification times. `touch -d '2 days ago'` sets a specific time, which is how the examples fake old files. |
| `ln -s <target> <link>` | **Symbolic link** | Creates a new small inode whose content is the text of `<target>`. If the target moves, the link dangles. See 1.6. |

`pushd` and `popd` keep a stack of directories (`dirs -v` shows it), which helps when a task bounces between two or three places.

### 1.6 Inodes, Hard Links & Symbolic Links

A filename is not the file. On ext4, XFS and most Unix filesystems, a file is an **inode**: a numbered record holding the type, mode, owner, size, timestamps, link count and pointers to the data blocks. A directory is a table that maps names to inode numbers. That one fact explains hard links, symbolic links, why `mv` is instant, and why deleting an open log file does not free its space.

```mermaid
flowchart LR
    subgraph Dir["Directory entries"]
        N1["notes.txt"]
        N2["hard.txt"]
        N3["soft.txt"]
    end
    N1 --> I1["inode 1234: mode, owner, size, link count 2"]
    N2 --> I1
    I1 --> D1["data blocks"]
    N3 --> I2["inode 5678: type symlink"]
    I2 --> T["content: the text notes.txt"]
    T -.->|"resolved by path at open time"| N1
```

- A **hard link** is a second directory entry pointing at the same inode. Both names are equal; neither is the "original". The inode's link count goes up by one, and the data is freed only when the link count reaches zero **and** no process still has the file open.
- A **symbolic link** is its own inode of type symlink whose content is a path string. The kernel follows that path each time the link is opened. It can point to a directory or another filesystem, and it breaks if the target is moved or deleted.

[`examples/01-filesystem/links.sh`](examples/01-filesystem/links.sh) shows both behaviours:

```bash
echo "v1" > original.txt
ln original.txt hard.txt          # hard link: same inode, link count 2
ln -s original.txt soft.txt       # symlink: new inode containing "original.txt"

assert_eq "$(stat -c %i original.txt)" "$(stat -c %i hard.txt)" "hard link shares the inode"
assert_eq "original.txt" "$(readlink soft.txt)" "readlink prints the stored path"

rm original.txt
assert_eq "v2" "$(cat hard.txt)" "data survives while one hard link remains"
assert_status 1 "but its target is gone (dangling)" test -e soft.txt
assert_status 1 "ln refuses a hard link to a directory" ln dir dir-hard
```

| Property | Hard link | Symbolic link |
| --- | --- | --- |
| What it is | Another name for the same inode | A separate inode containing a path |
| Survives deleting the "original" name | Yes, the data stays | No, the link dangles |
| Can cross filesystems | No: `Invalid cross-device link` | Yes |
| Can point to a directory | No (only `.` and `..` are hard links to directories) | Yes |
| Shows in `ls -l` as | A normal file; link count above 1 | `l` type and `name -> target` |
| Typical use | Snapshots with `cp -al` or rsync `--link-dest`, atomic file replacement | `/etc/alternatives`, versioned releases (`current -> releases/2026-11-03`), config indirection |

Useful commands: `ls -li` shows inode numbers, `stat file` shows the link count and all three timestamps, `find . -samefile hard.txt` finds every name of an inode, `readlink -f` resolves a chain of symlinks to the final absolute path, and `df -i` shows how many inodes a filesystem has left. A relative symlink resolves from the directory that contains the link, not from your current directory, which is why `ln -s ../feature.flag conf/live/feature.flag` works no matter where you run it from.

A directory's link count is 2 plus its number of subdirectories (its own name, its `.` entry, and each child's `..`) on ext4 and XFS. btrfs always reports 1, so do not rely on that count in portable scripts.

### 1.7 The Shell: Command Lookup, Help & Quoting

When you type `ls -l`, the shell, not the kernel, decides what `ls` means. Bash expands aliases and recognises reserved words such as `if` while it parses the line. Then, for a name without a slash, it checks functions, then builtins, then its hash table of previously found paths, and finally searches each directory in `$PATH` from left to right. A name containing a slash (`./deploy.sh`, `/usr/bin/ls`) skips the search and is executed directly.

```mermaid
flowchart TD
    Input["You type: ls -l"] --> Alias{"Alias?"}
    Alias -->|yes| Expand["Replace text, parse again"]
    Alias -->|no| Func{"Shell function?"}
    Expand --> Func
    Func -->|yes| RunF["Run function in this shell"]
    Func -->|no| Builtin{"Builtin such as cd or echo?"}
    Builtin -->|yes| RunB["Run inside the shell process"]
    Builtin -->|no| Path{"Found in hash table or PATH?"}
    Path -->|yes| Exec["fork, then execve the file"]
    Path -->|no| NotFound["command not found, status 127"]
```

[`examples/01-filesystem/command-lookup.sh`](examples/01-filesystem/command-lookup.sh) checks each rule:

```bash
assert_eq "builtin" "$(type -t cd)" "cd is a shell builtin"
assert_eq "file" "$(type -t ls)" "ls is a file found on PATH"

mkdir bin
printf '#!/usr/bin/env bash\necho "local hello"\n' > bin/hello
chmod +x bin/hello
assert_status 127 "hello is not found before PATH changes" bash -c hello
assert_eq "local hello" "$(PATH="$work/bin:$PATH" bash -c hello)" "prepending a dir to PATH finds bin/hello"

ls() { echo "shadowed"; }
assert_eq "shadowed" "$(ls)" "a function shadows the ls binary"
assert_match 'bin' "$(command ls "$work")" "command ls bypasses the function"
```

| Tool | What it answers |
| --- | --- |
| `type -a name` | Every meaning of `name` in lookup order: alias, function, builtin, each file on `PATH` |
| `command -v name` | The path or name the shell would run; exit 1 if none. Portable and script-safe, unlike `which` |
| `hash -r` | Forget remembered paths after you install a program that shadows an old one |
| `help cd` | Documentation for a Bash builtin (builtins have no man page of their own) |
| `man 5 passwd` | Manual page from a given section |
| `man -k keyword` / `apropos` | Search man page titles |
| `cmd --help` | Short usage text built into most GNU tools |

Man page sections tell you what kind of thing you are reading about:

| Section | Contents | Example |
| --- | --- | --- |
| 1 | User commands | `man 1 ls` |
| 2 | System calls | `man 2 openat` |
| 3 | C library functions | `man 3 printf` (also `man 1 printf` for the command) |
| 5 | File formats | `man 5 crontab`, `man 5 sshd_config` |
| 7 | Overviews and conventions | `man 7 signal`, `man 7 capabilities`, `man 7 hier` |
| 8 | Administration commands | `man 8 useradd`, `man 8 mount` |

**Quoting** controls which expansions the shell performs before the command sees its arguments. Most shell bugs are quoting bugs.

| Form | Expands `$var` and `$(cmd)`? | Splits on spaces and globs? | Use it for |
| --- | --- | --- | --- |
| `word` (unquoted) | Yes | Yes | Literal words with no special characters |
| `"double"` | Yes | No | Almost every variable: `"$file"`, `"$@"` |
| `'single'` | No | No | Literal text, `awk` and `sed` programs, regexes |
| `$'ansi'` | No, but `\n`, `\t` and `\x41` escapes work | No | Strings with control characters: `IFS=$'\n\t'` |
| `\x` | Escapes one character | No | Single special characters: `\$`, or a backslash before a space |

```bash
name="report final.txt"
touch "$name"            # one file named "report final.txt"
rm $name                 # wrong: rm receives two arguments, "report" and "final.txt"
rm -- "$name"            # right; -- ends options in case a name starts with -
```

### 1.8 Finding Files: Globs vs `find`

There are two ways to select files, and they work at different layers. A **glob** such as `*.log` is expanded by the shell before the command runs, only in the directory you name, and the command never sees the pattern. **`find`** is a program that walks a directory tree and tests each entry against predicates on name, type, age, size, owner or mode.

| Glob | Matches | Notes |
| --- | --- | --- |
| `*` | Any string, including empty | Does not match a leading `.` unless `shopt -s dotglob` |
| `?` | Exactly one character | `log?.txt` matches `log1.txt` |
| `[abc]`, `[0-9]`, `[!a]` | One character from a set, or not in it | `[!.]*` skips dotfiles |
| `**` | Any depth of directories | Needs `shopt -s globstar` in Bash |
| `{a,b}` | Brace expansion, not a glob | Generates words even if no file exists: `mkdir -p {dev,prod}/logs` |
| `@(a\|b)`, `!(*.gz)` | Extended globs | Needs `shopt -s extglob` |

| `find` predicate | Meaning |
| --- | --- |
| `-name '*.log'`, `-iname` | Name matches the glob (quote it), case-insensitive with `-iname` |
| `-type f`, `-type d`, `-type l` | Regular file, directory, symlink |
| `-mtime +7`, `-mmin -30` | Modified more than 7 days ago, less than 30 minutes ago |
| `-size +100M`, `-empty` | Larger than 100 MiB, empty file or directory |
| `-user alex`, `-perm -4000` | Owned by alex, has the setuid bit (Stage 2) |
| `-newer ref` | Modified more recently than the file `ref` |
| `-maxdepth 2`, `-xdev` | Limit depth, do not cross into other filesystems |
| `-print0`, `-delete`, `-exec cmd {} +` | Actions: NUL-separated output, delete, run a command on batches |

[`examples/01-filesystem/find-and-glob.sh`](examples/01-filesystem/find-and-glob.sh):

```bash
touch -d '10 days ago' logs/app/old.log
touch logs/app/new.log logs/nginx/access.log "logs/app/name with spaces.log"

shopt -s nullglob
none=(*.nomatch)
assert_eq "0" "${#none[@]}" "nullglob turns an unmatched glob into nothing"

assert_eq "logs/app/old.log" "$(find logs -name '*.log' -mtime +7)" "find -mtime +7 picks files older than a week"
assert_eq "logs/nginx/big.log" "$(find logs -type f -size +1k)" "find -size +1k picks the big file"

find logs -name '*spaces*' -print0 | xargs -0 rm --
count="$(find logs -name '*.log' -exec ls -1 {} + | wc -l | tr -d ' ')"
```

| Line | Role | What happens at runtime |
| --- | --- | --- |
| `shopt -s nullglob` | Change glob behaviour | Without it, a pattern that matches nothing is passed through literally, so `for f in *.log` loops once with `f='*.log'`. |
| `find logs -name '*.log'` | Quote the pattern | The quotes stop the shell from expanding `*.log` in the current directory before `find` sees it. |
| `-mtime +7` | Age filter | Age is counted in whole 24-hour periods, so `+7` means at least 8 days old. Use `-mmin` for finer control. |
| `-print0 \| xargs -0` | Safe hand-off | Names are separated by NUL, the one byte a filename cannot contain, so spaces and newlines survive. |
| `-exec ls -1 {} +` | Batched exec | `{} +` passes as many names as fit into one command line, like `xargs`. `{} \;` runs the command once per file, which is much slower on large trees. |

To find files by name across the whole system quickly, `plocate` (or the older `mlocate`) queries a prebuilt index: `locate sshd_config`. The index is refreshed by a daily timer, so it misses brand-new files; `find` always looks at the disk as it is now.

### 1.9 Inspecting Files and Disk Space

Before you edit, move or delete something, look at it. These commands are read-only and safe on production systems.

```bash
file /usr/bin/ls /etc/passwd backup.tar.gz   # identify by content, not extension
stat /etc/passwd                             # inode, mode, owner, size, atime/mtime/ctime
head -n 20 app.log; tail -n 50 app.log       # first and last lines
tail -F /var/log/nginx/access.log            # follow, and reopen after log rotation
less +G app.log                              # page through, start at the end
wc -l access.log                             # count lines
du -sh /var/log/* | sort -h | tail           # biggest items under /var/log
df -h                                        # free space per filesystem
df -i                                        # free inodes per filesystem
lsblk -f                                     # disks, partitions, filesystems, mount points
```

| Command | Role | Gotcha |
| --- | --- | --- |
| `stat` | Shows three timestamps: **mtime** (content changed), **ctime** (inode changed, including chmod), **atime** (last read) | There is no creation time in classic `stat` output; newer kernels and GNU stat show `Birth` when the filesystem records it. Most systems mount with `relatime`, so atime is updated lazily. |
| `tail -f` vs `tail -F` | Follow a growing file | `-f` follows the file descriptor, so after logrotate renames the file you are watching the old one. `-F` follows the name and reopens it. |
| `less` | Pager | `/pattern` searches, `n` repeats, `F` follows like `tail -f`, `q` quits. Safer than `cat` on a 4 GB log. |
| `du` vs `df` | Space used by files vs space used on the filesystem | They disagree when a deleted file is still open by a process. `lsof +L1` lists those files (Stage 3). |
| `df -i` | Inode usage | A filesystem can report `No space left on device` with free bytes when inodes run out. Stage 5 covers the fix. |

### 1.10 Pitfalls

| Pitfall | Symptom | Fix |
| --- | --- | --- |
| Unquoted variable holding a name with spaces | `rm: cannot remove 'report': No such file or directory` | Quote every expansion: `rm -- "$file"`. Run ShellCheck. |
| `rm -rf "$DIR/"*` with `DIR` unset | Deletes everything in the current directory, or GNU rm prints `it is dangerous to operate recursively on '/'` | Use `"${DIR:?DIR is not set}"` so the shell aborts, and `set -u` in scripts. |
| Unquoted pattern passed to `find` | `find: paths must precede expression: 'b.log'` | Quote it: `find . -name '*.log'`. |
| Glob that matches nothing | `ls: cannot access '*.log': No such file or directory`, or a loop runs once with the literal pattern | `shopt -s nullglob`, or test `[[ -e $f ]]` inside the loop. |
| Hard link across filesystems | `ln: failed to create hard link 'b' => 'a': Invalid cross-device link` | Use a symlink, or keep both paths on one filesystem. |
| `cp -r` for backups | Restored files have new timestamps and the wrong mode | Use `cp -a` or `rsync -a`. |
| `mv` across filesystems treated as atomic | A reader sees a half-written file | Write to a temporary file in the same directory, then `mv` it into place; that rename is atomic. |
| Script edited on Windows | `/usr/bin/env: 'bash\r': No such file or directory` | Convert with `dos2unix` or `sed -i 's/\r$//'`, and set LF in `.editorconfig` and `core.autocrlf false`. |
| `sudo cd /root` | `sudo: cd: command not found` | `cd` is a builtin and cannot run as another user. Use `sudo -i` or `sudo ls /root`. |
| Keeping state in `/tmp` | Files vanish after a reboot on tmpfs systems, or are removed by `systemd-tmpfiles` after 10 days | Use `/var/tmp` for longer-lived scratch files and `/var/lib/<app>` for real state. |
| Disk is full but `du` finds nothing | `df` shows 100%, `du -sh /` shows much less | A process holds a deleted file open. `lsof +L1`, then restart or truncate it. |

### 1.11 Best Practices

- **Use absolute paths in scripts and cron jobs**: their working directory and `PATH` are not your interactive ones.
- **Quote every variable expansion**: `"$var"` prevents word splitting and glob expansion, the most common shell bug.
- **Prefer `command -v` over `which`**: it is a POSIX builtin, needs no extra package, and reports functions and builtins correctly.
- **Use `find -print0 | xargs -0` or `-exec {} +`**: filenames may contain spaces and newlines, and these forms survive them.
- **Copy with `cp -a` or `rsync -a`**: plain `cp -r` silently drops modes and timestamps.
- **Look before you delete**: run the `find` command with `-print` first, then rerun it with `-delete`.
- **Keep changes in `/etc` and `/usr/local`, never in `/usr`**: the package manager owns `/usr` and will overwrite your edits.
- **Put fast-growing data on its own filesystem**: a runaway log in `/var` should not be able to fill `/`.
- **Read the man page section that matches the question**: `man 5` for file formats, `man 7` for concepts, `man 8` for admin tools.

### 1.12 Hands-on Exercise

In a temporary directory, build this layout without `cd`-ing into it, using one `mkdir -p` with brace expansion:

```text
lab/
├── releases/2026-11-01/
├── releases/2026-11-03/
└── shared/logs/
```

Then:

1. Create `lab/current` as a relative symlink to `releases/2026-11-03`, so it keeps working if `lab` is moved.
2. Create `lab/shared/logs/app.log`, add a hard link `lab/releases/2026-11-03/app.log` to it, and confirm with `stat -c '%i %h'` that both names show the same inode and a link count of 2.
3. Use one `find` command to list every directory under `lab` that is empty.
4. Move `lab` somewhere else and show that `cat lab/current/app.log` still works.

Expected results: step 2 prints the same inode number twice followed by `2`; step 3 prints `lab/releases/2026-11-01`; step 4 prints the log line you wrote. The techniques are in [`examples/01-filesystem/links.sh`](examples/01-filesystem/links.sh) and [`examples/01-filesystem/find-and-glob.sh`](examples/01-filesystem/find-and-glob.sh). Hint for step 3: `find lab -type d -empty`.

[Back to top ⤴️](#-table-of-contents)

---

## 2. Stage 2: Permissions, Ownership, Users & sudo

This stage covers who may do what: the classic owner, group and other permission bits, the special bits, default modes, the account databases, `sudo`, ACLs and capabilities. It builds on the inode model from Stage 1, since permissions are stored in the inode. Afterwards you can set up a shared project directory, a locked-down service account and a narrow sudo rule, and you can explain every `Permission denied` you meet.

```mermaid
flowchart LR
    Proc["Process with UID, GID and groups"] --> Check{"Kernel permission check"}
    Inode["Inode: owner, group, mode bits, ACL"] --> Check
    Check -->|allowed| Op["open, exec, unlink succeeds"]
    Check -->|denied| Err["EACCES: Permission denied"]
    Caps["Capabilities such as CAP_DAC_OVERRIDE"] -.->|"can bypass"| Check
```

### 2.1 The POSIX Permission Model

Every inode has an **owner** (a UID), a **group** (a GID) and nine mode bits: read, write and execute for the owner (`u`), the group (`g`) and everyone else (`o`). Every process carries an effective UID, an effective GID and a list of supplementary groups. When a process touches a file, the kernel compares the two.

```text
-rwxr-x---  1 alex engineering 4096 Nov  3 06:30 deploy.sh
│└┬┘└┬┘└┬┘    │    │
│ │  │  │     │    └─ group that owns the file
│ │  │  │     └────── user that owns the file
│ │  │  └─ others: --- (no access)
│ │  └──── group:  r-x (read and execute)
│ └─────── owner:  rwx (read, write, execute)
└───────── type: - file, d directory, l symlink, c/b device, p pipe, s socket
```

The check picks **exactly one** class and stops. It does not combine them.

```mermaid
flowchart TD
    Start["Process opens a file"] --> Root{"Has CAP_DAC_OVERRIDE, for example root?"}
    Root -->|yes| Allow["Allowed (execute still needs one x bit)"]
    Root -->|no| Owner{"Process UID equals file owner?"}
    Owner -->|yes| UseU["Use the owner bits only"]
    Owner -->|no| Group{"File group is the process GID or a supplementary group?"}
    Group -->|yes| UseG["Use the group bits only"]
    Group -->|no| UseO["Use the other bits"]
```

The consequence surprises people: a file with mode `---rwxrwx` owned by `alex` is unreadable by `alex`, even though every other user can read it, because the owner class matched first and its bits are empty. Root is not checked against the mode bits for read and write, which is why the permission examples in this repo skip themselves when run as root.

### 2.2 Octal Notation and the 4-2-1 Rule

Each class is three bits, so it fits in one octal digit: read is 4, write is 2, execute is 1, and you add them.

- **Read (`r`)**: 4 (binary `100`)
- **Write (`w`)**: 2 (binary `010`)
- **Execute (`x`)**: 1 (binary `001`)

```mermaid
flowchart TD
    User["Owner: r + w + x = 4 + 2 + 1 = 7"] --> Full["Octal 750"]
    Group["Group: r + x = 4 + 0 + 1 = 5"] --> Full
    Others["Others: none = 0"] --> Full
```

The same bits mean different things on a directory, because a directory is a table of names. Read lets you list the names, write lets you add, remove or rename entries, and execute (called "search") lets you pass through the directory to reach the inodes behind the names.

| Octal | Bits | Symbol | On a regular file | On a directory |
| :---: | :---: | :---: | :--- | :--- |
| **0** | `000` | `---` | No access. | Cannot list, enter or reach anything inside. |
| **1** | `001` | `--x` | Execute a binary (a script also needs `r`, because the interpreter must read it). | Can `cd` in and open files whose names you already know, but cannot list. |
| **4** | `100` | `r--` | Read the content. | Can list names only; cannot open, `stat` or `cd` into anything. |
| **5** | `101` | `r-x` | Read and execute. | List, enter and open entries. The normal mode for shared directories. |
| **6** | `110` | `rw-` | Read and modify. | Same as `r--` in practice: creating or deleting needs `x` as well. |
| **7** | `111` | `rwx` | Full access. | List, enter, create, rename and delete entries. |

[`examples/02-permissions/directory-bits.sh`](examples/02-permissions/directory-bits.sh) proves each row as a normal user:

```bash
chmod 400 box
assert_eq "file.txt" "$(ls box 2>/dev/null)" "r-- lists names"
assert_status 1 "r-- cannot open a file inside" cat box/file.txt

chmod 100 box
assert_status 2 "--x cannot list the directory" ls box
assert_eq "secret" "$(cat box/file.txt)" "--x can open a known name"

chmod 755 box
chmod 444 box/file.txt
assert_status 0 "a read-only file in a writable dir can be removed" rm -f box/file.txt
```

The last line is the rule people forget: **deleting a file is a change to the directory**, so it depends on write and execute permission on the directory, not on the file's own mode.

A small Bash function converts the symbolic form to octal, from [`examples/02-permissions/modes.sh`](examples/02-permissions/modes.sh):

```bash
to_octal() {
  local perms="$1" out="" i triad value
  for i in 0 3 6; do
    triad="${perms:i:3}"
    value=0
    [[ "${triad:0:1}" == r ]] && value=$((value + 4))
    [[ "${triad:1:1}" == w ]] && value=$((value + 2))
    [[ "${triad:2:1}" == x ]] && value=$((value + 1))
    out+="$value"
  done
  echo "$out"
}
to_octal rwxr-x---     # 750
stat -c '%a %A %U:%G %n' deploy.sh   # GNU stat: octal, symbolic, owner:group, name
```

### 2.3 Symbolic `chmod`, `chown` and `chgrp`

Octal sets all nine bits at once. Symbolic mode changes only the bits you name, which is safer when you do not know the current mode.

| Expression | Meaning | Result from `750` |
| --- | --- | --- |
| `chmod u+x f` | Add execute for the owner | unchanged, `750` |
| `chmod g-x,o+r f` | Remove group execute, add other read | `744` |
| `chmod a=r,u+w f` | Set everyone to read, then add owner write | `644` |
| `chmod go= f` | Clear group and other | `700` |
| `chmod -R u=rwX,go=rX dir` | Capital `X`: execute only on directories and on files that already have an execute bit | dirs `755`, plain files `644` |
| `chmod --reference=a b` | Copy the mode of `a` onto `b` | same as `a` |

Ownership changes:

```bash
sudo chown alex deploy.sh                 # owner only
sudo chown alex:engineering deploy.sh     # owner and group
sudo chown :engineering deploy.sh         # group only (same as chgrp engineering)
sudo chown -R www-data:www-data /srv/www  # recursive
sudo chown -h alex current                # change the symlink itself, not its target
```

Only root (strictly, a process with `CAP_CHOWN`) can give a file away to another user. A normal user can change a file's group, but only to a group they belong to. `chown` clears the setuid and setgid bits on executables, and so does writing to a setuid file, so set special bits last.

The capital `X` matters in practice. `chmod -R 755 /srv/www` makes every HTML file executable, and `chmod -R 644 /srv/www` removes execute from directories and makes the whole tree unreachable. `chmod -R u=rwX,go=rX` does what you meant in one pass. When directories and files need very different modes, use `find`:

```bash
find /srv/www -type d -exec chmod 755 {} +
find /srv/www -type f -exec chmod 644 {} +
```

### 2.4 Special Bits: setuid, setgid & Sticky

A fourth octal digit in front of the usual three holds three more bits:

1. **setuid (4000)**: an executable runs with the file owner's UID instead of the caller's. `/usr/bin/passwd` is owned by root and setuid, so a normal user can update `/etc/shadow` through it. The kernel ignores setuid on interpreted scripts because it would be trivially exploitable.
2. **setgid (2000)**: on an executable, runs with the file's group. On a directory, new files and subdirectories inherit the directory's group instead of the creator's primary group, and new subdirectories inherit the setgid bit too. This is the bit that makes shared team directories work.
3. **sticky (1000)**: on a directory, a user may delete or rename only entries they own (or entries in a directory they own). `/tmp` is `1777`, so everyone can create files but nobody can delete anyone else's.

```bash
chmod 750 /opt/scripts/deploy.sh          # owner rwx, group rx, others nothing
chown -R alex:engineering /opt/scripts    # owner and group, recursively
chmod 2775 /srv/shared/data               # setgid: new files get group of the directory
chmod 1777 /srv/uploads                   # sticky: users cannot delete each other's files
```

`ls -l` shows special bits in the execute slot, and the letter's case tells you whether the execute bit underneath is also set:

| Mode | `ls -l` | Meaning |
| --- | --- | --- |
| `4755` | `-rwsr-xr-x` | setuid, owner can execute |
| `4644` | `-rwSr--r--` | setuid with no owner execute: almost always a mistake |
| `2775` (dir) | `drwxrwsr-x` | setgid directory, group inheritance |
| `2765` (dir) | `drwxrwSr-x` | setgid but group cannot enter: a mistake |
| `1777` (dir) | `drwxrwxrwt` | sticky, others can enter |
| `1770` (dir) | `drwxrwx--T` | sticky but others have no execute |

setuid-root binaries are the classic privilege-escalation target, so audit them:

```bash
# Every setuid or setgid file on the root filesystem
sudo find / -xdev \( -perm -4000 -o -perm -2000 \) -type f -exec ls -l {} + 2>/dev/null

# World-writable files and directories without the sticky bit
sudo find / -xdev \( -type f -perm -0002 -o -type d -perm -0002 ! -perm -1000 \) -print 2>/dev/null
```

Mount untrusted filesystems such as USB drives or shared upload volumes with `nosuid` (and usually `nodev,noexec`) so a planted setuid binary has no effect.

### 2.5 Permission Hardening Recipes

| Command | Permission bits | Real-world application & guarantee |
| :--- | :--- | :--- |
| `chmod 600 ~/.ssh/id_ed25519` | `rw-------` | **Private key**: only the owner can read it. The ssh client refuses a key that others can read, with `WARNING: UNPROTECTED PRIVATE KEY FILE!` |
| `chmod 644 ~/.ssh/id_ed25519.pub` | `rw-r--r--` | **Public key**: safe for anyone to read; only the owner can change it. |
| `chmod 700 ~/.ssh` and `chmod 600 ~/.ssh/authorized_keys` | `rwx------` / `rw-------` | **SSH directory**: with the default `StrictModes yes`, sshd ignores `authorized_keys` if it, `~/.ssh` or the home directory is writable by group or others, and key login fails silently. |
| `chmod 2775 /var/www/html` | `rwxrwsr-x` | **Web root group inheritance**: new files get group `www-data`, so the whole team can edit. |
| `chmod 1777 /tmp` | `rwxrwxrwt` | **Shared scratch space**: anyone can create files, nobody can delete another user's files. |
| `chmod 640 /etc/app/secrets.env` + `chown root:appsvc` | `rw-r-----` | **Secrets for a service**: root edits, the service group reads, others see nothing. |
| `chmod 750 /var/log/app` | `rwxr-x---` | **Log directory**: the service writes, an `adm`-style group reads, others cannot even list it. |

### 2.6 `umask` and Default Modes

Programs ask for a mode when they create a file, usually `666` for files and `777` for directories. The process's **umask** lists the bits to remove from that request. A umask never adds bits, which is why `touch` never creates an executable file.

```mermaid
flowchart LR
    Req["Requested by open or mkdir: 666 file, 777 dir"] --> Mask["Clear the bits set in umask 027"]
    Mask --> FileRes["File: 640 rw-r-----"]
    Mask --> DirRes["Directory: 750 rwxr-x---"]
```

The calculation is a bitwise AND with the inverse (`requested & ~umask`), not a subtraction. With a umask of `027` and a request of `666`, the result is `640`.

| umask | New files | New dirs | Where you see it |
| --- | --- | --- | --- |
| `022` | `644` | `755` | Default for most users and services |
| `002` | `664` | `775` | User-private-group systems (each user has their own group), good for shared project dirs |
| `027` | `640` | `750` | Servers where other users must not read service data |
| `077` | `600` | `700` | Secrets, home directories, CI workspaces with credentials |

[`examples/02-permissions/modes.sh`](examples/02-permissions/modes.sh) sets a umask inside a subshell so it does not leak into the rest of the script:

```bash
(
  umask 027
  touch from-umask.txt
  mkdir from-umask.d
)
assert_eq "640" "$(stat -c %a from-umask.txt)" "umask 027 gives files 640"
assert_eq "750" "$(stat -c %a from-umask.d)" "umask 027 gives directories 750"
```

Where the umask comes from: `UMASK` in `/etc/login.defs` and `pam_umask` for login sessions, `umask` lines in `~/.bashrc` or `/etc/profile`, and `UMask=` in a systemd unit for services (default `0022`). Read the current value with `umask` (octal) or `umask -S` (symbolic, `u=rwx,g=rx,o=rx`).

### 2.7 Users, Groups & the Account Databases

A user is a number. Names live in text databases that the C library reads through NSS (the Name Service Switch, configured in `/etc/nsswitch.conf`), which can also pull accounts from LDAP or SSSD. The kernel only ever sees UIDs and GIDs.

| File | Format | Readable by |
| --- | --- | --- |
| `/etc/passwd` | `name:x:UID:GID:GECOS:home:shell` | Everyone |
| `/etc/shadow` | `name:hash:lastchange:min:max:warn:inactive:expire:` | root (and group `shadow` on Debian) |
| `/etc/group` | `name:x:GID:member1,member2` | Everyone |
| `/etc/gshadow` | Group passwords and administrators | root |

A hash field in `/etc/shadow` starting with `$y$` is yescrypt (the default on current Debian, Ubuntu and Fedora), `$6$` is SHA-512 crypt, and `!` or `*` in front means the password is locked or was never set.

| UID range | Meaning |
| --- | --- |
| `0` | root. The UID, not the name, grants privilege. |
| `1`-`999` | System accounts created by packages (`www-data`, `postgres`, `sshd`) |
| `1000`-`60000` | Regular human users (`UID_MIN` and `UID_MAX` in `/etc/login.defs`) |
| `65534` | `nobody`, the unprivileged overflow user, also used by NFS for unmapped IDs |

[`examples/02-permissions/accounts.sh`](examples/02-permissions/accounts.sh) parses a fixture file with the same field rules:

```bash
humans="$(awk -F: '$3 >= 1000 { print $1 }' passwd | tr '\n' ' ' | sed 's/ $//')"
assert_eq "alex sam" "$humans" "UID >= 1000 are regular users"

shell_of() {
  local want="$1" name shell
  while IFS=: read -r name _ _ _ _ _ shell; do
    if [[ "$name" == "$want" ]]; then
      echo "$shell"
      return 0
    fi
  done < passwd
  return 1
}
```

| Line | Role | What happens at runtime |
| --- | --- | --- |
| `awk -F: '$3 >= 1000'` | Field split on `:` | `$3` is the UID column; awk compares it numerically. |
| `IFS=: read -r name _ _ _ _ _ shell` | Split one line | `IFS=:` applies only to this `read`. `_` throws away fields; the last variable takes the rest of the line. |
| `done < passwd` | Redirect into the loop | The loop runs in the current shell, so `return` works. A `cat passwd \| while` loop would run in a subshell. |

On a live system, use `getent`, which goes through NSS and therefore sees LDAP and SSSD users that are not in the local files:

```bash
getent passwd alex             # one account from any configured source
getent group docker            # members of a group
id alex                        # uid, gid and all groups
sudo useradd -m -s /bin/bash -c "Alex Doe" alex             # human user with a home dir
sudo useradd -r -s /usr/sbin/nologin -d /var/lib/appsvc appsvc   # system account, no login
sudo usermod -aG docker alex   # -a appends; without it, -G replaces every group
sudo usermod -L alex           # lock the password (key logins can still work)
sudo chage -E 0 alex           # expire the account: blocks every login method
sudo passwd -S alex            # password status: P set, L locked, NP none
sudo userdel -r olduser        # delete user and home directory
sudo groupadd -g 2001 engineering
```

New group membership applies to new login sessions, because group lists are copied into a process when it starts. After `usermod -aG docker alex`, Alex must log out and back in (or run `newgrp docker` for one shell). The admin group is `sudo` on Debian and Ubuntu and `wheel` on RHEL, Fedora and Arch.

What happens when someone logs in over SSH:

```mermaid
sequenceDiagram
    participant C as SSH client
    participant S as sshd
    participant P as PAM
    participant N as NSS
    participant Sh as Login shell
    C->>S: connect, offer key
    S->>N: look up alex, get UID, home and shell
    S->>S: check key against ~/.ssh/authorized_keys
    S->>P: account and session modules
    P->>P: pam_nologin, pam_limits, pam_umask
    S->>S: setgroups, setgid, setuid to alex
    S->>Sh: execve /bin/bash as alex
    Sh-->>C: prompt
```

### 2.8 `sudo` and Privilege Escalation

`sudo` runs one command as another user (root by default) after checking `/etc/sudoers`, and logs every use. It is better than sharing the root password because access is per user, revocable and audited.

| Command | What runs | Environment |
| --- | --- | --- |
| `sudo cmd` | One command as root | Mostly reset; `PATH` set from `secure_path` |
| `sudo -u postgres psql` | One command as another user | Same as above |
| `sudo -i` | A root login shell | Root's environment, starts in `/root` |
| `sudo -s` | A root shell | Keeps your working directory and your `$SHELL` |
| `sudo -l` | Nothing; lists what you are allowed to run | |
| `su -` | Root login shell, asks for **root's** password | Root's environment |
| `run0 cmd` | systemd 256+: command as a transient unit, no setuid binary involved | Clean, like a service |

Always edit sudo rules with `visudo`, which locks the file and refuses to save a syntax error. A broken `/etc/sudoers` locks every admin out of sudo. Put rules in drop-in files instead of the main file:

```bash
sudo visudo -f /etc/sudoers.d/deploy
sudo visudo -c                  # check all sudoers files for syntax errors
```

```text
# /etc/sudoers.d/deploy  (mode 0440, owned by root)
# who      where = (as whom)   commands
%engineering ALL = (root) /usr/bin/systemctl restart api.service, /usr/bin/journalctl -u api.service *
deploy       ALL = (root) NOPASSWD: /usr/local/bin/deploy-release
Defaults:deploy !requiretty
Defaults       timestamp_timeout=5
```

| Part | Meaning |
| --- | --- |
| `%engineering` | A group; a bare name is a user |
| `ALL =` | On any host (matters only when one file is shared across machines) |
| `(root)` | May run the commands as root |
| Full paths | Required. A rule for `systemctl` without a path is rejected. |
| `NOPASSWD:` | No password prompt; scope it to one script, never to `ALL` |
| `timestamp_timeout=5` | Minutes before sudo asks for the password again |

Rules that look narrow but grant full root: any editor (`vim` can run `:!sh`), `less` and `more` (`!sh`), `find` (`-exec`), `tar`, `awk`, `python`, `cp` onto system files, and `systemctl edit`. If a user can write to the script a `NOPASSWD` rule points at, they are root. Grant a root-owned wrapper script with mode `0755` instead.

On Ubuntu 25.10 and later, `sudo` is `sudo-rs`, a Rust implementation that reads the same `sudoers` syntax but drops some rarely used features. The original is installed as `sudo.ws`.

### 2.9 POSIX Access Control Lists

The three classes cannot express "the owner, plus one extra user, plus one extra group". ACLs can. They are supported on ext4, XFS and btrfs and are enabled by default.

```bash
setfacl -m u:jenkins:rx /srv/app            # add a named user entry
setfacl -m g:auditors:r /srv/app/report.csv # add a named group entry
getfacl /srv/app/report.csv                 # show all entries
setfacl -d -m g:engineering:rwX /srv/shared # default ACL: inherited by new files
setfacl -x u:jenkins /srv/app               # remove one entry
setfacl -b /srv/app/report.csv              # remove every extended entry
```

Once a file has named entries, a **mask** entry caps what every named user, named group and the owning group can get. `ls -l` then shows a `+` after the mode, and the group bits shown by `ls -l` are the mask, not the owning group's bits. That is why a `chmod g-r` on a file with ACLs suddenly breaks access for every named entry. [`examples/02-permissions/acl.sh`](examples/02-permissions/acl.sh):

```bash
setfacl -m g:0:r report.csv
assert_match 'mask::r--' "$acl" "a mask entry appears with the first named entry"
assert_match '^-rw-r-----\+' "$(ls -l report.csv)" "ls -l shows + for ACLs"

chmod g-r report.csv
assert_match 'group:0:r--[[:space:]]+#effective:---' "$(getfacl -n --omit-header report.csv)" "the mask limits named entries"
```

| Need | Use |
| --- | --- |
| One team shares a directory | setgid directory plus `umask 002` (simplest, no ACLs) |
| A second team or one extra user needs access | Named ACL entry |
| New files must inherit that access | Default ACL on the directory (`setfacl -d`) |
| Access across machines (NFS, SMB) | Check the protocol: NFSv4 has its own ACL model |

When a directory has a default ACL, the umask is not applied to files created in it: their group bits come from the default ACL's mask instead. `cp` without `-a` and many archive tools drop ACLs. Use `cp -a`, `rsync -aA`, or `tar --acls` to keep them.

### 2.10 Linux Capabilities: Splitting Root

Root's power is split into about 40 **capabilities**, and a process can hold some of them without being UID 0. That lets a web server bind port 443 without being root and without a setuid binary.

| Capability | Lets a process |
| --- | --- |
| `CAP_NET_BIND_SERVICE` | Bind ports below 1024 |
| `CAP_NET_ADMIN` | Configure interfaces, routes and firewall rules |
| `CAP_NET_RAW` | Open raw sockets (`ping` without setuid) |
| `CAP_DAC_OVERRIDE` | Bypass file read, write and execute checks |
| `CAP_CHOWN` | Change file ownership |
| `CAP_SYS_ADMIN` | A large grab bag (mount, namespaces, many ioctls); treat it as root |
| `CAP_SYS_PTRACE` | Trace other users' processes |

```bash
getcap /usr/bin/ping                         # often cap_net_raw=ep instead of setuid
sudo setcap cap_net_bind_service=+ep /usr/local/bin/api   # bind :443 as a normal user
getcap /usr/local/bin/api
sudo setcap -r /usr/local/bin/api            # remove
grep Cap /proc/self/status                   # capability sets of this shell, as hex
capsh --decode=0000000000000400              # decode: cap_net_bind_service
```

For services, put capabilities in the unit file instead of on the binary, so a package upgrade that replaces the file does not silently drop them:

```ini
[Service]
User=api
AmbientCapabilities=CAP_NET_BIND_SERVICE
CapabilityBoundingSet=CAP_NET_BIND_SERVICE
NoNewPrivileges=true
```

| Approach | Scope | Risk | Good for |
| --- | --- | --- | --- |
| Run as root | Everything | Any bug is a full compromise | Nothing long-running |
| setuid-root binary | Everything, for that program | Bugs in the binary give root to any local user | Legacy tools such as `passwd` |
| File capabilities (`setcap`) | Named capabilities for one binary | Lost when the file is replaced; easy to forget | Small tools such as `ping` |
| `AmbientCapabilities=` in a unit | Named capabilities for one service | Visible and reviewed in the unit | Daemons |
| `sudo` rule | Full root for named commands | Escapes through editors and interpreters | Humans doing admin tasks |

### 2.11 Pitfalls

| Pitfall | Symptom | Fix |
| --- | --- | --- |
| `chmod -R 777` to "fix" access | It works, and now every local user and every compromised service can rewrite the files | Find which class the process falls into (`id`, `ls -l`, `namei -l /full/path`) and grant only that. |
| Missing `x` on a parent directory | `Permission denied` on a file whose own mode is `644` | Every directory on the path needs `x` for that user. `namei -l /srv/app/config.yml` shows the mode of each component. |
| `usermod -G docker alex` without `-a` | Alex loses every other supplementary group, including `sudo` | Always `usermod -aG`. Check with `id alex`. |
| Added to a group but nothing changed | `permission denied while trying to connect to the Docker daemon socket` | Log out and back in, or `newgrp docker`. Groups are read at login. |
| SSH key login silently refused | Password prompt appears; server log says `Authentication refused: bad ownership or modes for directory /home/alex` | `chmod go-w ~ ~/.ssh` and `chmod 600 ~/.ssh/authorized_keys`. |
| Private key too open | `WARNING: UNPROTECTED PRIVATE KEY FILE!` and `Permissions 0644 ... are too open` | `chmod 600 ~/.ssh/id_ed25519`. |
| Syntax error in `/etc/sudoers` | `sudo: parse error in /etc/sudoers near line 31` and sudo refuses to run | Always use `visudo`. Recover with `pkexec visudo` or a root console. |
| setuid on a shell script | No effect; the script runs as the caller | The kernel ignores it for scripts. Use a sudo rule or a capability on a compiled binary. |
| `chmod g-w` on a file with ACLs | Named ACL users lose write access | The group bits are the ACL mask. Use `setfacl -m m::rwx` or adjust the named entries. |
| `rsync -a` or `tar` restore loses ACLs | Users who had access through ACLs get `Permission denied` | Use `rsync -aAX` and `tar --acls --xattrs`. |
| Capability added with `setcap`, then the package updated | Service fails with `bind: permission denied` after an upgrade | Move it into the unit with `AmbientCapabilities=`. |

### 2.12 Best Practices

- **Grant the narrowest class that works**: a group with the right members beats "other" access every time.
- **Use symbolic `chmod` for edits and octal for full resets**: `g-w` cannot clobber bits you did not think about.
- **Use `chmod -R u=rwX,go=rX` for trees**: capital `X` keeps directories searchable without making data files executable.
- **Give each service its own system user with `/usr/sbin/nologin`**: a compromise of one service then cannot read another's data.
- **Edit sudo rules only with `visudo`, in `/etc/sudoers.d/`**: syntax is checked before saving, and drop-ins survive package upgrades.
- **Never put editors, pagers, interpreters or `find` in a sudo rule**: each one can start a root shell.
- **Prefer `AmbientCapabilities=` to setuid and to running as root**: the privilege is limited, visible and survives upgrades.
- **Audit setuid files and world-writable directories regularly**: compare `find / -xdev -perm -4000` against a saved baseline.
- **Set `umask 027` for service accounts**: other users should not be able to read service data by default.
- **Remember that root bypasses the bits**: test permission changes as the real user with `sudo -u user test -r file`.

### 2.13 Hands-on Exercise

Set up a shared project directory for a team on a VM or in WSL:

1. Create group `webteam` and two users, `ana` and `ben`, both in it, with `nologin` not set so you can test with `sudo -u`.
2. Create `/srv/webteam` owned by `root:webteam` so that files either user creates belong to group `webteam`, are editable by the other, and cannot be deleted by anyone outside the group.
3. Give a third user, `auditor`, read-only access to the tree without adding them to the group, including to files created later.
4. Allow `ana` to restart `nginx` with sudo and nothing else.

Expected checks: `sudo -u ana touch /srv/webteam/a && stat -c '%U:%G %a' /srv/webteam/a` prints `ana:webteam 660` (the default ACL replaces the umask, and its `other::---` entry comes from the directory's `2770`), `sudo -u ben rm /srv/webteam/a` succeeds, `sudo -u auditor cat` on a new file works but `sudo -u auditor touch /srv/webteam/x` fails, and `sudo -l -U ana` lists only `/usr/bin/systemctl restart nginx`. The building blocks are in [`examples/02-permissions/modes.sh`](examples/02-permissions/modes.sh) (setgid, umask) and [`examples/02-permissions/acl.sh`](examples/02-permissions/acl.sh) (default ACLs). Hint: `chmod 2770` plus `setfacl -m u:auditor:rX` and `setfacl -d -m u:auditor:rX`.

[Back to top ⤴️](#-table-of-contents)

---

## 3. Stage 3: Processes, Signals & Job Control

This stage covers what a process is, how it is created, what states it moves through, how signals stop or reload it, and how the shell runs jobs in the background and in parallel. It uses the shell from Stage 1 and the UIDs from Stage 2. Afterwards you can read any process's state from `/proc`, shut a service down without losing work, write Bash scripts that clean up after themselves, and trace what a stuck program is waiting for.

```mermaid
flowchart LR
    Shell["bash (PID 900)"] -->|fork| Child["copy of bash (PID 1201)"]
    Child -->|execve| Prog["new program, same PID"]
    Prog -->|signals| Prog
    Prog -->|exit status| Zombie["zombie until reaped"]
    Zombie -->|wait| Shell
```

### 3.1 The Process Lifecycle: `fork()`, `exec()` and `wait()`

The kernel represents every process and thread with a `task_struct`: its PID, parent, credentials, memory map, open file table, signal handlers and scheduling state. Unix creates processes in two separate steps, and the gap between them is where the shell does its work.

```mermaid
sequenceDiagram
    autonumber
    participant Parent as bash (PID 100)
    participant Kernel as Linux kernel
    participant Child as Child (PID 205)

    Parent->>Kernel: fork(), really clone()
    Kernel-->>Parent: returns 205
    Kernel-->>Child: returns 0
    Note over Child: Copy of the parent, pages shared copy-on-write
    Child->>Child: dup2 for redirections, chdir, set env
    Child->>Kernel: execve("/usr/bin/sort", argv, envp)
    Kernel->>Child: replace memory with the sort program, keep PID and open fds
    Parent->>Kernel: waitpid(205, &status, 0)
    Note over Parent: blocks, or keeps going for a background job
    Child->>Kernel: exit(0)
    Kernel-->>Parent: SIGCHLD, then waitpid returns status 0
```

1. **`fork()`** (implemented with the `clone()` system call) creates a near-identical copy of the caller. Memory is not copied up front; parent and child share pages marked copy-on-write until one of them writes.
2. Between fork and exec, the child sets up redirections (`dup2`), the working directory and environment. That is how `sort < in > out` works without `sort` knowing anything about files.
3. **`execve()`** replaces the program in the process. The PID, parent, open file descriptors (unless marked close-on-exec), UID and current directory survive; code, data, stack and signal handlers do not.
4. **`exit()`** ends the process. The kernel keeps a small record holding its exit status until the parent collects it with **`wait()`** or `waitpid()`. Until then the process is a **zombie**.

Bash exposes the same steps. `( ... )` forks a subshell, `exec cmd` performs an `execve` without forking (the shell is replaced), and `$!` holds the PID of the last background job:

```bash
echo "shell $$"; ( echo "subshell BASHPID=$BASHPID, still \$\$=$$" )
exec > >(tee -a run.log) 2>&1   # exec with only redirections: rewire this shell's own fds
sleep 30 & echo "background job $!"
```

Every process except PID 1 has a parent. When a parent dies first, its children are re-parented to the nearest **subreaper** (often systemd's per-user manager or a container init) or to PID 1, which reaps them. `ps -ef --forest` or `pstree -p` shows the tree.

### 3.2 Process States & `/proc`

A process is always in one of a few states. `ps` and `top` show them as a letter in the `STAT` or `S` column.

```mermaid
stateDiagram-v2
    [*] --> R: fork or clone
    R --> S: waits for an event (read, sleep, lock)
    S --> R: event arrives or signal
    R --> D: waits on I/O that cannot be interrupted
    D --> R: I/O completes
    R --> T: SIGSTOP, SIGTSTP or ptrace stop
    S --> T: SIGSTOP
    T --> R: SIGCONT
    R --> Z: exit
    Z --> [*]: parent calls wait
```

| Letter | State | What it means in production |
| --- | --- | --- |
| `R` | Running or runnable | On a CPU or waiting in the run queue. Many `R` tasks on few CPUs means CPU saturation. |
| `S` | Interruptible sleep | Waiting for input, a timer or a lock. Most processes spend most of their time here. |
| `D` | Uninterruptible sleep | Inside the kernel waiting for I/O, typically disk or NFS. Does not react to signals, even SIGKILL. Counts toward load average. |
| `T` / `t` | Stopped / traced | Paused by SIGSTOP or Ctrl+Z, or stopped by a debugger. |
| `Z` | Zombie | Exited, waiting for the parent to read its status. Uses no memory beyond the process table entry. |
| `I` | Idle kernel thread | Kernel worker with nothing to do; not counted in load. |

`ps` adds modifiers after the letter: `s` session leader, `+` in the foreground process group, `l` multi-threaded, `<` high priority, `N` low priority.

`/proc/<PID>/` is a live view of a process generated by the kernel when you read it. `/proc/self` always points at the process doing the reading.

| Path | Contents |
| --- | --- |
| `/proc/PID/status` | Name, State, PPid, Uid/Gid, VmRSS (resident memory), Threads, capability sets |
| `/proc/PID/cmdline` | The argv, NUL-separated |
| `/proc/PID/environ` | The environment at exec time, NUL-separated (owner or root only) |
| `/proc/PID/cwd`, `exe`, `root` | Symlinks to the working directory, the executable, the root directory |
| `/proc/PID/fd/` | One symlink per open file descriptor: files, `socket:[12345]`, `pipe:[678]` |
| `/proc/PID/limits` | The resource limits (`ulimit`) in force |
| `/proc/PID/stat` | One line of numbers used by `ps` and `top`; field 3 is the state, field 19 the nice value |
| `/proc/PID/wchan` | The kernel function a sleeping process is blocked in |

[`examples/03-processes/proc.sh`](examples/03-processes/proc.sh) reads these files, stops and resumes a process, and builds a real zombie:

```bash
state_of() { awk '/^State:/ { print $2 }' "/proc/$1/status"; }

sleep 30 &
pid=$!
assert_eq "$$" "$(awk '/^PPid:/ { print $2 }' "/proc/$pid/status")" "child's PPid is this shell"
kill -STOP "$pid"; sleep 0.2
assert_eq "T" "$(state_of "$pid")" "SIGSTOP moves it to T (stopped)"

# The child exits, but exec replaced its parent with a program that never calls wait().
bash -c 'sleep 0.2 & echo $! > child.pid; exec sleep 3' &
parent=$!
wait_for_file child.pid; sleep 0.6
child="$(cat child.pid)"
assert_eq "Z" "$(state_of "$child")" "an unreaped child is a zombie (Z)"
kill -9 "$child"
assert_eq "Z" "$(state_of "$child")" "still a zombie after kill -9"
```

| Line | Role | What happens at runtime |
| --- | --- | --- |
| `awk '/^State:/ { print $2 }'` | Parse `/proc/PID/status` | The line looks like `State:  S (sleeping)`; field 2 is the letter. |
| `kill -STOP "$pid"` | Freeze | SIGSTOP cannot be caught; the scheduler stops running the task until SIGCONT. |
| `exec sleep 3` | Replace the parent | The bash that started `sleep 0.2` turns into `sleep`, which never calls `wait`, so the child stays `Z`. |
| `kill -9 "$child"` | Signal a zombie | Succeeds and does nothing: the process already exited. Only reaping by the parent removes it. |

### 3.3 Inspecting Processes: `ps`, `top`, `pgrep` & `lsof`

```bash
ps aux                                    # every process, BSD-style columns
ps -ef --forest                           # every process with the parent tree
ps -eo pid,ppid,user,stat,ni,%cpu,%mem,rss,etime,cmd --sort=-%cpu | head   # pick columns
ps -o pid,stat,wchan:20,cmd -p 4242       # one process and where it sleeps in the kernel
ps -eLf | grep -c java                    # -L: one line per thread
pgrep -a nginx                            # PIDs with full command lines
pgrep -u postgres -x postgres             # exact name, owned by postgres
pkill -TERM -f "python worker.py"         # signal by full command line
top -o %MEM                               # interactive, sorted by memory
lsof -p 14208                             # every file, socket and pipe a process holds
lsof -i :8080                             # who uses TCP or UDP port 8080
lsof +L1                                  # open files that were deleted (link count 0)
ss -ltnp                                  # listening TCP sockets with owning process
```

| Column | Meaning | Gotcha |
| --- | --- | --- |
| `%CPU` | CPU time divided by elapsed lifetime in `ps`; recent interval in `top` | A process that was busy an hour ago and idle now still shows high `%CPU` in `ps`. Use `top` or `pidstat 1` for current load. |
| `RSS` | Resident memory in KiB | Shared libraries and shared memory are counted in every process that maps them, so RSS values do not add up to total usage. `smem` or `/proc/PID/smaps_rollup` gives PSS (proportional set size). |
| `VSZ` | Virtual size | Includes reserved but unused address space. Large VSZ alone is not a problem. |
| `NI` | Nice value | `-20` is the highest priority, `19` the lowest. |
| `ETIME` | Time since start | `etimes` gives seconds, which is easier to compare in scripts. |

In `top`, press `1` for per-CPU lines, `P` and `M` to sort by CPU or memory, `H` to show threads, `k` to send a signal, and `c` for full command lines. In the summary, `wa` is time CPUs sat idle waiting for I/O, and `st` is time stolen by the hypervisor, which on a cloud VM means the host is oversubscribed. `htop` and `btop` are friendlier front ends to the same data.

### 3.4 Signals: SIGTERM vs SIGKILL vs SIGHUP

A signal is a small asynchronous notification the kernel delivers to a process. For each signal a process can keep the default action, ignore it, or install a handler, except for SIGKILL and SIGSTOP, which always take effect.

| Signal | Number (x86-64, Arm) | Catchable? | Default action | Typical use |
| :--- | :---: | :---: | :--- | :--- |
| **`SIGHUP`** | 1 | Yes | Terminate | The terminal hung up. Many daemons (nginx, sshd, rsyslog) treat it as "reload configuration". |
| **`SIGINT`** | 2 | Yes | Terminate | Ctrl+C from the terminal. |
| **`SIGQUIT`** | 3 | Yes | Core dump | Ctrl+\\. JVMs print a thread dump instead. |
| **`SIGKILL`** | 9 | **No** | Terminate | Last resort. No cleanup, no flushing, no handlers. |
| **`SIGUSR1`** / **`SIGUSR2`** | 10 / 12 | Yes | Terminate | Application-defined: nginx reopens logs on USR1, dd prints progress. |
| **`SIGSEGV`** | 11 | Yes | Core dump | Invalid memory access. |
| **`SIGPIPE`** | 13 | Yes | Terminate | Wrote to a pipe whose reader exited. Why `yes \| head -1` stops `yes`. |
| **`SIGTERM`** | 15 | Yes | Terminate | The polite shutdown request. Default for `kill`, `systemctl stop` and `docker stop`. |
| **`SIGCHLD`** | 17 | Yes | Ignore | A child stopped or exited; the parent should `wait`. |
| **`SIGCONT`** | 18 | Yes | Continue | Resume a stopped process. |
| **`SIGSTOP`** | 19 | **No** | Stop | Pause unconditionally. |
| **`SIGTSTP`** | 20 | Yes | Stop | Ctrl+Z from the terminal. |

Signal numbers differ on some architectures (MIPS, SPARC, Alpha), so prefer names: `kill -TERM` rather than `kill -15`. `kill -l` lists them, and `kill -l 143` translates an exit status back to a name.

Service managers stop a process in two phases. systemd sends SIGTERM, waits `TimeoutStopSec` (90 seconds by default), then sends SIGKILL. Docker does the same with a 10-second default (`docker stop -t`), and Kubernetes uses `terminationGracePeriodSeconds` (30 by default).

```mermaid
sequenceDiagram
    participant M as systemd or docker
    participant A as Application
    M->>A: SIGTERM
    A->>A: stop accepting work, finish requests, flush, close
    alt exits within the grace period
        A-->>M: exit 0
    else still running when the timeout expires
        M->>A: SIGKILL
        Note over A: killed, exit status 137, no cleanup
    end
```

```bash
kill 4242                 # SIGTERM
kill -HUP "$(pgrep -o nginx)"   # reload the nginx master (oldest matching PID)
kill -0 4242 && echo alive      # signal 0: permission and existence check only
pkill -STOP -u batchuser        # pause every process of one user
killall -v -TERM gunicorn       # by exact process name
timeout -k 5 30 ./job.sh        # TERM after 30 s, KILL 5 s later if still running
```

### 3.5 Exit Codes & 128+N

Every process ends with an 8-bit exit status. Zero means success; anything else means failure, and the program decides which number means what. The shell stores the last status in `$?`.

| Status | Meaning |
| --- | --- |
| `0` | Success |
| `1` | General failure; `grep` also uses it for "no match" |
| `2` | Misuse or serious error: bad option, missing file for `grep`, Bash syntax error |
| `124` | `timeout` stopped the command |
| `126` | Found but not executable (missing `x` bit, or a directory) |
| `127` | Command not found |
| `128 + N` | Killed by signal N: 130 for SIGINT, 137 for SIGKILL (often the OOM killer), 143 for SIGTERM |
| `255` | Exit status out of range, or `ssh` failed to connect |

[`examples/03-processes/exit-codes.sh`](examples/03-processes/exit-codes.sh):

```bash
assert_status 127 "unknown command is 127" bash -c 'no-such-command-xyz'
assert_status 44 "exit 300 wraps to 44" bash -c 'exit 300'

sleep 30 &
pid=$!
kill -TERM "$pid"
wait "$pid" || status=$?
assert_eq "143" "$status" "SIGTERM (15) gives 143"
assert_eq "TERM" "$(kill -l "$status")" "kill -l 143 names the signal"

set +o pipefail
false | true
assert_eq "1 0" "${PIPESTATUS[*]}" "PIPESTATUS keeps every stage's status"
```

Two Bash details matter in scripts. A pipeline's status is the status of its **last** command unless `set -o pipefail` is on, so `curl ... | tar xz` reports success even if the download failed; `PIPESTATUS` holds every stage. And `exit 300` does not exist: the status is taken modulo 256, so it becomes 44. Use values from 0 to 125 for your own codes.

When a container exits with 137, check `dmesg` or `journalctl -k` for `Out of memory: Killed process` and the container runtime's `OOMKilled` flag before you look at the application.

### 3.6 Handling Signals in Bash with `trap`

`trap 'commands' SIGNALS` runs code when the shell receives a signal. The pseudo-signal `EXIT` runs when the shell exits for any reason other than SIGKILL, which makes it the right place for cleanup. The worker in [`examples/03-processes/signals.sh`](examples/03-processes/signals.sh) reloads on SIGHUP and shuts down cleanly on SIGTERM:

```bash
#!/usr/bin/env bash
state="$1"
reloads=0
on_hup()  { reloads=$((reloads + 1)); }
on_term() { echo "clean stop after $reloads reloads" > "$state"; exit 0; }
trap on_hup HUP
trap on_term TERM
touch "$state.ready"
while true; do
  sleep 1 &
  wait $!
done
```

| Line | Role | What happens at runtime |
| --- | --- | --- |
| `trap on_hup HUP` | Install a handler | When SIGHUP arrives, Bash calls `on_hup` at the next safe point and then resumes. |
| `on_term ... exit 0` | Graceful stop | Writes state, then exits with 0 so the supervisor records a clean stop instead of 143. |
| `touch "$state.ready"` | Readiness | Created after the traps are installed, so the test never signals the worker too early. |
| `sleep 1 & wait $!` | Interruptible wait | Bash runs traps only between commands. A foreground `sleep 60` would delay the trap up to 60 seconds; `wait` returns as soon as a trapped signal arrives. |

The test sends two HUPs and a TERM and checks the result, then repeats with SIGKILL to show that no handler runs:

```bash
kill -HUP "$pid"; sleep 0.5
kill -HUP "$pid"; sleep 0.5
kill -TERM "$pid"
wait "$pid" || status=$?
assert_eq "0" "$status" "TERM handler exits 0"
assert_eq "clean stop after 2 reloads" "$(cat "$work/state")" "HUP ran twice, TERM ran cleanup"
```

The standard cleanup pattern for any script that creates temporary files:

```bash
#!/usr/bin/env bash
set -euo pipefail
tmp="$(mktemp -d)"
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT                         # runs on normal exit, on errors under set -e,
trap 'exit 130' INT; trap 'exit 143' TERM # and on Ctrl+C or SIGTERM (via exit)
curl -fsSL https://example.com/data.tgz -o "$tmp/data.tgz"
tar -xzf "$tmp/data.tgz" -C "$tmp"
```

Other `trap` facts: `trap - TERM` restores the default action, `trap '' INT` ignores the signal (and children inherit the ignore), `trap -p` prints the current traps, and traps are reset in subshells except for ignored signals. A shell script that runs a long child in the foreground and should forward SIGTERM to it can use `child & wait $!` with `trap 'kill -TERM "$child_pid"' TERM`, or simply end with `exec child` so the child receives signals directly. That last form is why container entrypoint scripts should end with `exec "$@"`.

### 3.7 Job Control: Foreground, Background, `nohup` & `disown`

An interactive shell groups each pipeline into a **job** (a process group). One job at a time is in the foreground and receives keyboard signals from the terminal; the rest run in the background. When the terminal closes, the kernel sends SIGHUP to the session, and Bash forwards it to its jobs, which by default kills them.

```bash
./backup.sh > backup.log 2>&1 &   # start in the background
jobs -l                           # list jobs with PIDs
fg %1                             # bring job 1 to the foreground
# Ctrl+Z suspends the foreground job (SIGTSTP), then:
bg %1                             # continue it in the background
kill %2                           # signal a job by number
nohup python long_computation.py > output.log 2>&1 &   # ignore SIGHUP from the start
disown -h %1                      # keep job 1 in the table but do not send it SIGHUP
disown %1                         # remove job 1 from the shell's job table entirely
setsid -f ./server.sh > server.log 2>&1   # new session, no controlling terminal at all
```

| Tool | How it survives logout | Output | Good for |
| --- | --- | --- | --- |
| `nohup cmd &` | Starts the command with SIGHUP ignored | `nohup.out` unless you redirect | Quick one-off jobs |
| `disown` | Shell stops tracking the job, so it never forwards SIGHUP | Whatever it was | A job you already started and forgot to protect |
| `setsid` | New session with no controlling terminal | Redirect yourself | Daemon-like scripts |
| `tmux` / `screen` | The session lives on the server; you reattach later | Interactive | Long interactive work over SSH |
| `systemd-run --user --unit=job cmd` | Runs as a transient systemd unit | `journalctl --user -u job` | Anything that should be logged, limited and restartable |

On systemd systems, `KillUserProcesses=yes` in `logind.conf` kills everything in a user's session at logout, `nohup` included; `loginctl enable-linger alex` or `systemd-run` keeps work alive in that case. For anything you would be upset to lose, use a systemd unit (Stage 5) rather than any of these.

### 3.8 Parallel Work with `wait`, `wait -n` and `xargs -P`

Starting background jobs is easy; collecting their results correctly is where scripts go wrong. A bare `wait` waits for all children and returns 0 even if some failed. To know which failed, wait on each PID. [`examples/03-processes/jobs.sh`](examples/03-processes/jobs.sh):

```bash
bash -c 'sleep 0.2; exit 0' & a=$!
bash -c 'sleep 0.1; exit 4' & b=$!
bash -c 'sleep 0.3; exit 0' & c=$!
statuses=()
for p in "$a" "$b" "$c"; do
  s=0
  wait "$p" || s=$?
  statuses+=("$s")
done
assert_eq "0 4 0" "${statuses[*]}" "wait PID returns each job's status"

MAX=2
for i in 1 2 3 4 5 6; do
  while (( $(jobs -rp | wc -l) >= MAX )); do
    wait -n || true
  done
  bash -c "echo start-$i >> log; sleep 0.2; echo end-$i >> log" &
done
wait
```

| Line | Role | What happens at runtime |
| --- | --- | --- |
| `& a=$!` | Remember the PID | `$!` is set immediately after the job starts. |
| `wait "$p" \|\| s=$?` | Collect one status | Returns that child's exit status. `\|\| s=$?` keeps `set -e` from aborting on the failure. |
| `jobs -rp \| wc -l` | Count running jobs | `-r` running only, `-p` PIDs only. |
| `wait -n` | Wait for any one job | Returns as soon as one finishes, with its status (Bash 4.3+). This is the throttle. |

`xargs -P` does the same fan-out with less code, and GNU `parallel` adds ordered output and retries:

```bash
printf '%s\n' host1 host2 host3 host4 | xargs -P 2 -I{} ssh {} uptime
find logs -name '*.log' -print0 | xargs -0 -P "$(nproc)" -n 50 gzip
```

`xargs` exits with 123 if any invocation failed, so the pipeline's status tells you something went wrong even though you do not get per-item statuses.

### 3.9 Priorities: `nice`, `renice`, `ionice` & CPU Affinity

The scheduler gives each runnable task a share of CPU time weighted by its **nice** value, from `-20` (largest share) to `19` (smallest). Each step is roughly a 10 percent change in CPU share relative to a task at the neighbouring level. Since kernel 6.6 the scheduler for normal tasks is EEVDF, which also uses the nice weight to decide how soon a waiting task gets the CPU, but the commands are unchanged.

```bash
nice -n 10 tar -czf /backup/home.tgz /home      # start with lower priority
renice -n 5 -p 4242                             # change a running process
renice -n 10 -u batchuser                       # every process of a user
ionice -c 3 -p 4242                             # idle I/O class: disk only when nobody else needs it
ionice -c 2 -n 7 rsync -a /data /backup         # best-effort class, lowest level
taskset -c 0,1 ./worker                         # pin to CPUs 0 and 1
chrt -f 50 ./latency-critical                   # real-time FIFO priority 50 (root, use with care)
```

The `proc.sh` example reads the nice value straight from `/proc`:

```bash
assert_eq "10" "$(nice -n 10 awk '{ print $19 }' /proc/self/stat)" "nice -n 10 sets niceness 10"
```

| Tool | Controls | Who can raise priority |
| --- | --- | --- |
| `nice`, `renice` | CPU weight, -20 to 19 | Only root (or `CAP_SYS_NICE`, or an `RLIMIT_NICE` limit) can set a negative value or reduce an existing one |
| `ionice` | I/O class and level | Honoured by the BFQ scheduler and partly by mq-deadline; NVMe devices often use `none`, where `ionice` has little effect |
| `taskset`, `cpuset` cgroups | Which CPUs a task may use | Owner of the process |
| `chrt` | Real-time policies (`SCHED_FIFO`, `SCHED_RR`) | Root; a runaway real-time task can starve the machine |
| `cpu.weight` in cgroup v2 | CPU share of a whole service | Configured with `CPUWeight=` in a unit |

For services, set these in the unit (`Nice=`, `IOSchedulingClass=`, `CPUWeight=`, `CPUAffinity=`) so they apply on every start.

### 3.10 Tracing System Calls with `strace`

`strace` uses `ptrace` to stop a process at every system call and print it with its arguments and result. When a program fails with a vague message or hangs with no logs, the system calls show what it was actually doing: which file it could not open, which host it was connecting to, which lock it is waiting on.

```bash
strace -f -e trace=%file,%network node server.js        # file and network syscalls, follow children
strace -p 3482 -f -s 200 -tt -T -o /tmp/strace.log      # attach to a running process
strace -c -f ./build.sh                                 # summary table: count and time per syscall
strace -e trace=openat -e status=failed ls /nope         # only failing openat calls
strace -k -e trace=write -p 3482                         # stack trace for each write (if built with unwind support)
```

| `strace` flag | Purpose | Operational advantage |
| :--- | :--- | :--- |
| `-f` | **Follow children and threads** | Traces everything created with `clone()`; essential for servers and shell scripts. |
| `-e trace=%file`, `%network`, `%process` | **Syscall classes** | Limits output to file, network or process-management calls. Plain names work too: `-e trace=openat,connect`. |
| `-e status=failed` | **Only errors** | Shows just the calls that returned an error, for example `ENOENT` or `EACCES`. |
| `-tt` | **Microsecond timestamps** | Lines up syscalls with application logs and finds gaps. |
| `-T` | **Time spent in each call** | Printed as `<0.000124>` at the end of the line; long values point at slow disks or remote services. |
| `-s 200` | **String length** | Shows 200 bytes of buffers instead of the default 32. |
| `-c` | **Summary** | Counts, errors and total time per syscall instead of a line per call. |
| `-o file` | **Output file** | Keeps the trace off the terminal. With `-ff`, one file per PID. |

Reading the output:

```text
openat(AT_FDCWD, "/etc/app/config.yml", O_RDONLY) = -1 ENOENT (No such file or directory)
connect(3, {sa_family=AF_INET, sin_port=htons(5432), sin_addr=inet_addr("10.0.0.7")}, 16) = -1 ETIMEDOUT
futex(0x7f3c2a1b9910, FUTEX_WAIT_PRIVATE, 0, NULL
```

The first line is a missing config file, the second a database that does not answer, and the third, left unfinished, is a thread blocked on a lock. `strace` slows the traced process significantly because every syscall stops twice, so on busy production processes prefer short attaches, `-c`, or low-overhead alternatives: `perf trace`, and eBPF tools such as `bpftrace` and the BCC `opensnoop` and `execsnoop` scripts (Stage 6). `ltrace` traces library calls instead of system calls. Attaching to another user's process needs root or `CAP_SYS_PTRACE`, and many distributions restrict even same-user attaching through `kernel.yama.ptrace_scope`.

### 3.11 Pitfalls

| Pitfall | Symptom | Fix |
| --- | --- | --- |
| Reaching for `kill -9` first | Corrupted files, stale lock files and PID files, lost in-flight requests | Send SIGTERM, wait, and use SIGKILL only after the grace period. |
| `trap` with a long foreground command | `docker stop` takes the full 10 seconds and the container exits 137 | Run the command as `cmd & wait $!`, or `exec cmd` so it receives signals directly. |
| Shell script as PID 1 in a container | Ctrl+C and `docker stop` are ignored, zombies pile up | PID 1 gets no default signal actions. End the entrypoint with `exec`, or run with `docker run --init` (tini). |
| Trying to kill a zombie | `kill -9` succeeds, the `Z` entry stays | Fix or restart the parent so it calls `wait`; once the parent dies, PID 1 reaps the zombie. |
| `D` state process ignores SIGKILL | Process and load average stay high; `ps` shows `D` | Find what it waits on (`cat /proc/PID/wchan`, `cat /proc/PID/stack` as root, `dmesg` for I/O errors). Fix the storage or NFS server, or reboot. |
| Plain `wait` after starting jobs | Script reports success though one job failed | `wait "$pid"` for each PID, or count failures from `wait -n`. |
| Pipeline status hides a failure | `curl url \| tar xz` "succeeds" with an empty result | `set -o pipefail` and `curl -f`, or check `PIPESTATUS`. |
| Exit codes above 255 | `exit 256` reports success | Keep custom codes between 1 and 125. |
| `nohup` job dies at logout anyway | Job gone after SSH disconnect on a systemd host | logind `KillUserProcesses=yes`. Use `systemd-run`, `loginctl enable-linger`, or tmux. |
| Background job writing to the terminal | Output interleaves with the prompt, or the job stops with `SIGTTOU` | Redirect background output to a file. |
| `strace` on a hot production process | Latency spikes while tracing | Attach briefly with `-c`, or use `perf trace` or eBPF tools. |
| `pkill -f python` | Kills every Python process, including ones you did not mean | Match precisely: `pkill -f '^python3 /opt/app/worker.py'`, or use `pgrep -a` first to see what would match. |

### 3.12 Best Practices

- **Stop processes with SIGTERM and a timeout**: `timeout -k 10 60 cmd` and systemd's `TimeoutStopSec` give programs a chance to clean up.
- **Handle SIGTERM in long-running scripts**: finish or checkpoint the current item and exit with 0.
- **Install cleanup on `EXIT`, not only on signals**: one trap covers normal exit, `set -e` failures and signals that call `exit`.
- **End wrapper and entrypoint scripts with `exec`**: the real program then receives signals and its exit status reaches the supervisor.
- **Wait on each PID you start**: only `wait "$pid"` tells you which job failed.
- **Throttle parallel work**: use `wait -n` or `xargs -P "$(nproc)"` so a loop over 10,000 items does not start 10,000 processes.
- **Use signal names, not numbers**: `kill -TERM` is portable across architectures and readable.
- **Lower the priority of batch work**: `nice -n 10 ionice -c 3` keeps backups from slowing interactive users.
- **Prefer systemd units over `nohup` for anything important**: you get restarts, logs, resource limits and a clean stop.
- **Read `/proc/PID/status` before guessing**: state, parent, memory and capabilities are all there.
- **Treat exit status 137 as a memory question first**: check the kernel log for the OOM killer before debugging the code.

### 3.13 Hands-on Exercise

Write `examples/03-processes/supervise.sh` (your own copy, outside the repo, is fine) that:

1. Starts a child command given as arguments, for example `./supervise.sh bash -c 'sleep 2; exit 1'`.
2. Restarts the child when it exits with a non-zero status, waiting 1 second, then 2, then 4 seconds between attempts, and gives up after 3 restarts with exit status 1.
3. On SIGTERM, forwards SIGTERM to the child, waits for it, and exits with 0.
4. Logs each start and exit with the child's PID and exit status.

Expected output for the failing command: three `restarting in N s` lines with N = 1, 2 and 4, followed by `giving up after 3 restarts`, and `echo $?` printing `1`. Sending `kill -TERM` to the supervisor while the child runs should print the child's status as 143 and exit 0. The pieces are in [`examples/03-processes/signals.sh`](examples/03-processes/signals.sh) (trap and `sleep & wait`) and [`examples/03-processes/exit-codes.sh`](examples/03-processes/exit-codes.sh) (statuses and 128+N). Compare your script with what a systemd unit gives you for free with `Restart=on-failure`, `RestartSec=` and `RestartSteps=` in Stage 5.

[Back to top ⤴️](#-table-of-contents)

---

## 4. Stage 4: Streams, Pipes, Text Processing & Bash Scripting

This stage connects programs together. It covers file descriptors and redirection, pipelines, the `grep`/`sed`/`awk` toolset, and the habits that make Bash scripts fail safely instead of half-finishing.

### 4.1 The Three Standard Streams: stdin (0), stdout (1), stderr (2)

Every process starts with three open **file descriptors** (FDs), small integers that index the process's table of open files. The shell connects them to the terminal unless you redirect them.

```mermaid
flowchart LR
    Keyboard["Keyboard or file"] -->|"FD 0: stdin"| Process["Process: grep, python, node"]
    Process -->|"FD 1: stdout"| TerminalScreen["Terminal or output file"]
    Process -->|"FD 2: stderr"| ErrorLog["Terminal or error log"]
```

- **`stdin` (FD 0)**: standard input.
- **`stdout` (FD 1)**: normal results, the data the next program in a pipeline should receive.
- **`stderr` (FD 2)**: diagnostics and errors, kept separate so they do not corrupt the data stream.

### 4.2 I/O Redirection Syntax

Redirections are applied by the shell, left to right, before the command starts.

```bash
echo "LOG_LEVEL=debug" > app.env          # 1. stdout to a file, truncating it first
echo "PORT=8080" >> app.env               # 2. append instead of truncate
./run_pipeline.sh 2> errors.log           # 3. stderr only
./run_pipeline.sh > output.log 2>&1       # 4. stdout to the file, then stderr to where stdout points
./run_pipeline.sh &> output.log           #    Bash shorthand for the same thing
./silent_check.sh > /dev/null 2>&1        # 5. discard everything
mysql -u root -p production_db < backup.sql   # 6. stdin from a file
```

Order matters in line 4: `2>&1 > file` would point stderr at the terminal (where stdout pointed at that moment) and only then move stdout to the file.

### 4.3 Text Processing Pipelines: grep, sed, awk, cut and sort

A pipe (`|`) connects the stdout of one process to the stdin of the next through a kernel buffer (64 KiB by default). All stages run at the same time, and data streams through without touching the disk.

```mermaid
flowchart LR
    Log["access.log"] --> G["grep ' 500 '"]
    G --> A["awk print first field"]
    A --> S1["sort"]
    S1 --> U["uniq -c"]
    U --> S2["sort -nr"]
    S2 --> H["head -n 10"]
```

```bash
# Top 10 client IPs causing HTTP 500 responses in an nginx access log
grep ' 500 ' /var/log/nginx/access.log \
  | awk '{print $1}' \
  | sort \
  | uniq -c \
  | sort -nr \
  | head -n 10
```

### 4.4 Line-by-Line Breakdown: Log Parsing Pipeline

| Pipeline command | Operation type | Technical transformation |
| :--- | :--- | :--- |
| `grep ' 500 '` | **Pattern filtering** | Reads the file and keeps lines containing ` 500 `. Reading the file directly is cheaper than `cat file \| grep`. |
| `awk '{print $1}'` | **Column projection** | Splits each line on whitespace and prints field 1, the client IP in the combined log format. |
| `sort` | **Lexicographic sort** | Puts identical IPs next to each other, which `uniq` requires. |
| `uniq -c` | **Deduplicate and count** | Collapses adjacent duplicates and prefixes each with its count. |
| `sort -nr` | **Numeric reverse sort** | `-n` compares numbers, `-r` puts the largest first. |
| `head -n 10` | **Limit** | Keeps the first 10 lines, then exits; upstream stages get SIGPIPE and stop early. |

### 4.5 `awk`, `sed` and `grep` Recipes

```bash
# awk: total bytes sent per client IP (field 10 in the combined log format), largest first
awk '{bytes[$1] += $10} END {for (ip in bytes) printf "%s %.1f MB\n", ip, bytes[ip]/1024/1024}' access.log \
  | sort -k2 -nr | head -n 10

# awk: share of 5xx responses (field 9 is the status code)
awk '{total++; if ($9 ~ /^5/) errors++} END {printf "5xx rate: %.2f%% (%d/%d)\n", errors/total*100, errors, total}' access.log

# sed: replace a hostname in every config, keeping .bak copies
sed -i.bak 's/db-old\.internal/db-new\.internal/g' /etc/app/*.conf

# sed: print a config without comments and blank lines
sed -e '/^[[:space:]]*#/d' -e '/^[[:space:]]*$/d' /etc/nginx/nginx.conf

# grep: every UUID in a source tree, with file and line number
grep -rEno '[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}' src/
```

### 4.6 Production Bash Scripting: Error Traps & Safe Defaults

```bash
#!/usr/bin/env bash
# Backup script with strict mode and guaranteed cleanup.

# -e: exit when a command fails; -u: unset variables are errors;
# -o pipefail: a pipeline fails if any stage fails
set -euo pipefail

readonly BACKUP_DIR="/var/backups/postgres"
readonly TIMESTAMP="$(date +%Y%m%d_%H%M%S)"
readonly TARGET_ARCHIVE="${BACKUP_DIR}/db_${TIMESTAMP}.tar.gz"
readonly TEMP_DIR="$(mktemp -d /tmp/backup_work.XXXXXX)"

# Runs on normal exit, on failure under set -e, and after SIGINT/SIGTERM call exit
cleanup() {
    local exit_code=$?
    echo "[INFO] Removing temp dir: ${TEMP_DIR}"
    rm -rf "${TEMP_DIR}"
    exit "${exit_code}"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir -p "${BACKUP_DIR}"

echo "[INFO] Dumping database to ${TEMP_DIR}..."
pg_dump --format=custom --file="${TEMP_DIR}/dump.pgc" appdb

echo "[INFO] Creating ${TARGET_ARCHIVE}..."
tar -czf "${TARGET_ARCHIVE}" -C "${TEMP_DIR}" .

echo "[SUCCESS] Backup completed."
```

| Directive | Purpose | Engineering value |
| :--- | :--- | :--- |
| `set -e` | **Exit on error** | Stops at the first failing command instead of carrying on with bad state. It does not apply inside `if` conditions or to commands before `&&`/`\|\|`. |
| `set -u` | **Unset variable trap** | Turns a typo such as `rm -rf "${BAKUP_DIR}/"*` into an error instead of `rm -rf /*`. |
| `set -o pipefail` | **Pipe error propagation** | In `cmd1 \| cmd2`, a failure of `cmd1` fails the whole pipeline. |
| `trap cleanup EXIT` | **Guaranteed teardown** | Runs the cleanup even when the script fails or is interrupted (Stage 3.6). |
| `readonly VAR` | **Constant** | Prevents accidental reassignment later in the script. |

### 4.7 Script Template: Logging and Option Parsing

```bash
#!/usr/bin/env bash
set -euo pipefail
IFS=$'\n\t'

SCRIPT_NAME="$(basename "$0")"
readonly SCRIPT_NAME
readonly LOG_FILE="/tmp/${SCRIPT_NAME}.log"

SCRATCH_DIR="$(mktemp -d -t deploy-XXXXXXXXXX)"
cleanup() {
  echo "[INFO] Cleaning temporary directory: $SCRATCH_DIR"
  rm -rf "$SCRATCH_DIR"
}
trap cleanup EXIT

log() {
  local level="$1"
  shift
  echo "$(date '+%Y-%m-%d %H:%M:%S') [$level] $*" | tee -a "$LOG_FILE"
}

TARGET_ENV="staging"
DRY_RUN=0

while getopts ":e:d" opt; do
  case ${opt} in
    e ) TARGET_ENV="$OPTARG" ;;
    d ) DRY_RUN=1 ;;
    : ) echo "Option -$OPTARG needs a value" >&2; exit 2 ;;
    \? ) echo "Invalid option: -$OPTARG" >&2; exit 2 ;;
  esac
done

log "INFO" "Deploying to environment: $TARGET_ENV (dry run: $DRY_RUN)"
```

`SCRIPT_NAME` is assigned and then marked `readonly` on its own line, because `readonly X="$(cmd)"` hides the exit status of `cmd` from `set -e`. The leading `:` in `":e:d"` switches `getopts` to silent mode so the script prints its own messages.

[Back to top ⤴️](#-table-of-contents)

---

## 5. Stage 5: systemd, Logging, Scheduling & Storage

This stage runs software as managed services: unit files, the journal, scheduled jobs and the storage they write to.

### 5.1 systemd as PID 1 & Target Dependencies

`systemd` is the init system and service manager on Debian, Ubuntu, RHEL, Fedora, SUSE and Arch.

- It starts as **PID 1** and replaced SysV init scripts.
- It starts units in parallel, ordered only by declared dependencies, and can start services on demand through socket activation.
- It groups boot phases into **targets**: `multi-user.target` for servers, `graphical.target` for desktops.

```mermaid
flowchart TD
    Default["default.target"] --> MultiUser["multi-user.target (server mode)"]
    MultiUser --> Basic["basic.target"]
    Basic --> Sockets["sockets.target (socket activation)"]
    Basic --> SysInit["sysinit.target (local filesystems, swap, crypto)"]
    SysInit --> LocalFS["local-fs.target"]
```

### 5.2 Writing a Production systemd Service Unit

Create `/etc/systemd/system/api-server.service`:

```ini
[Unit]
Description=Node.js API Gateway
Documentation=https://docs.example.internal/api
After=network-online.target postgresql.service
Wants=network-online.target postgresql.service

[Service]
Type=simple
User=appsvc
Group=appsvc
WorkingDirectory=/opt/acme/api
Environment=NODE_ENV=production PORT=3000
ExecStart=/usr/bin/node /opt/acme/api/dist/server.js
ExecReload=/bin/kill -s HUP $MAINPID
Restart=always
RestartSec=5s

# Security hardening
ProtectSystem=strict
ProtectHome=true
NoNewPrivileges=true
PrivateTmp=true
ReadWritePaths=/var/log/api-server

# Resource limits
LimitNOFILE=65536
MemoryMax=2G
CPUQuota=200%

[Install]
WantedBy=multi-user.target
```

### 5.3 Line-by-Line Breakdown: Production systemd Unit

| Directive | Section | Operational behavior & security guarantee |
| :--- | :--- | :--- |
| `After=network-online.target postgresql.service` | `[Unit]` | **Ordering**: start only after the network is configured and PostgreSQL has started. `After=` orders; it does not pull the units in. |
| `Wants=network-online.target postgresql.service` | `[Unit]` | **Weak dependency**: also start those units. Plain `network.target` only means networking has started, not that addresses are up. |
| `User=appsvc` | `[Service]` | **No root**: the daemon runs as the unprivileged `appsvc` account. |
| `Restart=always` | `[Service]` | **Self-healing**: systemd restarts the process whenever it exits, including after SIGKILL. |
| `RestartSec=5s` | `[Service]` | **Backoff**: waits 5 seconds between restarts to avoid a tight crash loop. |
| `ProtectSystem=strict` | `[Service]` | **Read-only OS**: the whole filesystem is read-only for the service except `/dev`, `/proc`, `/sys` and paths in `ReadWritePaths=`. |
| `NoNewPrivileges=true` | `[Service]` | **No escalation**: setuid binaries and file capabilities cannot raise the service's privileges. |
| `MemoryMax=2G` | `[Service]` | **cgroup memory limit**: the kernel OOM-kills inside the service's cgroup above 2 GiB. |
| `CPUQuota=200%` | `[Service]` | **cgroup CPU limit**: at most two CPUs' worth of time. |
| `WantedBy=multi-user.target` | `[Install]` | **Boot binding**: `systemctl enable` links the unit into `multi-user.target`. |

### 5.4 A Hardened Daemon Variant & Managing Services

```ini
# /etc/systemd/system/node-backend.service
[Unit]
Description=Node.js API microservice
After=network-online.target remote-fs.target
Wants=network-online.target

[Service]
Type=simple
User=appuser
Group=appgroup
WorkingDirectory=/var/www/backend
ExecStart=/usr/bin/node /var/www/backend/dist/server.js
ExecReload=/bin/kill -s HUP $MAINPID

Restart=always
RestartSec=5s
KillMode=mixed
TimeoutStopSec=20s

ProtectSystem=strict
ProtectHome=true
NoNewPrivileges=true
PrivateTmp=true
PrivateDevices=true
ProtectKernelTunables=true
ProtectControlGroups=true
ReadWritePaths=/var/log/backend

LimitNOFILE=65536
LimitNPROC=4096

Environment=NODE_ENV=production PORT=8080
EnvironmentFile=-/etc/default/node-backend

StandardOutput=journal
StandardError=journal
SyslogIdentifier=node-backend

[Install]
WantedBy=multi-user.target
```

`KillMode=mixed` sends SIGTERM to the main process only and SIGKILL to the rest of the cgroup when the timeout expires. The `-` in `EnvironmentFile=-` means a missing file is not an error. `systemd-analyze security node-backend.service` scores the sandboxing and lists what is still allowed.

```bash
sudo systemctl daemon-reload                   # reread unit files after editing
sudo systemctl enable --now node-backend       # start at boot and start now
systemctl status node-backend                  # state, main PID, last log lines
sudo systemctl reload node-backend             # runs ExecReload
sudo systemctl edit node-backend               # drop-in override in /etc/systemd/system/node-backend.service.d/
systemctl cat node-backend                     # the unit plus every drop-in
sudo journalctl -u node-backend -f -o cat      # follow logs, message text only
```

### 5.5 Structured Logging with journalctl

`systemd-journald` collects stdout and stderr of every service, syslog messages, kernel messages and audit records into an indexed journal.

```bash
sudo journalctl -u api-server.service -f              # follow one service
sudo journalctl -u api-server.service --since "1 hour ago"
sudo journalctl -u api-server.service -p err          # priority err and worse (crit, alert, emerg)
sudo journalctl -k -b                                 # kernel messages from this boot
journalctl --disk-usage                               # journal size on disk
sudo journalctl --vacuum-time=14d                     # delete entries older than 14 days
```

The journal is persistent when `/var/log/journal` exists (`Storage=auto`, the default); otherwise it lives in `/run` and is lost at reboot.

### 5.6 Automated Scheduling: Cron & systemd Timers

#### Cron table format (`/etc/crontab` or `crontab -e`)

```text
┌───────────── minute (0 - 59)
│ ┌───────────── hour (0 - 23)
│ │ ┌───────────── day of month (1 - 31)
│ │ │ ┌───────────── month (1 - 12)
│ │ │ │ ┌───────────── day of week (0 - 7, 0 and 7 = Sunday)
│ │ │ │ │
* * * * *  /usr/local/bin/heartbeat.sh
0 2 * * *  /opt/scripts/backup.sh > /var/log/backup.log 2>&1
```

#### systemd timers

`/etc/systemd/system/backup.timer`:

```ini
[Unit]
Description=Nightly database backup timer

[Timer]
OnCalendar=*-*-* 02:00:00
Persistent=true
RandomizedDelaySec=10m
Unit=backup.service

[Install]
WantedBy=timers.target
```

Timers log every run and failure to the journal, `Persistent=true` runs a missed job after the machine was off, `RandomizedDelaySec=` spreads load across a fleet, and `systemctl list-timers` shows the next and last run. `systemd-analyze calendar '*-*-* 02:00:00'` checks an `OnCalendar` expression.

### 5.7 LVM (Logical Volume Manager)

LVM puts a layer between disks and filesystems, so volumes can grow, move between disks and be snapshotted while mounted.

```mermaid
flowchart TD
    Disk1["Disk /dev/sdb"] --> PV1["Physical volume"]
    Disk2["Disk /dev/sdc"] --> PV2["Physical volume"]
    PV1 --> VG["Volume group vg_storage"]
    PV2 --> VG
    VG --> LV1["Logical volume lv_database"]
    VG --> LV2["Logical volume lv_logs"]
    LV1 --> Mount1["Mounted on /var/lib/postgresql"]
    LV2 --> Mount2["Mounted on /var/log"]
```

```bash
sudo pvcreate /dev/sdb /dev/sdc                    # 1. mark disks as physical volumes
sudo vgcreate vg_storage /dev/sdb /dev/sdc         # 2. pool them into a volume group
sudo lvcreate -L 50G -n lv_database vg_storage     # 3. carve a 50 GiB logical volume
sudo mkfs.ext4 /dev/vg_storage/lv_database         # 4. create a filesystem
sudo mount /dev/vg_storage/lv_database /var/lib/postgresql   # 5. mount it
sudo lvextend -r -L +20G /dev/vg_storage/lv_database          # 6. grow by 20 GiB online
```

`lvextend -r` (`--resizefs`) grows the filesystem in the same step, calling `resize2fs` for ext4 or `xfs_growfs` for XFS. Without `-r` you must run that tool yourself. XFS can grow but never shrink.

### 5.8 Troubleshooting Inode Exhaustion & Disk Pressure

A classic failure: writes fail with `No space left on device` while `df -h` shows half the disk free. The filesystem has run out of **inodes**. ext4 creates a fixed number of inodes at `mkfs` time, and every file, directory and symlink uses one, so millions of tiny session or cache files can exhaust them while using little space. XFS and btrfs allocate inodes dynamically and rarely hit this.

```bash
df -ih                                         # inode use per filesystem
# Directories holding the most entries, staying on one filesystem
sudo find / -xdev -type d -exec sh -c 'echo "$(ls -1A "$1" | wc -l) $1"' _ {} \; 2>/dev/null \
  | sort -n | tail -n 10
```

[Back to top ⤴️](#-table-of-contents)

---

## 6. Stage 6: Networking, Firewalls, SSH & Kernel Tuning

This stage exposes a host to the network safely: interfaces and sockets, packet filtering, SSH, kernel tunables and the tools that show why a machine is slow.

### 6.1 Network Configuration & Socket Inspection (ip, ss, dig)

```bash
ip -brief addr show              # addresses per interface, one line each
ip route show                    # routing table; "default via" is the gateway
ss -tulpn                        # listening TCP and UDP sockets with owning process
dig +trace api.example.com       # follow DNS resolution from the root servers
ping -c 4 1.1.1.1                # reachability and round-trip time
```

### 6.2 Packet Filtering with nftables

Netfilter is the kernel's packet-filtering framework. Both `iptables` and `nftables` program it; on current distributions `iptables` is a compatibility front end that writes nftables rules.

```mermaid
flowchart LR
    PacketIn["Incoming packet"] --> PREROUTING["prerouting (DNAT)"]
    PREROUTING --> Decision{"Routing decision"}
    Decision -->|"for this host"| INPUT["input (filter)"]
    INPUT --> LocalProcess["Local process: nginx, sshd"]
    Decision -->|"forward"| FORWARD["forward (routing, containers)"]
    FORWARD --> POSTROUTING["postrouting (SNAT, masquerade)"]
    LocalProcess --> OUTPUT["output"]
    OUTPUT --> POSTROUTING
    POSTROUTING --> PacketOut["Outgoing packet"]
```

#### nftables ruleset (`/etc/nftables.conf`)

```nft
table inet filter {
    chain input {
        type filter hook input priority 0; policy drop;

        # Loopback
        iif "lo" accept

        # Replies to connections this host started, and related traffic
        ct state established,related accept
        ct state invalid drop

        # ICMPv6 is required for IPv6 neighbour discovery; dropping it breaks IPv6
        meta l4proto ipv6-icmp accept

        # SSH and HTTPS
        tcp dport { 22, 443 } accept

        # Rate-limited IPv4 ping
        ip protocol icmp icmp type echo-request limit rate 5/second accept
    }
}
```

### 6.3 SSH Key Authentication & Server Hardening

```bash
ssh-keygen -t ed25519 -C "admin@example.internal"         # key pair in ~/.ssh/id_ed25519{,.pub}
ssh-copy-id -i ~/.ssh/id_ed25519.pub deploy@server.internal   # append to the server's authorized_keys
```

```mermaid
sequenceDiagram
    participant C as Client
    participant S as sshd
    C->>S: TCP connect, key exchange, host key
    C->>C: compare host key with known_hosts
    C->>S: offer public key id_ed25519.pub
    S->>S: is it listed in ~/.ssh/authorized_keys?
    S-->>C: yes, prove you hold the private key
    C->>S: signature over the session ID
    S->>S: verify signature with the public key
    S-->>C: authenticated, start session
```

The private key never leaves the client. The server only stores public keys, so a stolen `authorized_keys` file gives an attacker nothing.

#### Hardened `/etc/ssh/sshd_config.d/10-hardening.conf`

```text
# Only key-based logins, no root
PermitRootLogin no
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitEmptyPasswords no

# Slow down guessing
MaxAuthTries 3
LoginGraceTime 30

# Drop dead sessions after 10 minutes without a reply
ClientAliveInterval 300
ClientAliveCountMax 2

AuthorizedKeysFile .ssh/authorized_keys
```

Validate before reloading so a typo does not lock you out: `sudo sshd -t && sudo systemctl reload ssh` (the unit is `sshd` on RHEL). Keep your current session open until a new login works. The old `Protocol 2` line is obsolete; OpenSSH only speaks protocol 2.

### 6.4 Line-by-Line Breakdown: Hardened sshd_config

| Configuration line | Security mechanism | Attack vector mitigated |
| :--- | :--- | :--- |
| `PermitRootLogin no` | Admins log in as themselves and escalate with `sudo`. | Bots guessing against the well-known `root` account; also gives per-person audit trails. |
| `PasswordAuthentication no` | Public keys only. | Password guessing and credential stuffing. |
| `KbdInteractiveAuthentication no` | Disables the keyboard-interactive path, which can also prompt for passwords through PAM. | Password prompts that bypass the line above. |
| `MaxAuthTries 3` | Disconnects after three failed attempts. | Slows key and password enumeration. |
| `ClientAliveInterval 300` | Sends a keepalive every 5 minutes and disconnects after `ClientAliveCountMax` misses. | Abandoned sessions left open on unattended workstations. |

### 6.5 Kernel Parameter Tuning with sysctl

```ini
# /etc/sysctl.d/99-tuning.conf, applied with: sudo sysctl --system

# System-wide limit on open file handles
fs.file-max = 2097152

# Accept queue length for listening sockets
net.core.somaxconn = 65535

# Reuse TIME_WAIT sockets for new outgoing connections (default 2 = loopback only)
net.ipv4.tcp_tw_reuse = 1

# SYN cookies under SYN flood (on by default on most distributions)
net.ipv4.tcp_syncookies = 1

# Prefer dropping page cache over swapping application memory
vm.swappiness = 10
```

Measure before and after any change; most defaults are already reasonable on current kernels.

### 6.6 Mandatory Access Control & eBPF Observability

- **SELinux** (RHEL, Fedora) and **AppArmor** (Ubuntu, Debian, SUSE) add mandatory access control on top of the permission bits. SELinux labels every file and process (for example `system_u:object_r:httpd_sys_content_t:s0`), and the policy decides which process types may touch which file types, so even a compromised root-owned web server cannot read files outside its labels. `getenforce`, `ls -Z`, `ausearch -m avc` and `restorecon -Rv` are the first tools to reach for.
- **eBPF** lets verified programs run inside the kernel at tracepoints, kprobes, network hooks and scheduler hooks without kernel modules. Tools such as `bpftrace`, the BCC collection (`execsnoop`, `opensnoop`, `biolatency`) and Cilium use it to observe system calls, disk latency and network traffic with low overhead.

### 6.7 Performance Triage: CPU, Memory and Disk I/O

```bash
uptime                                          # load averages for 1, 5 and 15 minutes
vmstat 1 5                                      # r (run queue), b (blocked), si/so (swap), wa (I/O wait)
iostat -xz 1 5                                  # per-disk throughput, await and %util (sysstat package)
pidstat -u -r -d 1 5                            # per-process CPU, memory and disk
free -h                                         # memory; "available" is what new programs can get
strace -p 4812 -f -e trace=openat,read,write,connect -s 128   # what a stalled process is doing
lsof -p 4812 -n -P                              # its open files and sockets, numeric hosts and ports
```

[Back to top ⤴️](#-table-of-contents)

---

## M1. Masterclass: Memory Management, the Page Cache & the OOM Killer

### M1.1 How Linux Manages Memory

```mermaid
flowchart TD
    VA["Process virtual address"] --> TLB{"TLB hit?"}
    TLB -->|yes| PA["Physical page frame"]
    TLB -->|no| Walk["Page table walk by the MMU"]
    Walk --> Present{"Page present?"}
    Present -->|yes| PA
    Present -->|no| Fault["Page fault: kernel allocates or reads the page"]
    Fault --> Free{"Free memory available?"}
    Free -->|yes| PA
    Free -->|no| Reclaim["Reclaim: drop clean page cache, write dirty pages, swap anonymous pages"]
    Reclaim -->|"freed enough"| PA
    Reclaim -->|"nothing left to reclaim"| OOM["OOM killer picks a victim, SIGKILL"]
```

- **Virtual memory**: processes never address physical RAM directly. The CPU's memory management unit (MMU) maps 4 KiB virtual pages to physical page frames through per-process page tables.
- **Page cache**: Linux uses otherwise idle RAM to cache file data. When a program needs memory, the kernel drops clean cached pages, which is why `free` reports low "free" memory but high "available" memory on a healthy system.
- **OOM killer**: when memory and swap are exhausted and reclaim fails, the kernel calls `oom_kill_process()`. It scores processes mostly by memory use (visible in `/proc/PID/oom_score`), adjusted by `/proc/PID/oom_score_adj` (-1000 to 1000), and kills the highest scorer with SIGKILL. With cgroup v2, a service that exceeds its own `memory.max` is OOM-killed inside its cgroup without affecting the rest of the host.

[Back to top ⤴️](#-table-of-contents)

---

## M2. Masterclass: Containers from Scratch with Namespaces & cgroups v2

### M2.1 Container Primitives

Containers are ordinary Linux processes. Two kernel features make them look like separate machines:

```mermaid
flowchart LR
    Runtime["Container runtime: runc or crun"] --> NS["Namespaces: what the process can see"]
    Runtime --> CG["cgroups v2: what the process can use"]
    NS --> PID["PID: own PID 1"]
    NS --> NET["NET: own interfaces and routes"]
    NS --> MNT["MNT: own mount table and root"]
    NS --> USER["USER: root inside, unprivileged outside"]
    NS --> UTS["UTS: own hostname"]
    NS --> IPC["IPC: own shared memory"]
    CG --> MEM["memory.max"]
    CG --> CPU["cpu.max and cpu.weight"]
    CG --> PIDS["pids.max"]
    CG --> IO["io.max"]
```

1. **Namespaces** give a process its own view of a global resource:
   - `PID`: process IDs are renumbered; the container's first process sees itself as PID 1.
   - `NET`: its own loopback, virtual Ethernet (`veth`) interfaces, routing table and firewall rules.
   - `MNT`: its own mount table; with `pivot_root` it gets its own root filesystem.
   - `IPC`: its own System V shared memory and message queues.
   - `UTS`: its own hostname and domain name.
   - `USER`: maps UID 0 inside the container to an unprivileged UID on the host.
   - `CGROUP` and `TIME`: their own view of the cgroup tree and of some clocks.
2. **Control groups (cgroups v2)** meter and limit CPU, memory, I/O bandwidth and process counts (`pids.max`) for a group of processes. The files live under `/sys/fs/cgroup/`.

[Back to top ⤴️](#-table-of-contents)

---

## 7. Stage 7: Staff Linux SRE Interview Handbook & Cheatsheet

### 7.1 Core Concepts (Q1-Q10)

#### Q1. What is the exact sequence of events when a user runs a command in Bash?

**Answer:**

1. The shell reads the line from the terminal.
2. It splits the line into words and operators, and recognises pipes, redirections and reserved words.
3. It performs expansions in this order: brace expansion `{a,b}`, tilde `~`, parameter `$VAR`, command substitution `$(cmd)` and arithmetic `$((1+2))`, then word splitting, then pathname expansion (globbing `*.log`), then quote removal.
4. It resolves the command name: aliases were already expanded during parsing; then functions, builtins (`cd`, `echo`), the hash table and finally each directory in `$PATH`.
5. For an external command it calls `fork()` (implemented with `clone()`) to create a child.
6. The child applies redirections with `open()` and `dup2()`, and pipes with `pipe()`.
7. The child calls `execve()` to load the program.
8. The parent calls `waitpid()` (unless the job is in the background) and stores the exit status in `$?`.

#### Q2. What is the difference between a hard link and a symbolic link?

**Answer:** A **hard link** is an additional directory entry pointing at the same **inode**. All names are equal, and the data is freed only when the link count (`nlink`) reaches zero and no process has the file open. Hard links cannot cross filesystems and cannot point at directories. A **symbolic link** is a separate inode whose content is a relative or absolute path. The kernel resolves that path on every access, so symlinks can cross filesystems and point at directories, but they break when the target moves.

#### Q3. Why can't a process catch or ignore `SIGKILL` (9) or `SIGSTOP` (19)?

**Answer:** The kernel handles those two signals itself and never runs a user-space handler for them, by design. That guarantees an administrator can always stop a runaway or compromised process and a debugger can always pause one. The one exception is a process in uninterruptible sleep (`D` state), which acts on the signal only when the kernel operation it is waiting for completes.

#### Q4. What is a zombie process, and why can't it be killed with `kill -9`?

**Answer:** A zombie has already exited and released its memory, but its entry stays in the process table so the parent can read its exit status with `wait()` or `waitpid()`. It is already dead, so signals, including SIGKILL, have nothing to act on. To remove it, the parent must reap it; if the parent is broken, killing the parent re-parents the zombie to a subreaper or PID 1, which reaps it immediately.

#### Q5. What do the three load average numbers in `uptime` mean?

**Answer:** They are exponentially damped averages over 1, 5 and 15 minutes of the number of tasks that are **runnable** (running or waiting for a CPU) plus tasks in **uninterruptible sleep** (usually waiting on disk or NFS). Linux includes the second group, unlike some other Unix systems, so a high load with idle CPUs points at I/O. Compare the numbers with the CPU count from `nproc`: a sustained 1-minute load above it means work is queuing.

#### Q6. What is the difference between a process, a thread and a coroutine on Linux?

**Answer:** The kernel represents both processes and threads as tasks (`task_struct`) created by `clone()`. A **process** is created without sharing flags (what `fork()` does), so it gets its own address space, file descriptor table and PID. A **thread** is created with `CLONE_VM`, `CLONE_FS`, `CLONE_FILES`, `CLONE_SIGHAND` and `CLONE_THREAD`, so it shares memory, open files and signal handlers with the other threads of its process and has its own thread ID. A **coroutine** (goroutine, Python `asyncio` task, Kotlin coroutine) is scheduled entirely in user space by a language runtime on top of a few kernel threads, so switching between them involves no system call.

#### Q7. What is the difference between `nice` and `renice`?

**Answer:** `nice` starts a new command with an adjusted niceness, while `renice` changes the niceness of processes that are already running, by PID, user or process group. Values range from `-20` (highest priority) to `19` (lowest). Unprivileged users can only make processes nicer; setting negative values or reducing an existing value needs root or `CAP_SYS_NICE`.

#### Q8. What is the difference between TCP `TIME_WAIT` and `CLOSE_WAIT`?

**Answer:**

- `TIME_WAIT`: this side closed the connection first (sent the first `FIN`). The socket waits twice the maximum segment lifetime, 60 seconds on Linux, so delayed packets from the old connection cannot be mistaken for a new connection with the same address and port 4-tuple. Many `TIME_WAIT` sockets are normal on busy clients.
- `CLOSE_WAIT`: the remote side closed, but the local application has not called `close()` on the socket. A growing number of `CLOSE_WAIT` sockets is an application bug, a socket leak.

#### Q9. What are the key differences between `ext4` and `XFS`?

**Answer:**

- `ext4`: mature and widely used; can be grown and shrunk (shrinking only while unmounted); supports filesystems up to 1 EiB and files up to 16 TiB; creates a fixed number of inodes at `mkfs` time. Default on Debian and Ubuntu.
- `XFS`: a 64-bit journaling filesystem built for large files and parallel I/O, with allocation groups that let many threads allocate at once; allocates inodes dynamically; supports up to 8 EiB; can be grown online but never shrunk. Default on RHEL.

#### Q10. What is the difference between `/dev/urandom` and `/dev/random` on modern Linux?

**Answer:** Historically `/dev/random` blocked when the kernel's entropy estimate ran low, while `/dev/urandom` never blocked. Since kernel 5.6 both use the same cryptographically secure generator and `/dev/random` blocks only until the generator has been seeded once at boot. Use `/dev/urandom` or, better, the `getrandom()` system call, which also waits for that initial seeding, for keys, tokens and salts.

### 7.2 Internals & Performance (Q11-Q20)

#### Q11. How does Linux schedule CPU time for normal processes?

**Answer:** Since kernel 6.6, normal tasks (`SCHED_NORMAL`, also called `SCHED_OTHER`) are scheduled by **EEVDF** (Earliest Eligible Virtual Deadline First). Each task accumulates virtual runtime weighted by its nice value. A task is eligible when it has received no more than its fair share (non-negative lag), and among eligible tasks the scheduler picks the one with the earliest virtual deadline, which lets latency-sensitive tasks with short time slices run sooner. Runnable tasks are still kept in a per-CPU red-black tree. Before 6.6, the **Completely Fair Scheduler** (CFS) used the same tree but simply picked the task with the smallest virtual runtime. Real-time policies (`SCHED_FIFO`, `SCHED_RR`) and `SCHED_DEADLINE` always run before normal tasks.

#### Q12. How does `epoll` differ from `select` and `poll` for high-concurrency servers?

**Answer:** `select` and `poll` take the full list of file descriptors on every call; the kernel copies it in, checks every descriptor and the application then scans the result, so each call costs O(n) in the number of watched descriptors. `epoll` registers interest once (`epoll_ctl`) in a kernel object, and the kernel adds a descriptor to a ready list when its state changes, so `epoll_wait` costs O(number of ready descriptors). That is why nginx, Node.js and most event-driven servers can watch hundreds of thousands of mostly idle connections.

#### Q13. How does the Linux kernel use copy-on-write (CoW) during `fork()`?

**Answer:** `fork()` does not copy the parent's memory. The kernel copies the page tables and marks the shared pages read-only in both processes. When either one writes to such a page, the CPU raises a page fault, the kernel copies just that 4 KiB page, gives the writer a private writable copy and resumes it. Process creation therefore costs roughly the size of the page tables, not the size of the process, and a `fork()` followed immediately by `execve()` copies almost nothing.

#### Q14. What is the difference between buffered I/O and direct I/O (`O_DIRECT`)?

**Answer:** Buffered I/O goes through the page cache: reads are served from cache when possible, and writes land in cache and are written back later by per-device kernel flusher threads (the old `pdflush` threads were replaced in 2.6.32). Direct I/O with `O_DIRECT` bypasses the page cache and moves data between the device and the application's buffer, with alignment requirements on buffers and offsets. Databases such as MySQL InnoDB use it because they maintain their own buffer pool, and caching the same data twice wastes memory; PostgreSQL relies on buffered I/O by default.

#### Q15. What does `vm.swappiness` do, and how should it be set on database nodes?

**Answer:** `vm.swappiness` (0 to 200 since kernel 5.8, default 60) sets the relative cost the kernel assigns to swapping out anonymous memory compared with dropping file-backed page cache during reclaim. Higher values swap application memory more readily to keep file cache; lower values prefer dropping cache. Database and cache nodes (PostgreSQL, Redis, Elasticsearch) usually set it to `1` to `10` so their working set is not swapped out, which would cause latency spikes. Setting `0` does not disable swap, and without any swap the OOM killer fires earlier under pressure.

#### Q16. How does the kernel translate a virtual address into a physical address?

**Answer:** The MMU walks the process's page tables. On x86-64 that is four levels (PGD, PUD, PMD, PTE) with 48-bit addresses, or five levels (adding P4D) with 57-bit addresses on CPUs that support 5-level paging. Recent translations are cached in the **Translation Lookaside Buffer** (TLB): a hit costs almost nothing, while a miss requires the multi-level walk through memory. Huge pages (2 MiB or 1 GiB) cover more memory per TLB entry, which is why they help large heaps and databases.

#### Q17. What are Transparent Huge Pages (THP), and why do Redis and many databases recommend disabling them?

**Answer:** THP lets the kernel back memory with 2 MiB pages automatically to reduce TLB misses. Redis forks a child for background saves (`BGSAVE`) and relies on copy-on-write. With THP, a one-byte write into a shared huge page forces the kernel to copy 2 MiB instead of 4 KiB, which multiplies memory use during the save and adds latency spikes. Compaction to build huge pages can also stall allocations. Setting `/sys/kernel/mm/transparent_hugepage/enabled` to `madvise` (only for programs that ask) or `never` avoids both.

#### Q18. What is the purpose of the Linux VFS (Virtual File System)?

**Answer:** The VFS is the kernel layer that gives every filesystem the same interface (`open`, `read`, `write`, `stat`, `rename`), whether it is ext4, XFS, NFS, btrfs or a virtual one such as procfs. It is built around four objects: the `superblock` (one mounted filesystem), the `inode` (one file's metadata), the `dentry` (a cached name-to-inode mapping, which makes path lookup fast) and the `file` (one open instance, with its position and flags). Each filesystem provides the operations behind those objects.

#### Q19. How does Linux manage page cache writeback (dirty pages)?

**Answer:** A write marks pages in the page cache as dirty and returns. Background flusher threads start writing dirty data to disk when it exceeds `vm.dirty_background_ratio` (or `_bytes`) of available memory, or when pages are older than `vm.dirty_expire_centisecs` (30 seconds by default). If dirty data reaches `vm.dirty_ratio`, processes that write are throttled until writeback catches up. `fsync()` forces a file's dirty pages to stable storage, which is what databases call before they report a commit.

#### Q20. What is eBPF, and how does it change Linux observability?

**Answer:** eBPF (extended Berkeley Packet Filter) lets you load small programs into the kernel that run at tracepoints, kprobes, uprobes, network hooks and scheduler hooks. A verifier checks each program before it runs so it cannot crash the kernel or loop forever, and maps let it share data with user space. This makes it possible to measure disk latency distributions, trace every `execve`, or filter packets in production without kernel modules or reboots and with low overhead. `bpftrace`, the BCC tools, Cilium and many profilers are built on it.

### 7.3 Architecture & Design (Q21-Q22)

#### Q21. How does systemd socket activation work, and what are its advantages?

**Answer:** systemd creates and listens on the socket (for example TCP port 80) itself, based on a `.socket` unit. When the first connection arrives, it starts the matching service and passes the listening socket as an inherited file descriptor, starting at FD 3, with the `LISTEN_FDS` environment variable; the daemon finds it with `sd_listen_fds()`. Benefits: services that depend on each other can start in parallel because the sockets already exist, rarely used services start only on demand, and the socket stays open across a service restart, so new connections wait in the queue instead of being refused.

#### Q22. How do SYN flood attacks work, and how do `tcp_syncookies` mitigate them?

**Answer:** In a SYN flood, an attacker sends many TCP `SYN` packets, usually from spoofed addresses, and never completes the handshake. The server keeps state for each half-open connection in its SYN queue until the queue is full and real clients are refused. With `net.ipv4.tcp_syncookies = 1`, once the queue overflows the server encodes the connection parameters into the initial sequence number of its `SYN-ACK` and keeps no state. A legitimate client's final `ACK` carries that number back, and the server rebuilds the connection from it.

### 7.4 Scenario & Debugging Questions (Q23-Q25)

#### Q23. Disk usage stays at 100% after you deleted a large log file. What happened?

**Answer:** Deleting a file with `rm` calls `unlink()`, which removes the name and decrements the link count. The blocks are freed only when the link count is zero **and** no process has the file open. A daemon that still writes to the deleted log keeps the space in use, so `df` shows the disk full while `du` cannot find the files. Find them with `lsof +L1` (or `ls -l /proc/*/fd 2>/dev/null | grep deleted`), then restart or reload the process, or truncate the open file through its descriptor with `: > /proc/<PID>/fd/<FD>`. Prevent a repeat with logrotate's `postrotate` reload or `copytruncate`, or by logging to the journal.

#### Q24. A process is stuck in `D` state and ignores `kill -9`. What do you do?

**Answer:** A `D` (uninterruptible sleep) process is inside the kernel waiting for an operation that cannot be interrupted safely, usually block I/O, an NFS server or a failing storage controller. Signals are acted on only when that operation completes. Diagnose with `cat /proc/<PID>/wchan` and, as root, `cat /proc/<PID>/stack` to see where it waits, check `dmesg` for I/O errors or `hung_task` warnings, and check the NFS server or disk health. Fix the underlying device or network path and the process continues or dies; if the hardware is permanently hung, the only remedy is a reboot. NFS mounts with `soft` or sensible timeouts reduce the risk.

#### Q25. How do you do a post-mortem root-cause analysis of a kernel panic?

**Answer:**

1. Make sure crash capture was set up beforehand: `kdump` reserves memory with the `crashkernel=` boot parameter and boots a capture kernel with `kexec` when the main kernel panics.
2. Collect the `vmcore` from `/var/crash/` and the panic messages from the serial console or `pstore` (`/sys/fs/pstore`).
3. Open the dump in the `crash` utility with the matching `vmlinux` debug symbols.
4. Run `bt` for the backtrace of the panicking CPU, `log` for the kernel ring buffer, and `ps` and `files` for process state.
5. Use the faulting instruction pointer, the call stack and recent log lines to tell a faulty driver or hardware (often visible as machine check errors) from memory corruption or a kernel bug, then check the distribution's bug tracker for a fix in a newer kernel.

### 7.5 Staff Cheatsheet

#### System diagnostics & hardware

```bash
lscpu                    # CPU model, sockets, cores, threads, NUMA nodes
free -h                  # RAM and swap; read the "available" column
lsblk -f                 # block devices, filesystems, mount points
uptime                   # load averages for 1, 5 and 15 minutes
uname -r                 # running kernel release
vmstat 1 5               # run queue, memory, swap, I/O and CPU every second
iostat -xz 1 5           # per-disk latency (await) and utilisation
```

#### Network & security

```bash
ss -tulpn                       # listening TCP and UDP sockets with PIDs
ip route                        # routes and default gateway
curl -Iv https://example.com    # TLS handshake and response headers
sudo nft list ruleset           # active firewall rules
sudo journalctl -p err -b       # errors from this boot
```

[Back to top ⤴️](#-table-of-contents)

---

## 🧪 Example Projects

| Project | Builds on | What you practise | Stretch goal |
| --- | --- | --- | --- |
| [Examples suite](./examples/) (in this repo) | [Stage 1](#1-stage-1-kernel-boot-filesystem-hierarchy--the-shell), [Stage 2](#2-stage-2-permissions-ownership-users--sudo), [Stage 3](#3-stage-3-processes-signals--job-control) | Self-checking Bash scripts for links, permissions, ACLs, `/proc`, signals and a restart supervisor; run them with `bash examples/run-all.sh` | Add a script for your own Stage 4 pipeline with assertions on its output |
| Disk usage reporter | [1.8](#18-finding-files-globs-vs-find), [1.9](#19-inspecting-files-and-disk-space), [4.3](#43-text-processing-pipelines-grep-sed-awk-cut-and-sort) | `find -xdev`, `du`, `df -i`, `sort -h`, safe filenames with `-print0` | Emit JSON and alert when a filesystem crosses 85% of space or inodes |
| Permission auditor | [2.4](#24-special-bits-setuid-setgid--sticky), [2.9](#29-posix-access-control-lists), [2.10](#210-linux-capabilities-splitting-root) | Listing setuid files, world-writable directories, file capabilities and ACLs; diffing against a baseline | Run it nightly from a systemd timer and send the diff to the journal |
| Process supervisor | [3.4](#34-signals-sigterm-vs-sigkill-vs-sighup), [3.6](#36-handling-signals-in-bash-with-trap), [3.13](#313-hands-on-exercise) | Signal forwarding, exit statuses, exponential backoff (solution in `examples/03-processes/bin/supervise.sh`) | Rewrite it as a systemd unit and compare `Restart=on-failure` and `RestartSteps=` |
| Log analyzer | [4.3](#43-text-processing-pipelines-grep-sed-awk-cut-and-sort), [4.5](#45-awk-sed-and-grep-recipes), [4.6](#46-production-bash-scripting-error-traps--safe-defaults) | `awk` aggregation, top-N reports, strict-mode scripting | Accept a time window and read rotated `.gz` logs with `zcat` |
| Hardened service with a timer | [5.2](#52-writing-a-production-systemd-service-unit), [5.4](#54-a-hardened-daemon-variant--managing-services), [5.6](#56-automated-scheduling-cron--systemd-timers) | Unit files, sandboxing, journald, timers | Get `systemd-analyze security` below 3.0 without breaking the service |
| SSH bastion with firewall | [6.2](#62-packet-filtering-with-nftables), [6.3](#63-ssh-key-authentication--server-hardening), [2.8](#28-sudo-and-privilege-escalation) | nftables default-drop policy, key-only SSH, narrow sudo rules | Add per-source rate limiting with nftables sets and timeouts |
| Container from scratch | [M2](#m2-masterclass-containers-from-scratch-with-namespaces--cgroups-v2), [3.2](#32-process-states--proc) | `unshare`, a minimal root filesystem, a cgroup with `memory.max` | Add a network namespace with a `veth` pair and NAT through nftables |

## 📝 Cheat Sheets

### CLI / Commands

```bash
# Files and navigation
pwd; cd -; ls -lah; tree -L 2
cp -a src dst; mv a b; rm -ri dir; mkdir -p a/b/c
ln -s target link; ln target hardlink; readlink -f link; stat file
find . -name '*.log' -mtime +7 -print0 | xargs -0 rm --
du -sh * | sort -h; df -h; df -i; lsblk -f

# Permissions and users
chmod 640 f; chmod -R u=rwX,go=rX dir; chown -R user:group dir
umask 027; setfacl -m u:alice:rX f; getfacl f; getcap -r / 2>/dev/null
id; getent passwd alex; sudo usermod -aG docker alex; sudo visudo -f /etc/sudoers.d/x

# Processes and signals
ps -eo pid,ppid,stat,ni,%cpu,%mem,cmd --sort=-%cpu | head
pgrep -a nginx; pkill -TERM -f worker; kill -0 PID; kill -l 143
nice -n 10 cmd; renice -n 5 -p PID; ionice -c 3 -p PID
timeout -k 5 30 cmd; nohup cmd > out.log 2>&1 &; jobs; fg %1; disown
strace -f -c cmd; lsof -p PID; lsof +L1; cat /proc/PID/status

# Services and logs
systemctl status unit; sudo systemctl enable --now unit; systemctl cat unit
journalctl -u unit -f; journalctl -b -p err; systemctl list-timers

# Network
ip -brief addr; ip route; ss -tulpn; dig +short example.com; curl -fsS URL
```

### Bash Quick Reference

| Task | Code |
| --- | --- |
| Strict mode | `set -euo pipefail` |
| Default for an unset variable | `"${PORT:-8080}"` |
| Fail if unset | `"${DIR:?DIR must be set}"` |
| Strip a suffix or prefix | `"${file%.log}"`, `"${path##*/}"` |
| Loop over files safely | `for f in ./*.log; do [[ -e $f ]] \|\| continue; ...; done` |
| Read a file line by line | `while IFS= read -r line; do ...; done < file` |
| Run on exit | `trap cleanup EXIT` |
| Check a command exists | `command -v jq >/dev/null \|\| { echo "need jq" >&2; exit 1; }` |
| Capture status without tripping `set -e` | `cmd \|\| status=$?` |
| Every stage's status | `"${PIPESTATUS[@]}"` |
| Here document | `cat <<'EOF' > file` ... `EOF` |
| Arithmetic | `(( count += 1 ))`, `$(( a * b ))` |

## 📚 Resources

- [The Linux Kernel documentation](https://docs.kernel.org/)
- [Kernel release branches and LTS dates](https://www.kernel.org/category/releases.html)
- [Linux man-pages project](https://man7.org/linux/man-pages/)
- [GNU Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [GNU Coreutils manual](https://www.gnu.org/software/coreutils/manual/)
- [systemd documentation](https://systemd.io/) and [systemd man pages](https://www.freedesktop.org/software/systemd/man/latest/)
- [Filesystem Hierarchy Standard 3.0](https://refspecs.linuxfoundation.org/FHS_3.0/fhs/index.html)
- [POSIX.1-2024 (The Open Group Base Specifications)](https://pubs.opengroup.org/onlinepubs/9799919799/)
- [nftables wiki](https://wiki.nftables.org/)
- [OpenSSH manual pages](https://www.openssh.com/manual.html)

## 🤝 Contributing

Contributions are welcome. Read the [contributing guide](https://github.com/TheLearningHubOrg/.github/blob/main/CONTRIBUTING.md) and the [code of conduct](https://github.com/TheLearningHubOrg/.github/blob/main/CODE_OF_CONDUCT.md) before you open a pull request. Commit messages follow [Conventional Commits](https://www.conventionalcommits.org/), which drive the automated changelog.

## 📄 License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- [The Linux kernel](https://www.kernel.org/) and its maintainers
- [GNU Bash](https://www.gnu.org/software/bash/) and [GNU Coreutils](https://www.gnu.org/software/coreutils/), which the examples use
- [systemd](https://systemd.io/)
- [ShellCheck](https://www.shellcheck.net/), which lints every example script
- [Alpine Linux](https://alpinelinux.org/), the base of the examples image

## 🌐 Connect with me

- [Twitter](https://twitter.com/manthan_ank)
- [LinkedIn](https://www.linkedin.com/in/manthanank)
- [Facebook](https://www.facebook.com/manthanank/)
- [Instagram](https://www.instagram.com/manthan_ank/)
- [YouTube](https://www.youtube.com/@manthanank)
- [GitHub](https://github.com/manthanank)

## ☕ Support

If you like this learning repository and find it useful, consider buying me a coffee or sponsoring me through GitHub Sponsors. Your support helps me keep these guides up to date. Thank you!

[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-donate-FFDD00?logo=buymeacoffee&logoColor=000)](https://www.buymeacoffee.com/manthanank)

[![Sponsor Me](https://img.shields.io/badge/Sponsor-GitHub-green?logo=github)](https://github.com/sponsors/manthanank)

---

Show your support by 🌟 the repository.
