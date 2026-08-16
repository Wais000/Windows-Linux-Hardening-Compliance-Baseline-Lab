# Module: Windows Server 2022 CIS hardening

Target: `winserver2022` (`D:\VM\Windows Server 2022.vmx`)

Before starting: follow `01-snapshot-workflow.md` - VM started, baseline
snapshot already exists from one-time setup.

This mirrors Module 02, with server-specific differences called out.

## 1. Decide the server's role first

CIS publishes separate benchmark profiles for **Member Server** vs.
**Domain Controller**. Unless you've promoted this VM to a DC, treat it as a
standalone **Member Server** - that's also the more common real-world target
(most hardening work in industry is member/application servers, not DCs).

## 2. Tools

Same as Module 02: CIS-CAT Lite (Windows Server 2022 profile) for
scan/scoring, and Microsoft SCT's Windows Server 2022 Member Server baseline
+ `LGPO.exe` for applying a known-good GPO baseline locally.

## 3. Baseline scan (before)

Same as Module 02 step 2 - save to `C:\evidence\03-winserver2022-hardening\before\`.

📸 **Screenshot now:** the CIS-CAT Lite "before" summary score.

## 4. Apply hardening

Same two options as Module 02 (SCT baseline import, or manual via
`gpedit.msc`/`secpol.msc`), plus server-specific items worth covering since
they're commonly asked about in interviews:

- **Windows Defender Firewall** profiles and default-deny inbound rules for services not in use.
- **SMB signing / SMBv1 removal** (`Features` in Server Manager, or `Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol`).
- **Windows service hardening** - disable/set-to-manual any installed-but-unused roles/features (reduces attack surface, a core CIS theme for servers specifically).
- **RDP hardening** if RDP is enabled - NLA required, restrict `Remote Desktop Users` group membership.
- **Audit policy / event log sizing** - servers should retain more log history than a workstation baseline; note where you deviated from the default CIS number and why (log disk space is a legitimate constraint to document).

📸 **Screenshot each server-specific control above as you apply it**
(firewall rules, SMBv1 removal confirmation, disabled service list, RDP/NLA
setting) into `before\manual-controls\` - same reasoning as Module 02.

## 5. Post-hardening scan (after)

Same as Module 02 - save to `C:\evidence\03-winserver2022-hardening\after\`.

📸 **Screenshot now:** the "after" CIS-CAT Lite score, next to the "before" one.

## 6. Functional sanity check

Confirm any server roles/features you rely on for the lab (e.g. anything
Kali needs to reach for scanning in Module 05) still work post-hardening.
It's common for aggressive firewall/service changes to break exactly the
thing you need later - check this before wrapping up, not after.

## 7. Wrap up

⚠️ **Before you revert:** confirm every screenshot from this module is
actually saved under `C:\evidence\03-winserver2022-hardening\` inside the
VM - reverting deletes anything left behind.

`Save-LabEvidence` then `Restore-LabBaseline`, same pattern as every module.
