---
name: checkup
description: Health check for a returning user whose setup is already complete.
---

Run `scripts/doctor.sh` from `~/.technically/source` (fetch a fresh copy as in go.md step 0 first). It's read-only. Turn its lines into a short plain report, one line each with ✅ or ⚠️: tools, GitHub, Vercel and Supabase sign-ins, whether the hello page is reachable, and their projects in `~/Projects`. Never show raw output.

For each problem, say the fix in one sentence (use errors.md for codes) and ask before doing it. Installs need an explicit yes, and sign-ins happen in the browser, never with tokens or passwords. Run `doctor.sh` again after fixes and say what's still broken, if anything.

Then ask with the built-in question tool: "Start a new project or keep building <last project>?", using the saved `project` or the most recently changed folder in `~/Projects`. A new project goes to `find-idea` or `idea-to-v1`, then `new-project`. Keep building means open that folder and continue from **Next up** in its CLAUDE.md.
