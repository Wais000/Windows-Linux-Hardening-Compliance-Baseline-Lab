# LinkedIn post draft

Post this alongside your strongest before/after image — the Windows 10 CIS-CAT
score comparison (22.67% → 58.43%) is probably the single most visually
compelling one, since it's a clean side-by-side percentage jump anyone can
read at a glance.

---

**Draft:**

I built a hands-on hardening lab this week: Windows 10, Windows Server 2022,
and Ubuntu Server, each hardened against CIS Benchmark / Microsoft Security
Compliance Toolkit baselines, then independently validated with nmap from a
separate Kali Linux scanner VM.

Results:
🪟 Windows 10 — CIS Stand-alone Benchmark score: 22.67% → 58.43%
🖥️ Windows Server 2022 — 41 policy deviations from baseline → down to 4
🐧 Ubuntu Server — Lynis hardening index: 62 → 69

The most interesting part wasn't the scores — it was figuring out *why* things
didn't go as planned. CIS-CAT Lite's free tier has no Windows Server
benchmark at all, so I used Microsoft's Policy Analyzer instead to diff live
policy against the baseline GPOs directly — arguably a better fit for a
GPO-driven hardening approach anyway. And Ubuntu's much smaller score jump
turned out to be a real finding, not a weak effort: it ships reasonably
hardened by default, so there's simply less headroom than a stock Windows
install has.

Full writeup + evidence: [link to your GitHub repo]

#cybersecurity #hardening #CIS #compliance #infosec

---

**Before you post — checklist:**
- [ ] Scrub every screenshot for anything you don't want public (real IP/hostname, unrelated background windows)
- [ ] Confirm the GitHub repo is set to Public (already done)
- [ ] Double check `evidence/` folder itself isn't accidentally committed to the repo (it's gitignored, but worth a quick look at what's actually on GitHub)
- [ ] Pick your strongest single image as the post's header image
