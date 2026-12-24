# Technically: build plan

> *Technically, you're a builder now.*

Technically is an open-source tool that takes a smart beginner with no technical background
and sets up their Mac and accounts so they are set up exactly like a developer: Git, a GitHub
account, the command-line tools, and the ability to launch apps. Setup takes about 10 minutes,
entirely inside their agent's chat. Then Technically keeps teaching while it guides them through
their first real project, and they keep using it afterwards.

They paste ONE line into the agent they already have, e.g.

> Make me technical: github.com/Torazo5/technically

and the agent does the rest by following `go.md` in this repo.

Success = non-technical people become technical easily; the barrier is much lower.

---

## Decisions (made by the owner, do not reopen)

1. **Target user:** a smart beginner with no technical background who already has an AI
   subscription (Claude, ChatGPT, Grok).
2. **Setup is the product.** The finish line of setup is "you're set up like a developer", proven
   by doing what developers do: a first commit, a push to a private GitHub repo
   (`hello-technically`) and a deploy of a tiny public hello page to Vercel. It does not depend on
   having an idea.
3. **Light setup by default, more as options.** The default is Node, Git (Apple Command Line
   Tools), GitHub CLI and Vercel CLI, plus GitHub and Vercel accounts. The Supabase CLI and any
   paid extras are optional choices on the same screen; paid ones are clearly flagged. The
   database itself comes later, with the first project.
4. **Teaching continues after setup.** During setup: one plain line per step on what is happening
   and why, more only when asked or at a critical moment (cost, secrets, making something public,
   deleting, something broke). During the first project: a short "What just happened" at each
   milestone with the real technical name and why developers do it that way. `learner.md` records
   terms they've seen so the agent doesn't over-explain. No lessons, no levels.
5. **No AI-generated idea lists.** After setup the agent asks "What do you want to work on?" If they
   have nothing, `find-idea` asks about their work, routines, annoyances and what they track in
   spreadsheets or notes, reflects a real problem back and lets them choose. "Come back when
   something bugs you" is a fine answer. `idea-to-v1` then scopes it to one sentence (rest in
   `later.md`).
6. **One-time setup, then a return checkup.** Pasting the line again after setup runs `checkup`
   (tools, sign-ins, hello page, projects), fixes what's broken and asks "Start a new project or
   keep building?" A second project reuses everything.
7. **The chat is the only home base.** Decisions stay in chat, with one line of progress per step.
   The browser opens only for the GitHub sign-in, the Vercel sign-in and the live hello page: the
   agent app's built-in browser if it has one, otherwise the default browser. Never install or
   offer extra apps (no GitHub Desktop, no editor); only background tools.
8. **Never install anything without asking.** A quiet check only looks. One setup screen lists what
   will be installed and why; nothing installs until they say yes. Every later install (a new
   package, a new service, the Supabase CLI if skipped) gets the same yes/no.
9. **Agent-agnostic.** Works in Claude Code (desktop Code tab or CLI), Codex and Grok. Use the
   agent's own question tool (`AskUserQuestion` in Claude Code, multi-select where it exists);
   a numbered list only as a fallback.
10. **Hybrid project creation.** For a project, a Vercel deploy ("clone") link creates the private
    GitHub repo from `template/`, the Vercel project and a Supabase database through Vercel's
    Supabase integration. The agent handles local setup, env checks, verification and fixes with
    the CLIs.
11. **Security behind the scenes.** Silent unless something is wrong; then one plain sentence and a
    fix. Leaked keys and open database tables BLOCK "ship it"; everything else warns and ships.
12. **Resumable.** `setup-state.json` records finished steps; pasting the line again resumes.
13. **Email:** no fixed provider. Supabase's built-in email is for testing only; the agent decides per
    project when to add one (e.g. Resend), with approval.
14. **Continuity:** agents already read CLAUDE.md / AGENTS.md. `ship-it` keeps "Where we are /
    Next up" at the bottom of CLAUDE.md up to date.
15. **Free by default:** $0 beyond their AI subscription (GitHub, Vercel, Supabase free tiers).
    Anything that costs money is flagged and never added without an explicit yes.
16. **Open source**, MIT. No telemetry. Mac first (macOS); Windows later.
17. **Never show raw errors.** Scripts print short codes (`ERR_NODE_PERMS`); `errors.md` maps each to
    one plain sentence plus the fix.

---

## Repo layout

