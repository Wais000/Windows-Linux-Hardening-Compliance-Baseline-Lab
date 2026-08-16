# Snapshot-Lab.ps1
# Wraps vmrun.exe so every hardening module starts and ends the same, safe way:
#   1. Take/confirm a "clean baseline" snapshot BEFORE any change.
#   2. Do the hardening work, collect evidence OUT of the VM.
#   3. Revert to the clean baseline AFTER the module is done, so the VM
#      is back to its pre-lab state for whatever other project reuses it.
#
# Usage (from a PowerShell prompt, in this scripts/ folder):
#   . .\Snapshot-Lab.ps1
#   Start-LabVm -Vm win10
#   New-LabBaseline -Vm win10                       # one-time, before the FIRST module you ever run on this VM
#   ... do the hardening steps in docs\02-... ...
#   Save-LabEvidence -Vm win10 -GuestUser "<user>" -GuestPassword "<pass>" -GuestPath "C:\evidence" -Module "02-win10-hardening"
#   Restore-LabBaseline -Vm win10                    # <-- returns the VM to its pre-lab state

$ErrorActionPreference = "Stop"
$configPath = Join-Path $PSScriptRoot "lab-vms.json"
$config = Get-Content $configPath -Raw | ConvertFrom-Json
$vmrun = $config.vmrunPath

function Get-LabVmx {
    param([Parameter(Mandatory)][string]$Vm)
    $entry = $config.vms.$Vm
    if (-not $entry) { throw "Unknown VM key '$Vm'. Valid keys: $($config.vms.PSObject.Properties.Name -join ', ')" }
    if ($entry.vmx -eq "REPLACE_ME_AFTER_CREATING_THE_VM") {
        throw "VM '$Vm' has no real .vmx path yet - edit lab-vms.json once you've created it in VMware Workstation."
    }
    return $entry.vmx
}

function Start-LabVm {
    param([Parameter(Mandatory)][string]$Vm, [switch]$NoGui)
    $vmx = Get-LabVmx -Vm $Vm
    $mode = if ($NoGui) { "nogui" } else { "gui" }
    & $vmrun -T ws start "$vmx" $mode
}

function Stop-LabVm {
    param([Parameter(Mandatory)][string]$Vm, [switch]$Hard)
    $vmx = Get-LabVmx -Vm $Vm
    $mode = if ($Hard) { "hard" } else { "soft" }
    & $vmrun -T ws stop "$vmx" $mode
}

function Get-LabSnapshots {
    param([Parameter(Mandatory)][string]$Vm)
    $vmx = Get-LabVmx -Vm $Vm
    & $vmrun -T ws listSnapshots "$vmx"
}

function New-LabBaseline {
    # Run this ONCE per VM, before you touch anything for this lab, while
    # the VM is powered on and in the state you want to always come back to.
    param([Parameter(Mandatory)][string]$Vm, [string]$Name = "lab-clean-baseline")
    $vmx = Get-LabVmx -Vm $Vm
    $existing = & $vmrun -T ws listSnapshots "$vmx"
    if ($existing -match [regex]::Escape($Name)) {
        Write-Warning "Snapshot '$Name' already exists on $Vm - not overwriting. Delete it first if you really want to re-baseline."
        return
    }
    & $vmrun -T ws snapshot "$vmx" "$Name"
    Write-Host "Baseline snapshot '$Name' created for $Vm. This is the state every module will revert back to."
}

function Restore-LabBaseline {
    # Reverts the VM to the clean baseline. Anything done since then
    # (inside the VM) is gone - make sure Save-LabEvidence ran first.
    param([Parameter(Mandatory)][string]$Vm, [string]$Name = "lab-clean-baseline")
    $vmx = Get-LabVmx -Vm $Vm
    & $vmrun -T ws revertToSnapshot "$vmx" "$Name"
    Write-Host "$Vm reverted to '$Name'. It is back to its pre-lab state and safe to reuse for other projects."
}

function Save-LabEvidence {
    # Copies a file or folder OUT of the guest VM to this project's evidence/
    # folder, before you revert. Requires VMware Tools running in the guest.
    # Credentials are passed as parameters at call time only - never stored
    # in this repo.
    param(
        [Parameter(Mandatory)][string]$Vm,
        [Parameter(Mandatory)][string]$GuestUser,
        [Parameter(Mandatory)][string]$GuestPassword,
        [Parameter(Mandatory)][string]$GuestPath,
        [Parameter(Mandatory)][string]$Module   # e.g. "02-win10-hardening" - becomes the evidence subfolder
    )
    $vmx = Get-LabVmx -Vm $Vm
    $destDir = Join-Path (Join-Path $PSScriptRoot "..\evidence") $Module
    New-Item -ItemType Directory -Force -Path $destDir | Out-Null
    & $vmrun -T ws -gu $GuestUser -gp $GuestPassword copyFileFromGuestToHost "$vmx" "$GuestPath" "$destDir"
    Write-Host "Evidence copied from $Vm ($GuestPath) to $destDir"
}
