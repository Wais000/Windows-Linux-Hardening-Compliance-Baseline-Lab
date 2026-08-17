# Windows & Linux Hardening + Compliance Baseline Lab — Final Report

## Objective

This lab demonstrates CIS-Benchmark-aligned hardening across three real operating
systems — a Windows 10 workstation, a Windows Server 2022 member server, and an
Ubuntu Server Linux box — each measured before and after with an industry-standard
scoring tool, and independently validated from a separate Kali Linux VM acting as
an outside scanner. All work was done in an isolated VMware Workstation lab
network, with VM snapshots used so every target returns to a known state.

## Lab topology

| Role | VM | Tooling used |
|---|---|---|
| Windows workstation target | Windows 10 | CIS-CAT Lite, Microsoft Security Compliance Toolkit (LGPO) |
| Windows server target | Windows Server 2022 Standard (Desktop Experience) | Microsoft Security Compliance Toolkit (LGPO), Policy Analyzer |
| Linux server target | Ubuntu Server | Lynis |
| Auditor / scanner (not hardened) | Kali Linux | nmap |

All four VMs sit on the same isolated VMware NAT network, separate from the host's
real LAN. See [docs/00-lab-topology.md](docs/00-lab-topology.md) for full details
on why Kali is the scanner rather than a hardening target.

## Per-target results

### Windows 10 (CIS Microsoft Windows 10 Stand-alone Benchmark, Level 1 + Next Generation)

| | Score |
|---|---|
| Before | 78.0 / 344.0 = **22.67%** |
| After | 201.0 / 344.0 = **58.43%** |

| Before (22.67%) | After (58.43%) |
|---|---|
| ![Win10 before](docs/screenshots/win10-before-22pct.png) | ![Win10 after](docs/screenshots/win10-after-58pct.png) |

Hardening applied via the Microsoft Security Compliance Toolkit's Windows 10
baseline, imported as local policy with `LGPO.exe`:

![LGPO import applying the Windows 10 baseline](docs/screenshots/win10-lgpo-apply.png)

One expected exception: the
Device Guard/Credential Guard component failed to fully apply, since it requires
Virtualization-Based Security, which isn't available without nested
virtualization inside this VM — a known, explainable environmental limitation,
not a hardening gap. Functional check after hardening: VM booted, logged in, and
basic apps (browser, File Explorer) worked normally.

Full CIS-CAT HTML reports and additional screenshots (kept out of the repo as
raw evidence, see [evidence/](evidence/) locally): the reports referenced in
`evidence/02-win10-hardening/` on the machine this lab was run on.

### Windows Server 2022 (Microsoft Security Compliance Toolkit, Member Server profile)

| | Policy deviations from baseline |
|---|---|
| Before | **41** |
| After | **4** (all pre-existing conflicts *within* the baseline itself — different GPOs disagreeing on the same setting, not a hardening failure) |

**Before** (41 policy deviations from baseline):
![Windows Server 2022 before - 41 differences](docs/screenshots/winserver2022-before-41-diffs.png)

**After** (filtered to the 4 remaining CONFLICT rows only):
![Windows Server 2022 after - 4 conflicts only](docs/screenshots/winserver2022-after-4-conflicts.png)

Since CIS-CAT Lite's free tier doesn't include a Windows Server benchmark,
Microsoft's own **Policy Analyzer** was used instead — arguably a better fit,
since it directly compares live system policy against the SCT baseline GPOs used
for hardening. Domain Controller–specific GPOs were deliberately excluded since
this is a standalone (non-AD) server. Functional check: the hardening's
application-restriction policy blocked the Photos viewer and browser access —
both intentional, expected behavior for a hardened server, not a break:

![Application control policy blocking an app, as intended](docs/screenshots/winserver2022-app-control-working.png)