```
technically/
├── README.md        landing: the one line + where to paste it
├── go.md            THE playbook: Part 1 setup, Part 2 first project, Part 3 returning
├── catalog.md       services a project can add: when, effort, cost, how to connect
├── errors.md        error code → one plain sentence + fix
├── SAFETY.md        plain-words "what this does to your computer and accounts"
├── scripts/         small, readable, POSIX sh or zero-dependency Node; each prints ERR_ codes
│   ├── check.sh         detect OS, Node, git/Xcode CLT, CLIs and sign-ins; changes nothing
│   ├── install.sh       install ONLY what the user approved (user folder, no sudo)
│   ├── hello.sh         create | save | launch the hello-technically page (setup steps 6-7)
│   ├── doctor.sh        read-only health check for returning users (checkup)
│   ├── after-create.sh  project: clone, vercel link + env pull, ignore checks, skills, npm install, run
│   ├── guard.sh         pre-ship security checks (block / warn)
│   ├── verify.sh        live write/read/delete against /api/setup-check
│   └── state.sh         read/write setup-state.json + setup-log.json timings
├── template-hello/  index.html for the first save point and launch
├── template/        Next.js (App Router) + Supabase (@supabase/ssr) + email/password login, locked down
├── skills/          copied into every new project (SKILL.md format; mirrored in AGENTS.md)
│   ├── find-idea/  idea-to-v1/  new-project/  ship-it/  checkup/
│   ├── history/  undo/  explain/  tour/  what-just-happened/
│   ├── is-this-safe/  security-check/
│   └── fix-env/  fix-paused-db/  fix-leaked-key/  fix-build/
└── tests/           guard.sh, state.sh, hello.sh (stubs + temp HOME, no real accounts)
```

---

## The flow (`go.md`)

Time each setup step into `setup-log.json`; show the elapsed time at the end. Goal: ~10 min.

**Part 1: Setup** (state steps 0-8)

0. **Resume.** Setup done → Part 3. Partly done → continue. Otherwise start.
1. **Computer check** (`check.sh`): changes nothing.
2. **Setup approval:** one screen. Light default (missing tools only) plus optional multi-select
   (Supabase CLI, flagged paid extras). Mentions the private repo and the public hello page.
3. **Tools** (`install.sh` with the approved list). Apple's dialog runs in parallel with sign-ins.
4. **GitHub:** account, `gh auth login` (browser, sign-in code copied to the clipboard),
   `gh auth setup-git`, git identity with the private noreply email if missing.
5. **Vercel:** account (sign up with GitHub), `vercel login`.
6. **First save point** (`hello.sh create`, `hello.sh save`): first commit, private repo, push.
7. **First launch** (`hello.sh launch`): the Vercel CLI deploys the page directly (it isn't connected
   to GitHub); live https URL, saved as `hello`.
8. **You're set up:** the live page opens, "🎉 You're set up like a developer", a short chat summary
   (tools, GitHub, Vercel, live link), then "What do you want to work on?"

**Part 2: First project** (teaching milestones: project created, first local run, first table,
first commit, first deploy, first sign-up)

- What to work on (`find-idea` if needed) → scope (`idea-to-v1`) → create (`new-project`: deploy
  link, `after-create.sh`, Supabase auth settings) → build the first slice (migrations with RLS,
  guard) → `ship-it` → prove it (`verify.sh`, then remove the setup check) → hand-off:
  *"Technically, you're a builder now."*

**Part 3: Returning:** `checkup` (`doctor.sh`) → fix → "new project or keep building?"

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

- **find-idea** no idea yet: ask about their work, routines and annoyances; no AI idea lists.
- **new-project** create a project with the deploy link and `after-create.sh` (points at go.md Part 2).
- **checkup** returning user: `doctor.sh`, fix what's broken, then new project or keep building.
- **idea-to-v1** cut the idea to one shippable thing; park the rest in `later.md`.
- **ship-it** guard → commit with a plain message → push → wait for Vercel → "Live in ~30s"; update
  "Where we are" in CLAUDE.md.
- **history** "what have we changed?" → plain list of recent saves.
- **undo** "undo that" / "go back to this morning" → safe revert (never rewrites pushed history).
- **explain / tour / what-just-happened** short, analogy first, pointing at THEIR files; used at
  teaching milestones and on request.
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

## Definition of done (v2)

- [ ] README with the one line and where to paste it.
- [ ] `go.md` Parts 1-3 complete and agent-agnostic; `catalog.md`, `errors.md`, `SAFETY.md` match.
- [ ] `state.mjs` uses the 9 setup step names and converts older state files; setup ends in chat
      with the live hello page open.
- [ ] `hello.sh` (create/save/launch, re-runnable, repo verified PRIVATE) and `template-hello/`.
- [ ] `doctor.sh` read-only, `check.sh`-style lines.
- [ ] Skills `find-idea`, `new-project`, `checkup` written; others updated for teaching.
- [ ] All scripts readable, `shellcheck` clean, each failure mapped to an ERR_ code.
- [ ] `template/` builds (`npm run build`) and passes lint; login works; RLS on; `/api/setup-check`.
- [ ] Vercel clone link documented in go.md Part 2 (URL params verified against current docs).
- [ ] `tests/guard.sh`, `tests/state.sh`, `tests/hello.sh` pass with stubs and a temp HOME.
- [ ] A dry-run of the whole flow as far as possible without real accounts; list exactly what still
      needs a human click-through with real accounts.
- [x] MIT LICENSE, CONTRIBUTING.md (how to add a catalog entry, error code, fix skill).

Later: Windows, nightly end-to-end run in a macOS VM, "going public" checklist, free-tier usage
warnings, "update technically", leave/export, "I got stuck" issue report, landing page + demo video.
