# Lab topology

## VMs and roles

| Role | VM | Hardened? | Notes |
|---|---|---|---|
| Windows workstation target | Windows 10 | Yes | `D:\VM\windows 10\Windows 10 x64.vmx` |
| Windows server target | Windows Server 2022 | Yes | `D:\VM\Windows Server 2022.vmx` |
| Linux server target | Ubuntu Server or Debian (to be created) | Yes | doesn't exist yet - see step 0 below |
| Auditor / scanner | Kali | **No** | `C:\Users\PC\Documents\Virtual Machines\Kali\Kali.vmx` - stays as-is, used only to scan the three targets |

Kali is deliberately **not** a hardening target. It's a purpose-built offensive
toolkit - hardening it (disabling services, locking down permissions) fights
its own tooling and isn't how real teams use it. In practice, Kali (or a
scanner like it) is the thing that *validates* hardening on other systems, so
that's the role it plays here too: run scans from Kali against the two
Windows targets and the Linux target, before and after hardening, and use the
before/after diff as your evidence of risk reduction.

## Step 0: create the Linux hardening target

You don't have a plain Linux server VM yet - Kali isn't a substitute for one.
In VMware Workstation Pro:

1. Download the **Ubuntu Server LTS** ISO (minimal/server install, not desktop) from ubuntu.com.
2. **File → New Virtual Machine → Typical**, point it at the ISO.
3. Give it 2 vCPU / 2-4 GB RAM / 20+ GB disk - a compliance baseline lab doesn't need much.
4. During Ubuntu's install, choose the minimal server install, enable OpenSSH server so Kali can reach it and so you can run remote audit tools (Lynis) over SSH.
5. Once installed and you can log in, note its IP (`ip a`) and update `scripts/lab-vms.json`'s `linux-target.vmx` with the real `.vmx` path VMware created (usually under `D:\VM\<vm name>\<vm name>.vmx` or your configured default VM folder).

## Network

Put all four VMs on the **same VMware network**, ideally a **Host-only** or
**custom NAT** network (VM settings → Network Adapter), not Bridged. This
keeps scanning traffic contained to the lab and off your real LAN, and keeps
things working even off-network (e.g. on the laptop later, see the main
project README for cross-machine notes).

Record each VM's IP address once assigned - the scanning docs (05) reference them by IP.