One caveat for transparency: this VM had to be recreated mid-module after the
original VM's password was lost, so its "clean baseline" snapshot was taken
*after* hardening rather than before — there's no pristine pre-hardening
snapshot for this specific VM going forward.

Full screenshot set kept locally in `evidence/03-winserver2022-hardening/`.

### Ubuntu Server (Lynis hardening index)

| | Score |
|---|---|
| Before | **62** |
| After | **69** |

Hardening applied: SSH hardened (root login disabled), `ufw` firewall enabled
(default-deny inbound), `auditd` installed and enabled, unattended security
upgrades enabled, several Lynis-suggested packages installed (fail2ban,
libpam-pwquality, libpam-tmpdir, apt-listchanges, debsums, apt-show-versions),
password aging and umask hardened in `/etc/login.defs`, USB storage disabled.

The smaller relative improvement compared to the Windows targets is itself a
legitimate finding: Ubuntu Server ships reasonably hardened by default, so the
available headroom for a hardening pass is naturally smaller than on a stock
Windows install. Functional check: SSH access (used throughout this module)
continued working normally after every change.

Raw Lynis report data (before/after):
[docs/scan-results/lynis-before-report.dat](docs/scan-results/lynis-before-report.dat) ·
[docs/scan-results/lynis-after-report.dat](docs/scan-results/lynis-after-report.dat)
(look for the `hardening_index=` line in each — 62 before, 69 after)

## Independent validation (from Kali)

Full `nmap -sV -sC -p-` scans were run from the Kali VM against each target's
current state at the time of scanning:

| Target | State scanned | Open ports |
|---|---|---|
| Windows 10 | Unhardened (reverted to clean baseline) | 3 (5040, 5357/http, 7680) |
| Windows Server 2022 | Hardened | **1** (5985/WinRM only) |
| Ubuntu Server | Pre-lab baseline (predates even SSH install) | 0 |

**Important caveat**: because each VM reverts to its own clean baseline
snapshot at the end of its module (by design, so the VMs stay reusable for
other projects), a single matched before/after network scan across all three
targets wasn't available in one sitting — reproducing it would mean
re-hardening Win10 and Ubuntu a second time. The scores above are each
target's *actual* state at scan time; the Windows Server 2022 result is a
genuine hardened-state network scan, while Win10 and Ubuntu's results reflect
their unhardened baseline. The authoritative before/after hardening evidence
is the CIS-CAT/Policy Analyzer/Lynis scoring above, which was captured
correctly at the right time in each of its own module.

Full nmap output:
[docs/scan-results/win10-unhardened.txt](docs/scan-results/win10-unhardened.txt) ·
[docs/scan-results/winserver2022-hardened.txt](docs/scan-results/winserver2022-hardened.txt) ·
[docs/scan-results/linux-unhardened.txt](docs/scan-results/linux-unhardened.txt)

## Lessons learned

- **VM snapshot discipline needs to happen at the very start, every time** —
  the one process gap in this lab (Windows Server 2022's baseline being taken
  after hardening instead of before, due to a mid-module VM recreation) came
  from not re-confirming the baseline snapshot existed right after the new VM
  was created, before any tool installation began.
- **Free-tier tooling has real gaps worth planning around** — CIS-CAT Lite's
  benchmark selection doesn't cover Windows Server at all; Policy Analyzer
  turned out to be a good, arguably more relevant substitute for a
  GPO-baseline-driven hardening approach.
- **Lab network mode matters from the first VM you create** — Host-only
  networking (isolated, no internet) vs. NAT (isolated from the real LAN, but
  with internet access) is an easy mix-up, and reverting a snapshot restores
  whatever adapter setting was active *at snapshot time*, which caught this
  lab out more than once.
- **Not every system has equal hardening headroom** — Ubuntu Server's modest
  62→69 Lynis improvement versus Windows 10's 22%→58% CIS score jump reflects
  real differences in each OS's out-of-the-box security posture, not a
  weaker effort on the Linux side.
