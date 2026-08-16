# Module: Windows 10 CIS hardening

Target: `win10` (`D:\VM\windows 10\Windows 10 x64.vmx`)

Before starting: follow `01-snapshot-workflow.md` - VM started, baseline
snapshot already exists from one-time setup.

## 1. Get the tools (free)

- **CIS-CAT Lite** - free account at https://www.cisecurity.org/cis-cat-lite,
  download it inside the Windows 10 VM. It's the official CIS scoring tool:
  scans the machine, tells you which CIS Benchmark recommendations pass/fail,
  and produces an HTML/CSV report. Get it before making changes, so you can
  run it once before and once after.
- **Microsoft Security Compliance Toolkit (SCT)** - free from Microsoft, no
  account needed. Ships pre-built GPO baselines that closely track CIS/NIST
  recommendations for Windows 10, plus `LGPO.exe` to apply them as **local**
  Group Policy (no domain/AD needed, which matters since this VM is
  standalone). Search "Microsoft Security Compliance Toolkit download".

## 2. Baseline scan (before)

1. Run CIS-CAT Lite against the un-hardened VM.
2. Export the report, save it inside the VM at `C:\evidence\02-win10-hardening\before\`.
3. Note the overall score and the failing checks - this is your "before" evidence.

📸 **Screenshot now:** the CIS-CAT Lite summary screen showing the overall
"before" score. Save it into the same `before\` folder.

## 3. Apply hardening

Pick one approach (or both, for a stronger writeup):

**A. Microsoft SCT baseline (fastest, most reliable)**
1. Extract the downloaded SCT package, find the Windows 10 baseline's `GPOs` folder.
2. Use `LGPO.exe` (included in SCT) to import the baseline GPO into Local Group Policy:
   `LGPO.exe /g "<path to the baseline's GPOs folder>"`
3. Run `gpupdate /force`, reboot if prompted.

📸 **Screenshot:** the `LGPO.exe` import command and its output (or the
Local Group Policy Editor showing the imported settings applied) - your
evidence that a baseline was actually loaded, not just downloaded.

**B. Manual, CIS-Benchmark-guided (slower, teaches more)**
Work through categories by hand via Local Group Policy Editor (`gpedit.msc`)
and Local Security Policy (`secpol.msc`) - account lockout policy, password
policy, audit policy, User Rights Assignment, Windows Defender Firewall
profiles, disabling legacy protocols (SMBv1, LLMNR). Don't copy CIS's
document text into this repo (it's copyrighted) - reference control numbers
by ID only (e.g. "CIS 1.1.1") in your own notes.

📸 **Screenshot each individual setting you change by hand** (the before
and after value in `gpedit.msc`/`secpol.msc`) - these per-control shots are
what make a manual walkthrough credible in a portfolio, one folder per
control ID under `before\manual-controls\`.

For each change you make manually, jot down: control ID, what you changed,
why. This becomes your compliance mapping in the final report (see `06`).

## 4. Post-hardening scan (after)

1. Re-run CIS-CAT Lite.
2. Export to `C:\evidence\02-win10-hardening\after\`.
3. Compare score/failing-checks count against the "before" run.

📸 **Screenshot now:** the "after" CIS-CAT Lite summary score, ideally
side-by-side with the "before" one from step 2 - this before/after pair is
the single most important image for your LinkedIn post.

## 5. Functional sanity check

Confirm the VM still boots, logs in, and basic things work (network,
opening an app) - a hardening pass that breaks the OS isn't a usable
portfolio result. Note anything that broke and how you fixed or worked
around it; that's a legitimate, valuable part of the writeup.

## 6. Wrap up

⚠️ **Before you revert:** double-check every screenshot above (before-score,
LGPO import/manual-control shots, after-score) is actually saved to
`C:\evidence\02-win10-hardening\` inside the VM. Reverting deletes anything
left behind.

Follow `01-snapshot-workflow.md`'s `Save-LabEvidence` + `Restore-LabBaseline`
- copy `C:\evidence\02-win10-hardening\` out to the host, then revert.
