# Evidence & final report

## Evidence folder layout

```
evidence/
├── windows10/            before/ and after/ CIS-CAT reports + screenshots
├── winserver2022/         before/ and after/ CIS-CAT reports + screenshots
├── linux/                 before/ and after/ Lynis reports + screenshots
└── kali-scans/             nmap/OpenVAS output, before and after, per target
```

This folder is gitignored (see project `.gitignore`) - scan reports and
screenshots are large/binary and specific to your machine's state, not
source code. Keep it locally, and separately zip it up as the deliverable
you attach to your portfolio/resume writeup, or store it in your own
private cloud backup.

## Final report structure (suggested)

Write this as a standalone Markdown or PDF, referencing the evidence folder:

1. **Objective** - one paragraph: what this lab demonstrates (CIS-aligned
   hardening across Windows workstation, Windows server, and Linux server,
   validated by independent scanning).
2. **Lab topology** - pull from `00-lab-topology.md`.
3. **Per-target section** (x3: Win10, WinServer2022, Linux) - before score,
   specific controls applied (by CIS control ID, not copied benchmark text),
   after score, anything that broke functionally and how it was resolved.
4. **Independent validation** - the Kali scan diffs (open ports before/after,
   nmap script findings before/after).
5. **Lessons learned** - what surprised you, what you'd automate next time
   (this is often the part that stands out most in interviews).

## Why this matters for a portfolio

A reviewer can't verify a bare claim like "hardened per CIS Benchmark" - the
before/after score plus an independent scan from a separate tool (Kali) is
what makes the claim checkable. Keep raw evidence files alongside the
narrative report rather than only the narrative, in case anyone wants to
dig in.

## LinkedIn post checklist

Every 📸 callout across `02`-`05` feeds this. Before you write the post, make
sure you actually have:

- [ ] Win10: before + after CIS-CAT score screenshots
- [ ] Windows Server 2022: before + after CIS-CAT score screenshots
- [ ] Linux: before + after Lynis hardening-index screenshots
- [ ] Kali: before + after nmap (and OpenVAS, if used) screenshots for all three targets
- [ ] One architecture/topology screenshot or diagram of the 4-VM lab

**Before posting publicly**, scrub every screenshot for anything you don't
want public: your real IP/hostname if it identifies you personally, any
window in the background unrelated to the lab, and - if you used your own
Master CV or personal data anywhere in this project's other repo - make sure
none of that bled into a screenshot by accident. The GitHub repo itself is
public once pushed, so anything committed to it (not just `evidence/`,
which is gitignored) is visible to anyone with the link.

A simple post structure that works well for this kind of project: one
before/after image (the strongest single visual - probably the CIS-CAT or
OpenVAS score comparison), 2-3 sentences on what you did and why, a link to
the GitHub repo, and one specific thing you learned or a bug/surprise you
hit and fixed - that last part is usually what gets comments from other
engineers, more than the polished result does.
