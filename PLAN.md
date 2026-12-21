# Technically: build plan

> *Technically, you're a builder now.*

Technically is an open-source tool that turns a non-technical person who pays for an AI
subscription (Claude, ChatGPT, Grok) into someone with a real, live, secure app, in about
12 minutes, entirely inside their agent's chat.

They paste ONE line into the agent they already have, e.g.

> Make me technical: github.com/Torazo5/technically

and the agent does the rest by following `go.md` in this repo.

Success = non-technical people get technical easily; the barrier is much lower.

---

## Decisions (made by the owner, do not reopen)

1. **Target user:** non-technical, already has an AI subscription, wants to build something.
2. **Chat only.** Never install or even offer extra apps (no GitHub Desktop, no Cursor or other
   editor). Everything happens in the agent chat; accounts happen in the browser. Only invisible
   background tools (Node, git) get installed.
3. **Never install anything without asking.** A quiet check only looks. One setup screen lists what
   will be installed and why; nothing installs until they say yes. Every later install (a new
   package, a new service) gets the same one-line yes/no.
4. **Agent-agnostic.** Works in Claude Code (desktop Code tab or CLI), Codex and Grok. The line points
   at a Markdown playbook any agent can read. Use the agent's own question UI (multi-select) when it
   has one; otherwise a numbered list ("reply with numbers, or enter for my picks").
5. **Hybrid creation.** A Vercel deploy ("clone") link creates the GitHub repo from `template/`,
   creates the Vercel project and provisions Supabase through Vercel's Supabase integration, which
   injects the Supabase env vars for production and preview. The agent handles checks, local setup,
   `vercel env pull`, verification, hand-off and fixes with the CLIs (vercel, supabase, gh).
6. **Idea first.** Setup asks what they want to build, scopes it to a v1 they can ship this week
   (rest goes in `later.md`), and ends with the first slice of THEIR idea live, not a demo.
7. **Teaching is passive.** Explain only when asked, or at a critical moment: something risky
   (deleting data, force push), near a secret, costs money, something broke, making something
   public, a security problem. No lessons, no levels. `learner.md` only records terms they already
   know so the agent stops re-explaining them.
8. **Security behind the scenes.** Silent unless something is wrong; then one plain sentence and a
   fix. Leaked keys and open database tables BLOCK "ship it" until fixed; everything else warns and
   ships.
9. **Resumable setup.** `setup-state.json` records finished steps; pasting the line again resumes.
10. **Email:** no fixed provider. The playbook tells the agent Supabase's built-in email is for
    testing only (very low hourly limit); the agent decides per project when to add one (e.g. Resend).
11. **Continuity:** agents already read CLAUDE.md / AGENTS.md. `ship-it` keeps a short
    "Where we are / Next up" section at the bottom of CLAUDE.md up to date. No greeting feature.
12. **Free:** $0 beyond their AI subscription (GitHub, Vercel, Supabase free tiers). Anything that
    costs money is flagged and never added without an explicit yes.
13. **Open source**, MIT. No telemetry. Mac first (macOS); Windows later.
14. **Never show raw errors.** Scripts print short codes (`ERR_NODE_PERMS`); `errors.md` maps each to
    one plain sentence plus the fix.

---

## Repo layout

```
technically/
├── README.md        landing: the one line + "paste it into your agent" (Claude Code tab / Codex / Grok)
├── go.md            THE playbook the agent follows, step by step
├── catalog.md       services it can add: what, when (idea keywords), effort, cost, how to connect
├── errors.md        error code → one plain sentence + fix
├── SAFETY.md        plain-words "what this does to your computer and accounts"
├── scripts/         small, readable, POSIX sh or zero-dependency Node; each prints ERR_ codes
│   ├── check.sh         detect OS, Node, git/Xcode CLT, existing logins; changes nothing
│   ├── install.sh       install ONLY what the user approved (Node into the user folder, no sudo)
│   ├── after-create.sh  clone, vercel link + env pull, .gitignore check, copy skills, npm install, run
│   ├── guard.sh         pre-ship security checks (block / warn)
│   ├── verify.sh        live write/read/delete against /api/setup-check
│   ├── progress.sh      writes progress.html (visual mode, rendered by progress-page.mjs)
│   └── state.sh         read/write setup-state.json + setup-log.json timings
├── template/        Next.js (App Router) + Supabase (@supabase/ssr) + email/password login, locked down
└── skills/          copied into every new project (SKILL.md format; mirrored in AGENTS.md)
    ├── idea-to-v1/  ship-it/  history/  undo/
    ├── explain/  tour/  what-just-happened/
    ├── is-this-safe/  security-check/
    └── fix-env/  fix-paused-db/  fix-leaked-key/  fix-build/
```

---

## The flow (`go.md`)

Time each step into `setup-log.json`; show the breakdown at the end. Goal: under 15 min.

0. **Resume check.** If `~/.technically/setup-state.json` exists, continue from the last step.
1. **The idea.** "What do you want to build?" Run idea-to-v1: one sentence v1, the rest into `later.md`.
2. **Quiet check** (`check.sh`): OS, Node, git, logins. Changes nothing.
3. **One screen** (consent):
   > **Your setup** (~6 min, $0)
   > I need to install: Node.js (runs your app), git (save points so "undo" works; Apple shows a pop-up)
   > You'll log in to: GitHub (where your code is saved), Vercel (puts it online). Supabase is made for you.
   > [Go] [Tell me more]

   Already-installed tools are not listed. Idea-based extras from `catalog.md` appear as tick-boxes
   only when the idea needs them (emails → Resend, payments → Stripe, flagged if paid).
