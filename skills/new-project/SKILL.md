---
name: new-project
description: Create a new app project on top of a finished Technically setup, for the first project or any later one.
---

Run Technically’s scripts from `~/.technically/source` (fetch it as in go.md step 0 if it's missing). Check the setup is done with `scripts/state.sh show`; if it isn't, finish setup first. Agree on a project name and a lowercase slug (letters, numbers, hyphens) that isn't already in `~/Projects` or on their GitHub. Save `idea`, `slug` and `phase building` with `state.sh set`. Then follow go.md sections P3 to P8 in order, without repeating them here: the approval screen, the Vercel deploy link with the Supabase integration, `scripts/after-create.sh`, `supabase link`, the Supabase auth settings, the temporary setup check and `verify.sh`. If the Supabase CLI isn't installed, say what it is in one line and ask before running `scripts/install.sh --approved supabase`. A later project reuses the same tools and sign-ins, so skip anything already done.

Teach at each milestone: project created, first local run, first database table, first commit, first deploy, first sign-up. Right after it, give a 2-3 sentence **What just happened** in the `what-just-happened` format. Then add any new terms to the project's `learner.md`, one line each, so later explanations can skip them. Offer `explain` and `tour` once, early. Finish with the live link and hand the first slice to `ship-it`.
