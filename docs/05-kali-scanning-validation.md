# Module: Kali - scanning & validation

Kali is not hardened or reverted as part of this lab (see `00-lab-topology.md`)
- it's the constant tool you use to independently verify the other three
modules' before/after claims. Run every scan in this doc **twice** per
target: once against the "before" (clean baseline) state, once against
"after" (hardened) state - matching the before/after snapshots each target's
own module already captured.

Only scan the lab's own VMs, on the lab's isolated network. Don't point
these tools at anything else.

## 1. Discovery / port scan (all three targets)

```bash
nmap -sV -sC -p- <target-ip> -oN evidence-<target>-<before|after>.txt
```

`-sC` runs nmap's default scripts (includes some basic vuln/misconfig
checks); `-p-` scans all 65535 ports so a hardening pass that closes ports is
actually visible in the diff.

📸 **Screenshot each run** (terminal output showing open ports/services) for
every target, both before and after - six screenshots total (3 targets x
before/after) is the core evidence set for this module.

## 2. Authenticated vulnerability scan (optional, stronger evidence)

If you want a proper vulnerability scanner rather than just nmap:
- **OpenVAS/Greenbone Community Edition** - free, runs well as its own VM or
  container; can be pointed at the Windows/Linux targets with credentials
  for authenticated scans (catches missing patches, weak configs nmap won't).
- Simpler alternative: `nmap --script vuln` for a lighter, unauthenticated pass.

📸 **Screenshot the OpenVAS/Greenbone results dashboard** (severity
breakdown) for before and after, if you use it - this is the strongest
single image for a LinkedIn post since it reads as a "real" vuln scanner
result, not just a terminal.

## 3. Linux-specific remote check

From Kali, run Lynis against the Linux target over SSH if you want a second
opinion independent of the one run locally on that VM in Module 04:

```bash
ssh <user>@<linux-target-ip> "sudo lynis audit system" 
```

## 4. Windows-specific remote check

`nmap -sV --script smb-vuln* -p 445 <win-target-ip>` is a quick, free way to
confirm SMB-related hardening (SMBv1 removal, signing) actually took effect
from an outside attacker's perspective, not just from inside the VM.

## 5. Record results

Save every scan's raw output (the `-oN` files, screenshots of OpenVAS
findings, etc.) directly under this project's `evidence\kali-scans\` on the
host - Kali doesn't get reverted, so there's no need to route this through
`Save-LabEvidence`; just copy/scp the files out normally, or use a VMware
shared folder pointed at `evidence\kali-scans\` for the whole lab.
