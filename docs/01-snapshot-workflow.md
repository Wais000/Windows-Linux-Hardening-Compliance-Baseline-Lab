# Snapshot workflow (read this before touching any VM)

Your VMs are shared across multiple projects, so **every hardening module
must leave each VM exactly as it found it.** The pattern is always the same
four steps, for every module, every VM:

```
1. START the VM
2. BASELINE  - confirm/create the clean snapshot to return to (once per VM, ever)
3. DO THE WORK - apply the module's hardening steps, take screenshots/exports
4. SAVE EVIDENCE OUT of the VM, to this project's evidence/ folder on the host
5. REVERT the VM back to the baseline snapshot
```

Step 4 must happen **before** step 5. Reverting deletes everything you did
inside the VM since the snapshot - if you revert before saving evidence, the
evidence is gone too.

## One-time setup, per VM (do this before Module 1)

Open PowerShell in this project's `scripts\` folder:

```powershell
. .\Snapshot-Lab.ps1
Start-LabVm -Vm win10
# wait for it to fully boot, log in, make sure it's in the state you want
# to always come back to (fresh, unmodified)
New-LabBaseline -Vm win10
```

Repeat for `winserver2022` and (once created) `linux-target`. This creates a
snapshot called `lab-clean-baseline` on each VM. You only do this once ever,
not once per module - all modules revert to this same snapshot.

## Every module, every VM

```powershell
. .\Snapshot-Lab.ps1
Start-LabVm -Vm win10
# ... follow the module's doc (02, 03, or 04) ...
# ... take screenshots, export CIS-CAT/scan reports to a folder INSIDE the VM ...

Save-LabEvidence -Vm win10 `
  -GuestUser "<the VM's local username>" `
  -GuestPassword "<its password>" `
  -GuestPath "C:\evidence" `
  -Module "02-win10-hardening"
# copies that guest folder to evidence\02-win10-hardening\ on the host

Restore-LabBaseline -Vm win10
# VM is now back to lab-clean-baseline - safe to hand off to any other project
```

`Save-LabEvidence` requires VMware Tools running inside the guest (it uses
`vmrun`'s guest-file-copy feature). If that ever fails, the manual fallback
is: drag files onto the VMware window if drag-and-drop is enabled, or a
shared folder (VM Settings → Options → Shared Folders) - just remember to
turn shared folders back off before reverting if you don't want them as part
of the permanent baseline.

## Checking what snapshots exist

```powershell
Get-LabSnapshots -Vm win10
```

Should always show exactly `lab-clean-baseline` once this lab is idle
between sessions. If you ever see extra snapshots lingering, that's a sign a
module didn't get reverted - revert manually before starting new work:

```powershell
Restore-LabBaseline -Vm win10
```

## Credentials

`Save-LabEvidence` takes guest credentials as PowerShell parameters at call
time only - they are never written into any file in this repo. Don't
hardcode them into a script you save; type them each session, or use
PowerShell's `Read-Host -AsSecureString` if you script a wrapper for
yourself locally (keep that wrapper out of git - see `.gitignore`).
