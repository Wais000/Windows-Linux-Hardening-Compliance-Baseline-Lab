# Windows & Linux Hardening + Compliance Baseline Lab

A hands-on CIS-Benchmark-aligned hardening lab across a Windows 10
workstation, a Windows Server 2022 member server, and a Linux server -
scanned and independently validated from a Kali VM, using VMware Workstation
Pro snapshots so every VM returns to its pre-lab state when you're done
(these VMs are shared across other projects too).

## Start here, in order

1. **[docs/00-lab-topology.md](docs/00-lab-topology.md)** - VM roles, and how to create the missing Linux target VM.
2. **[docs/01-snapshot-workflow.md](docs/01-snapshot-workflow.md)** - read this before touching any VM. Explains the baseline-snapshot → work → save evidence → revert cycle every module follows, using `scripts/Snapshot-Lab.ps1`.
3. **[docs/02-windows10-cis-hardening.md](docs/02-windows10-cis-hardening.md)**
4. **[docs/03-windows-server-2022-cis-hardening.md](docs/03-windows-server-2022-cis-hardening.md)**
5. **[docs/04-linux-cis-hardening.md](docs/04-linux-cis-hardening.md)**
6. **[docs/05-kali-scanning-validation.md](docs/05-kali-scanning-validation.md)** - Kali is the scanner/auditor, not a hardening target (see topology doc for why).
7. **[docs/06-evidence-and-reporting.md](docs/06-evidence-and-reporting.md)** - how to turn the evidence/ folder into a final portfolio writeup.

## The one rule that matters most

**Every VM must come back to exactly the state it was in before this lab
touched it.** That's what `scripts/Snapshot-Lab.ps1` automates: baseline
snapshot once, then per module: do the work → copy evidence out → revert.
Never revert before saving evidence - reverting deletes it.

## Repo layout

```
docs/       one file per lab module, read in numeric order
scripts/    Snapshot-Lab.ps1 (vmrun wrapper) + lab-vms.json (your real VM paths)
evidence/   gitignored - your scan reports/screenshots land here, not in git
```

## Working across desktop + laptop

This repo (docs, scripts, config) is small and git-friendly - clone/push/pull
it normally between machines. The VMs themselves are not part of this repo
(too large, and physically tied to this desktop's VMware install) - if you
want to run the lab from the laptop too, you'd need VMware Workstation and
copies of the VMs there as well; this repo just won't carry them for you.
