# Make me technical

Follow this playbook when someone pastes the Technically line. The goal: set the person up like a developer, once, then keep teaching while they build their first real project. Part 1 is setup (about 10 minutes, the same for everyone). Part 2 is their first project. Part 3 is for when they come back.

Speak their language. Keep the chat short. Never quote provider errors or credentials. Use [errors.md](errors.md) for script codes and give one sentence and a fix. Read [SAFETY.md](SAFETY.md) before starting.

Any agent can read these files. Use your coding session’s terminal. If you can read files but cannot run commands, explain the capability needed and pick up in a coding session of the same agent.

**Questions.** Ask every choice with the agent’s built-in question tool: `AskUserQuestion` in Claude Code, or the equivalent clickable question or multi-select UI in Codex and Grok. Use a numbered list only when no such tool exists (“Reply with numbers, or press Enter for my picks”). Installs and paid actions always need an explicit yes.

**Teaching.** During setup, give one plain line per step: what is happening and why. Say more only when asked or at a critical moment: cost, secrets, making something public, deleting, or something broke. In Part 2, teach at each milestone (see [Teaching milestones](#teaching-milestones)).

**Opening pages.** The chat is home base. During setup, open a page only for GitHub sign-in, Vercel sign-in and their live hello page. Use your app’s built-in browser if you have one, such as the Browser panel in Claude desktop’s Code tab or the in-app browser in Codex desktop. Otherwise, or if a page or sign-in fails there, use `open URL` for their normal browser. For each sign-in, say “Do X there, then come back here,” and wait. Check it with the CLI before moving on. Never type a password or approve a sign-in for them.

# Part 1: Setup

Start and finish each step with `scripts/state.sh start N` and `scripts/state.sh finish N`. Use `scripts/state.sh set KEY VALUE` for non-secret details only: `approved`, `login`, `hello`, `phase`, and in Part 2 `idea`, `later`, `slug`, `repo` (owner/name), `scope` (Vercel team slug), `project`, `ref` (Supabase project ref), `path`, `live`. Store no tokens, passwords or raw logs. If Node is missing, keep timestamps and decisions in chat until step 3 installs it, then record them with `start N ISO_TIME` and `finish N ISO_TIME`. Steps can overlap. `scripts/state.sh log` reads the time breakdown.

**Progress.** When a step finishes, say so in one line, like “✅ 3 of 8: Tools installed.” There is no progress page.

## 0. Resume

Fetch this repository’s source into `~/.technically/source` with existing tools, replacing any older copy there. Skills and later sessions run Technically’s scripts from that folder, so it is called the Technically source. If Git is unavailable on macOS, use GitHub’s **Code → Download ZIP**, or fetch `https://github.com/Torazo5/technically/archive/refs/heads/main.zip` and unpack it with the Mac’s built-in tools. Verify the source is `Torazo5/technically`. A browser-only read is enough to start the conversation. Use the same trusted source revision for the scripts and skills. Export `PATH="$HOME/.technically/tools/bin:$PATH"` in every shell used by this flow and set `NEXT_TELEMETRY_DISABLED=1` and `VERCEL_TELEMETRY_DISABLED=1`.

Read `~/.technically/setup-state.json` with `scripts/state.sh show` if it exists.

- Step 8 finished: setup is done. Go to [Part 3](#part-3-returning).
- Some steps finished: resume at the first unfinished one. Keep anything already created and compare saved names to what exists before retrying a creation.
- No state: set `phase` to `setup` and go to step 1.

## 1. Computer check

Say: “I’m checking what’s already on your Mac. Nothing changes.” Run `scripts/check.sh`. It prints lines like `node ready`, `git needed`, `gh signed-in`, `vercel sign-in-needed`. It only looks. An absent CLI does not mean the person lacks an account.

## 2. Setup approval

Show one screen. Rough time (about 10 minutes) and $0.

**Light setup (default).** List only what is missing, a few words each:

- Node: runs apps on your Mac.
- Git (Apple’s Command Line Tools): save points for your work. Apple shows its own pop-up.
- GitHub CLI: connects your Mac to GitHub, where your code is saved.
- Vercel CLI: puts your apps online.

Also say: you’ll sign in to GitHub and Vercel in your browser (free accounts). I’ll make a tiny page called `hello-technically`, save it to a **private** GitHub repository, and put it online on Vercel. That page is **public** and holds no personal information.

**Optional (multi-select, none preselected).**

- Supabase CLI: database tools. Free. Otherwise I’ll ask when your first project needs a database.
- Paid extras only when relevant, each clearly marked with its cost.

With `AskUserQuestion`, ask both in one call: “Ready to set up?” (**Go** / **Tell me more**) and “Add anything?” (multi-select). Wait for an explicit yes. Save the exact approved tool names in `approved`, like `node git gh vercel`. Ask again before any later install.

## 3. Tools

Say: “Installing your developer tools in your user folder.” If Git was approved, start `scripts/install.sh --approved git` first so the person can click through Apple’s Command Line Tools dialog. In parallel, run the installer with the other approved tools in dependency order, for example `scripts/install.sh --approved node gh vercel supabase`. It uses the user folder, needs no admin password and checks release checksums for Node and GitHub CLI. Steps 4 and 5 can start as soon as their CLI is installed. Wait for Apple’s installer to finish before any `git` command.

## 4. GitHub

Say: “GitHub is where developers save their code online.” If `check.sh` reported `gh signed-in`, skip the sign-in. Otherwise ask whether they have a GitHub account. If not, open [GitHub sign-up](https://github.com/signup) for a free account and wait for “done.”

Run the sign-in in the background and read its output:

```sh
gh auth login --hostname github.com --git-protocol https --web --clipboard </dev/null
```

It copies a one-time code to the clipboard and doesn’t open a browser itself. Once it says the code is copied, open `https://github.com/login/device` and say: “Sign in if asked, paste the code (it’s already copied), approve, then come back here.” Keep the code out of chat unless copying failed. Codes last about 15 minutes. If the command fails or the code expires, run it again for a new one.

When the command finishes, check it with `gh auth status --hostname github.com`, then run `gh auth setup-git --hostname github.com`. Never ask for a personal access token, password or session cookie. Save the GitHub username as `login`.

Set Git’s identity only if it is missing (`git config --global user.name` and `git config --global user.email` print nothing). Get the details with `gh api user --jq '.id, .login, .name'`. Then:

```sh
git config --global user.name "NAME_OR_LOGIN"
git config --global user.email "ID+LOGIN@users.noreply.github.com"
```

Say in one line: “Your save points are signed with a private GitHub address, so your real email stays hidden.” Keep an existing identity as it is.

## 5. Vercel

Say: “Vercel puts your apps online.” If `check.sh` reported `vercel signed-in`, skip the sign-in. Otherwise ask whether they have a Vercel account. If not, open [Vercel sign-up](https://vercel.com/signup), have them choose **Continue with GitHub** and the free **Hobby** plan, and wait for “done.”

Run the sign-in in the background and read its output:

```sh
CI=1 vercel login </dev/null
```

`CI=1` stops it opening a browser itself; set it for this command only. Open the full `https://vercel.com/oauth/device?user_code=…` address it prints, which already includes the code, and say: “Sign in with GitHub if asked, approve, then come back here.” If a normal browser window opens anyway, use that one. Codes last about 10 minutes; run it again for a new one. When the command finishes, check it with `vercel whoami`.

## 6. First save point

Say: “Now you’ll do what developers do every day: save your work and back it up.”

Run `scripts/hello.sh create`. It makes `~/Projects/hello-technically` with a small page and makes the first commit, “My first save point.” Teach in one line: “That save point is called a commit.” If it reports `ERR_HELLO_EXISTS`, a different folder already uses that name: ask the person before moving or renaming anything. For `ERR_GIT_IDENTITY` or `ERR_GITHUB_SIGNIN`, redo that part of step 4.

Run `scripts/hello.sh save`. It creates the private GitHub repository `hello-technically` and pushes the commit. Teach in one line: “Your code now lives in a private GitHub repository, or repo. Sending it there is called a push.” Both commands are safe to re-run.

## 7. First launch

Say: “Launching your page on the internet. This copy is public.” Run `scripts/hello.sh launch`. It deploys the page to Vercel production and prints only the https address. Save it as `hello`. Teach in one line: “Putting code online is called deploying.”

## 8. You’re set up

Open the `hello` link so they see their live page. Then say **“🎉 You’re set up like a developer.”** with the elapsed time from `scripts/state.sh log` and a short summary in the chat:

- Tools: what is now on their Mac.
- GitHub: their username and the private `hello-technically` repository.
- Vercel: signed in and ready to launch apps.
- Live page: the `hello` link.

Finish step 8, set `phase` to `building` and go straight to Part 2: “What do you want to work on?”

# Part 2: First project

Part 2 uses no numbered state steps. Save project details with `state.sh set`. Reuse everything from setup.

## Teaching milestones

At each milestone give a 2–3 sentence **“What just happened”**: what the step did, the real technical name, and why developers do it this way. Milestones: project created, first local run, first database table, first commit, first deploy, first sign-up. Add each term they’ve now seen to the project’s `learner.md` (terms only, no profiling or chat logs) and check it first so you don’t over-explain later. Offer [explain](skills/explain/SKILL.md) and [tour](skills/tour/SKILL.md) any time. Explain more at critical moments, as in setup.

## P1. What to work on

Ask: “What do you want to work on?” If they have no idea, use [find-idea](skills/find-idea/SKILL.md). Never offer AI-generated idea lists. Ask about their work, routines, annoyances and what they already track in spreadsheets or notes. Reflect a real problem back and let them choose. It is fine to say “Come back when something bugs you.”

## P2. Scope it

Use [idea-to-v1](skills/idea-to-v1/SKILL.md). Agree on one sentence that says who can do what this week. Save it as `idea` and a short deferred list as `later`. Write the list to `later.md` once the local copy exists. Pick a lowercase slug with letters, numbers and hyphens and save it as `slug`. Look in [catalog.md](catalog.md) for integrations the first slice actually needs. Keep the project and repository names aligned.

## P3. Approve the project

Use [new-project](skills/new-project/SKILL.md) for P3–P8. Show one short screen: a private GitHub repository, a Vercel project and a Supabase database, all on free plans. The production address may be reachable by anyone and the app’s sign-in protects user data. Preview copies require Vercel sign-in. List the app’s locked npm dependencies, the Supabase CLI if it is not installed (`scripts/install.sh --approved supabase`), and any catalog service the slice needs, with costs flagged. Supabase Free allows a limited number of active projects per organization; if they already have one in use, say so before creating another. Wait for an explicit yes.

## P4. Open the deploy link

Construct this exact URL with the slug substituted for both instances of `my-app`. Open it and wait for the person to finish. The source URL points at the starter subdirectory, so Vercel clones that subdirectory as the new repository root.

```text
https://vercel.com/new/clone?repository-url=https%3A%2F%2Fgithub.com%2FTorazo5%2Ftechnically%2Ftree%2Fmain%2Ftemplate&project-name=my-app&repository-name=my-app&integration-ids=oac_VqOgBHqhEoFTPzGkPd7L0iH6
```

`repository-url` accepts a public source URL, `project-name` and `repository-name` prefill the names, and `integration-ids` requires the Supabase Marketplace integration. The ID is published in Vercel’s Supabase listing. Vercel’s button requires the source branch and folder to be publicly readable. If the Technically source is private or the starter has not merged, report `ERR_TEMPLATE_UNAVAILABLE`. Publishing this source is the maintainer’s decision. [Vercel deploy button](https://vercel.com/docs/deploy-button) · [Subdirectory example](https://github.com/vercel/next.js/tree/canary/examples/with-supabase) · [Vercel Marketplace Supabase](https://vercel.com/marketplace/supabase)

Guide the person through these browser actions and wait for “done.”

1. Select the GitHub owner and intended Vercel Hobby scope. Authorize the Vercel GitHub app when prompted. Confirm the new repository is **Private** and click **Create**.
2. In the integration step choose **Add Supabase**. Accept the provider terms, name the new database, select a nearby region and select the **Free** plan. Confirm the displayed total is $0. Wait for the resource and first deployment. If the integration step is missing, open the [Supabase Marketplace listing](https://vercel.com/marketplace/supabase), click **Install**, select the same scope, select **Create Database**, and connect the new Free resource to this project. Then redeploy if needed.
3. In Vercel **Settings → Environment Variables**, check the names and targets only. The app needs `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` for Production, Preview and Development. The older `NEXT_PUBLIC_SUPABASE_ANON_KEY` is accepted when the project has legacy keys. If Development is missing, update the resource connection targets or add only the two public values from Supabase **Connect**. The integration can attach privileged variables as well. Remove or exclude them from the app’s environments when the dashboard permits it, leave them unused if integration-managed, and never copy them into the repository or the app’s local env file. The setup script retains only validated public settings. [Supabase Marketplace environment variables](https://supabase.com/docs/guides/integrations/vercel-marketplace) · [Supabase key types](https://supabase.com/docs/guides/api/api-keys)
4. In **Settings → Deployment Protection**, enable **Vercel Authentication** with **Standard Protection** for previews. Treat those previews as production-data access if they use the same Supabase project. Use test data and only trusted preview contributors. In GitHub **Settings → Code security**, turn on secret scanning and push protection if available for this private repo and verify Dependabot updates are enabled. The local hook covers common secret formats independently. If spending controls are available, suggest budget alerts and keep the free plan.

Save the exact `repo`, `scope`, `project`, `ref` and production origin as `live`. Do not start over if Vercel already created any of them. Milestone: **project created**.

## P5. Bring it home

Run `scripts/after-create.sh --approved OWNER/REPO SLUG VERCEL_PROJECT VERCEL_SCOPE` in its own terminal. It checks the repo is private, verifies the origin on resume, verifies env ignore rules before copying, links that Vercel project, pulls Development vars, retains only validated public settings in `.env.local`, copies project skills and instructions, creates a local pre-commit guard and installs the template’s approved npm dependencies. It starts Next.js on loopback and opens the local app. Keep that terminal running. If a hook already exists, preserve it and add the guard to it. Never overwrite an existing local project or `.env.local` during a retry. Save the folder as `path`. Write the deferred list to `later.md` and start `learner.md` with the terms from setup (commit, repository, push, deploy). Store no profiling, chat logs or credentials. Milestone: **first local run**.

From the local repo, authenticate the Supabase CLI via browser with `supabase login` if needed and run `supabase link --project-ref REF` using the exact ref shown in the integration. If the browser account requires a different Supabase organization, help the person navigate from Vercel **Storage → resource → Open in Supabase**. The CLI uses the user’s own credentials. Confirm the target is the database created for this app.

Before testing Auth, in Supabase **Authentication → Sign In / Providers → Email** enable email and email confirmation, and set the minimum password to 12. Keep anonymous sign-ins off. In **Authentication → URL Configuration**, set **Site URL** to the production origin. Allow the exact production URL with `/auth/callback` and `http://localhost:3000/auth/callback`. Add exact trusted preview callbacks only if you test sign-up there. If production uses a custom domain, set server-side `APP_ORIGIN` to that HTTPS origin and redeploy. Keep the default confirmation template with its confirmation URL. Signing up and opening its confirmation link in the same browser preserves the PKCE session. The built-in mail service is for testing with a Supabase organization member’s email and a current limit of two messages per hour. Add custom SMTP only when needed, with approval. [Supabase SSR](https://supabase.com/docs/guides/auth/server-side/creating-a-client) · [Default email service](https://supabase.com/docs/guides/auth/auth-smtp)

## P6. Build the first slice

Build the agreed feature on the starter and iterate on the local app with the person. Use Supabase’s user session in server-side data operations and enforce row ownership in SQL. Use `supabase migration new NAME`, add an explicit RLS enable statement in the same migration as every table, give each operation the minimum grant and review the policy for both owner and other-user access. No privileged key belongs in project code, the browser or the project’s local env files. Milestone: **first database table**.

Before any push run `.technically/scripts/guard.sh` from the project root. Run lint and a build, with telemetry disabled. For schema changes review `supabase db push --remote --dry-run`, then run `supabase db push --remote --skip-vault` against the confirmed new database. If an agent session cannot take the CLI confirmation, use `--yes` after the changes and target have been authorized. Get specific consent for destructive changes. Rerun the guard after applying migrations and before pushing the code. Stop for any blocker. Explain warnings with a fix and assess them without stopping the ship. For `ERR_GUARD_PUBLIC_ENV`, move the value to a server-only env name, change its consumers to run on the server, and rotate if it has already been delivered to browsers. Never move a database bypass key into the project. [Supabase CLI destinations](https://supabase.com/docs/guides/local-development/local-and-hosted-projects)

## P7. Ship it

In Vercel Settings, add `TECHNICALLY_SETUP_CHECK=1` to Production for the temporary check. Using [ship-it](skills/ship-it/SKILL.md), update CLAUDE.md, stage the intended changes, run the staged guard, commit and push. Wait for Vercel to deploy the new exact commit. Use the GitHub commit deployment/check and `vercel inspect DEPLOYMENT_URL --wait`; check the deployment’s commit before treating the production alias as current. Use [fix-build](skills/fix-build/SKILL.md) if needed. Verify the actual first feature too. Milestones: **first commit**, **first deploy**.

## P8. Prove it

Run `.technically/scripts/verify.sh LIVE_ORIGIN --browser` and guide the person to create a test account with their Supabase organization email. They open the confirmation email in the same browser, then try sign-out and sign-in. On the account page they click **Check database connection**. Confirm the live browser shows `{"ok":true}`. It posts to `/api/setup-check` using their session. The database writes, reads and deletes a temporary row in one transaction, under the same ownership rules as the app. For automated checks with a disposable authenticated test user, the script also posts directly when given its short-lived user access token on stdin. Keep tokens out of chat, the command line, and saved files. Milestone: **first sign-up**.

Remove `TECHNICALLY_SETUP_CHECK` from Vercel and redeploy. This disables the HTTP route on new deployments. To also disable it on older immutable deployments, generate a cleanup migration with `supabase migration new remove_setup_check`, then drop `public.technically_setup_check()` and `public._setup_check` in that order. Explain that the table holds temporary verification rows only and get consent before dropping it. Apply the migration, use the guard and ship it. Verify the current endpoint is disabled and the actual feature still works. If the browser test or deployment is incomplete, say what remains. After verification say **“🎉 Your app is live at ___ and talking to your database.”**

## P9. Hand off

Give five short lines with the person’s links and names.

- Your code is saved on GitHub.
- Your app is live on Vercel.
- Your data lives in Supabase.
- Say “ship it” to update the live app.
- Say “undo” or “explain ___” anytime.

Finish with *Technically, you’re a builder now.*

# Part 3: Returning

When step 8 is already finished, run [checkup](skills/checkup/SKILL.md). It uses `scripts/doctor.sh` (read-only) to report tools, GitHub, Vercel and Supabase sign-ins, whether the `hello` page is reachable, and the folders in `~/Projects`. Report in plain lines. Fix what is broken, asking before any install or sign-in. Then ask: “Start a new project or keep building PROJECT?” using the saved `project`.

- New project: go to [P1](#p1-what-to-work-on) with [new-project](skills/new-project/SKILL.md). No setup steps.
- Keep building: open the saved `path` and continue with its AGENTS.md or CLAUDE.md.
