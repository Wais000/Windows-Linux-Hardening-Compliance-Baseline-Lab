# Module: Linux (Ubuntu/Debian Server) CIS hardening

Target: `linux-target` - create this VM first, see `00-lab-topology.md` Step 0.

Before starting: follow `01-snapshot-workflow.md` - VM started, baseline
snapshot already exists from one-time setup.

## 1. Tools

- **Lynis** (open source, free, no account needed) - the standard
  free Linux hardening/audit tool, scores against CIS-aligned checks and
  gives a plain-English report with a "hardening index".
  `sudo apt update && sudo apt install lynis`
- **CIS-CAT Lite** also supports Ubuntu if you want an official CIS-branded
  report alongside Lynis's.

## 2. Baseline scan (before)

```bash
sudo lynis audit system
```

Lynis writes a report to `/var/log/lynis-report.dat` and a full log to
`/var/log/lynis.log`. Copy both (plus a screenshot of the terminal summary
and hardening index) to `~/evidence/04-linux-hardening/before/` inside the VM.

## 3. Apply hardening

Work through Lynis's own suggestions first (it lists specific, actionable
fixes in its output) - that alone maps to a large chunk of the CIS Linux
Benchmark. Additional CIS-aligned areas worth covering explicitly for the
portfolio writeup (reference control IDs from your own CIS Benchmark PDF,
don't copy its text into this repo):

- **SSH hardening** - disable root login (`PermitRootLogin no`), disable
  password auth in favor of keys if practical, restrict `AllowUsers`.
- **Filesystem/mount options** - `nodev`/`nosuid`/`noexec` on `/tmp`, separate partitions where CIS recommends them.
- **Firewall (ufw/iptables)** - default-deny inbound, explicit allow only for services in use (SSH from Kali's subnet, at minimum).
- **auditd** - install and enable the Linux audit daemon, base ruleset.
- **Unused services** - `systemctl list-unit-files --state=enabled` and disable anything not needed for the lab.
- **Automatic updates** - `unattended-upgrades` for security patches.

## 4. Post-hardening scan (after)

```bash
sudo lynis audit system
```

Copy report + log to `~/evidence/04-linux-hardening/after/`. Compare the
hardening index and the specific warnings resolved against the "before" run.

## 5. Functional sanity check

Confirm SSH access still works (you just changed SSH config - test from
another terminal/session **before** closing your current one, so you don't
lock yourself out), and that Kali can still reach it for Module 05's
scanning pass.

## 6. Wrap up

Get the evidence off the VM (via `Save-LabEvidence`, or `scp` to the host if
you'd rather do it manually since this is Linux), then `Restore-LabBaseline`.