4. **Installs + logins in parallel.** Start installs (Xcode CLT is the slow one), meanwhile open GitHub
   then Vercel sign-in in the browser and wait for "done". CLI logins use browser flows; never ask the
   user to copy a token (if a one-time device code is needed, put it on the clipboard and say so).
5. **The deploy link.** Open the Vercel clone link (template from this repo, project name pre-filled,
   Supabase integration). User clicks Create → Add Supabase → waits for deploy → "done".
6. **Bring it home** (`after-create.sh`): clone into `~/Projects/<name>`, `vercel link`,
   `vercel env pull .env.local`, confirm `.env*` is gitignored BEFORE any commit, copy skills, write
   CLAUDE.md + AGENTS.md, `npm install`, start dev server, open it in the browser.
7. **Their first slice.** The agent builds the scoped v1 on the template (tables come with RLS
   policies and a migration file), runs `guard.sh`, commits, pushes (Vercel redeploys).
8. **Prove it** (`verify.sh`): hit `/api/setup-check` on the live URL (write a row to
   `_setup_check`, read it back, delete it; then drop the table or disable the route). Show:
   **"🎉 Your app is live at ___ and talking to your database."** plus the time.
9. **Hand-off.** 5 lines: code saved on GitHub · live on Vercel · data in Supabase ·
   say "ship it" to update · say "undo" or "explain ___" anytime.
   Sign-off: *"Technically, you're a builder now."*

Visual mode: if the line includes "visual", also open `progress.html` (a local file the scripts
update) showing each step, login buttons and elapsed time. Never a form; decisions stay in chat.

---

## Security

**Day one (template + setup):** RLS on every table with "users only see/edit their own rows";
only the publishable/anon key reaches the browser; the secret/service_role key never enters the
project; `.env*` gitignored; repo private; GitHub secret scanning + push protection on where
available; a local pre-commit secret check; email confirmation and minimum password length;
security headers in `next.config`; Vercel preview deployments protected; Dependabot on; Vercel
spend alerts suggested.

**`guard.sh` before every ship:**
| Check | Result |
|---|---|
| secret-looking strings in tracked files (supabase secret/service_role, sk_live, private keys) | BLOCK |
| any public table without RLS enabled (Supabase CLI / advisors) | BLOCK |
| secret-looking value in a `NEXT_PUBLIC_*` var | WARN (auto-fix: move server side) |
| `npm audit --audit-level=high` | WARN |
| newly added packages that are very new / low download / look like a typo of a popular one | WARN |
| API routes or server actions that write data without checking the user | WARN |

**`security-check` skill:** on request, all of the above plus Supabase's security advisor, as a
short ✅ / ⚠️ list in plain words.

---

## Skills (copied into each project)

- **idea-to-v1** cut the idea to one shippable thing; park the rest in `later.md`.
- **ship-it** guard → commit with a plain message → push → wait for Vercel → "Live in ~30s"; update
  "Where we are" in CLAUDE.md.
- **history** "what have we changed?" → plain list of recent saves.
- **undo** "undo that" / "go back to this morning" → safe revert (never rewrites pushed history).
- **explain / tour / what-just-happened** short, analogy first, pointing at THEIR files; only on request.
- **is-this-safe** one line on what a command does and how risky, before risky approvals.
- **security-check** see above.
- **fix-env** works locally, broken live: compare env var NAMES per environment (never print values), add missing.
- **fix-paused-db** detect a paused free Supabase project, explain, give the restore link.
- **fix-leaked-key** rotate the key, scrub history (git filter-repo), force-push with consent, warn about forks/caches.
- **fix-build** fetch Vercel build logs, explain the cause in one sentence, fix.

All skills: plain words, short by default (the user's subscription is their budget), reply in the
user's language.

---

## Prior art (read before building)

- github.com/mikehasa/golive-skill (~1.7k stars): open-source go-live skill with detect → plan →
  approve → apply → verify. Overlaps our consent and go-live steps; borrow ideas, don't copy.
- github.com/michaelreik/vibe-starter: Next.js + Supabase + Vercel + Claude Code /setup.
- Supabase's official agent plugin (one npx command, MCP + skills): possible building block.

---

## Definition of done (v1)

- [ ] README with the one line and where to paste it.
- [ ] `go.md` complete and agent-agnostic; `catalog.md`, `errors.md`, `SAFETY.md`.
- [ ] All scripts, readable, `shellcheck` clean, each failure mapped to an ERR_ code.
- [ ] `template/` builds (`npm run build`) and passes lint; login works; RLS on; `/api/setup-check`.
- [ ] Vercel clone link built and documented in go.md (exact URL params verified against current docs).
- [ ] All skills written.
- [ ] `guard.sh` tested against a fixture repo with a planted key and an RLS-less table (both blocked).
- [ ] A dry-run of the whole flow as far as possible without real accounts; list exactly what still
      needs a human click-through with real accounts.
- [ ] MIT LICENSE, CONTRIBUTING.md (how to add a catalog entry, error code, fix skill).

Later (not v1): Windows, nightly end-to-end run in a macOS VM, fast second project, "going public"
checklist, free-tier usage warnings, "update technically", leave/export, "I got stuck" issue report,
landing page + demo video.
