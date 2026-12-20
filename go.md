# Make me technical

Follow this playbook when someone pastes the Technically line. Speak their language. Keep the chat short and explain terms when asked or when a decision involves security, credentials, money, public access, data loss, or an error. Never quote provider errors or credentials. Use [errors.md](errors.md) for script codes and give one sentence and a fix. Read [SAFETY.md](SAFETY.md) before starting.

Any agent can read these files. Use your coding session’s terminal and browser. If you can read files but cannot execute commands or open local pages, explain the capability needed and pick up in a coding session of the same agent. Ask every choice with the agent’s built-in question tool when it has one: `AskUserQuestion` in Claude Code, or the equivalent clickable question or multi-select UI in Codex and Grok. Use a numbered list only when no such tool exists. “Reply with numbers, or press Enter for my picks” is fine for service suggestions. Installs and paid actions always need an explicit yes.

## 0. Resume

Fetch this repository’s source into a temporary folder with existing tools. If Git is unavailable on macOS, use GitHub’s **Code → Download ZIP**, or fetch `https://github.com/Torazo5/technically/archive/refs/heads/main.zip` and unpack it with the Mac’s built-in tools. Verify the source is `Torazo5/technically`. A browser-only read is enough to start the conversation. Use the same trusted source revision for the scripts and skills. Export `PATH="$HOME/.technically/tools/bin:$PATH"` in shells used by this flow and set `NEXT_TELEMETRY_DISABLED=1` and `VERCEL_TELEMETRY_DISABLED=1`.

Read `~/.technically/setup-state.json` if it exists. Use `scripts/state.sh show` and resume at the first unfinished step. Keep completed resources and compare the saved names to the browser before retrying an interrupted creation. If the steps are all done, reopen that project and continue with its AGENTS.md or CLAUDE.md. Start and finish each numbered step with `scripts/state.sh start N` and `scripts/state.sh finish N`. Use `state.sh set KEY VALUE` for non-secret details like `idea`, `later`, `slug`, `approved`, `repo` (owner/name), `scope` (Vercel team slug), `project`, `ref` (Supabase project ref), `path`, and `live`. Store no tokens, passwords, or raw logs. If Node is missing, keep timestamps and decisions in chat until it’s installed, then record those times with `start N ISO_TIME` and `finish N ISO_TIME`. Steps can overlap. `scripts/state.sh log` reads the breakdown in `setup-log.json`.

On a fresh start, before anything else, ask with the built-in question tool: “Where do you want to set up?” with the options **Here in the chat** and **In a page in my browser**. Skip the question if the line includes “visual” (browser) or the saved `visual` value answers it. For the browser, set `visual` to `yes` and run `scripts/progress.sh` after each change. Open the returned local file once; it refreshes itself. Whenever the person has something to do, set `now` to one plain sentence about it and, when there is a page to open, `link` (https only) and `label` (the button text, like “Open Vercel sign-in”). Starting or finishing a step clears them. Decisions stay in chat.

## 1. Pick the first thing to build

Ask “What do you want to build?” Use [idea-to-v1](skills/idea-to-v1/SKILL.md). Agree on one sentence that says who can do what this week. Save the sentence and a short list of deferred features. Write the deferred list in `later.md` when the local copy exists. Pick a lowercase slug using letters, numbers and hyphens. Look in [catalog.md](catalog.md) for integrations the first slice actually needs. Keep the project and repository names aligned.

## 2. Check quietly

Run `scripts/check.sh`. It only probes the Mac, Node/npm, Git/Xcode Command Line Tools and the GitHub, Vercel and Supabase CLI sessions. No files, accounts or installs should change. An absent CLI does not mean the person lacks an account.

## 3. Ask once for setup

Show one screen with a rough time and $0 for free-tier use. List only missing tools and explain each in a few words. Node runs the app. Git makes save points. GitHub, Vercel and Supabase command-line tools connect the app to the person’s accounts. Include the app’s locked dependencies from `npm install`. Say that the browser will ask them to sign in to GitHub and Vercel and approve Supabase. GitHub code stays private. The Vercel production address may be reachable by anyone and the app’s sign-in protects user data. Preview copies require Vercel sign-in. Give **Go** and **Tell me more** choices. Show only relevant optional services and flag costs, including purchases such as a sender domain. Wait for an explicit yes and record exactly which installs they approved. Ask again before any later package or service installation.

## 4. Install and sign in

Start `scripts/install.sh --approved git` if needed so the person can approve Apple’s Command Line Tools dialog. In parallel, run the installer with the other approved tool names in dependency order, for example `scripts/install.sh --approved node gh vercel supabase`. It uses the user folder and checks release checksums for Node and GitHub CLI. Wait for Apple’s installer to finish before cloning.

Open [GitHub sign-in](https://github.com/login), then [Vercel sign-in](https://vercel.com/login). Wait for the person to finish. Use free accounts and the intended GitHub owner and Vercel scope. Run browser-based CLI sign-ins only where needed. For GitHub use `gh auth login --hostname github.com --git-protocol https --web --clipboard`, then `gh auth setup-git --hostname github.com`. For Vercel run `vercel login`. For Supabase run `supabase login` after Marketplace provisioning if needed. Keep one-time device codes out of chat. Tell the person when a code is already on their clipboard or when the CLI needs the one-time browser confirmation code entered back into its prompt. Never ask for a personal access token, password, or a session cookie.

## 5. Open the deploy link

Construct this exact URL with the chosen slug substituted for both instances of `my-app`. Open it and wait for the person to finish. The source URL points at the starter subdirectory, so Vercel clones that subdirectory as the new repository root.

```text
https://vercel.com/new/clone?repository-url=https%3A%2F%2Fgithub.com%2FTorazo5%2Ftechnically%2Ftree%2Fmain%2Ftemplate&project-name=my-app&repository-name=my-app&integration-ids=oac_VqOgBHqhEoFTPzGkPd7L0iH6
```

`repository-url` accepts a public source URL, `project-name` and `repository-name` prefill the names, and `integration-ids` requires the Supabase Marketplace integration. The ID is published in Vercel’s Supabase listing. Vercel’s button requires the source branch and folder to be publicly readable. If the Technically source is private or the starter has not merged, report `ERR_TEMPLATE_UNAVAILABLE`. Publishing this source is the maintainer’s decision. [Vercel deploy button](https://vercel.com/docs/deploy-button) · [Subdirectory example](https://github.com/vercel/next.js/tree/canary/examples/with-supabase) · [Vercel Marketplace Supabase](https://vercel.com/marketplace/supabase)

Guide the person through these browser actions and wait for “done.”

1. Select the GitHub owner and intended Vercel Hobby scope. Authorize the Vercel GitHub app when prompted. Confirm the new repository is **Private** and click **Create**.
2. In the integration step choose **Add Supabase**. Accept the provider terms, name the new database, select a nearby region and select the **Free** plan. Confirm the displayed total is $0. Wait for the resource and first deployment. If the integration step is missing, open the [Supabase Marketplace listing](https://vercel.com/marketplace/supabase), click **Install**, select the same scope, select **Create Database**, and connect the new Free resource to this project. Then redeploy if needed.
3. In Vercel **Settings → Environment Variables**, check the names and targets only. The app needs `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` for Production, Preview and Development. The older `NEXT_PUBLIC_SUPABASE_ANON_KEY` is accepted when the project has legacy keys. If Development is missing, update the resource connection targets or add only the two public values from Supabase **Connect**. The integration can attach privileged variables as well. Remove or exclude them from the app’s environments when the dashboard permits it, leave them unused if integration-managed, and never copy them into the repository or the app’s local env file. The setup script retains only validated public settings. [Supabase Marketplace environment variables](https://supabase.com/docs/guides/integrations/vercel-marketplace) · [Supabase key types](https://supabase.com/docs/guides/api/api-keys)
4. In **Settings → Deployment Protection**, enable **Vercel Authentication** with **Standard Protection** for previews. Treat those previews as production-data access if they use the same Supabase project. Use test data and only trusted preview contributors. In GitHub **Settings → Code security**, turn on secret scanning and push protection if available for this private repo and verify Dependabot updates are enabled. The local hook covers common secret formats independently. If spending controls are available, suggest budget alerts and keep the free plan.

Save the exact repo, scope, project, Supabase ref and production origin. Do not start over if Vercel already created any of them.

## 6. Bring it home

Run `scripts/after-create.sh --approved OWNER/REPO SLUG VERCEL_PROJECT VERCEL_SCOPE` in its own terminal. It checks the repo is private, verifies the origin on resume, verifies env ignore rules before copying, links that Vercel project, pulls Development vars, retains only validated public settings in `.env.local`, copies project skills and instructions, creates a local pre-commit guard and installs the template’s approved npm dependencies. It starts Next.js on loopback and opens the local app. Keep that terminal running. If a hook already exists, preserve it and add the guard to it. Never overwrite an existing local project or `.env.local` during a retry. Write the saved deferred list to `later.md`. Create `learner.md` only as needed with terms the person already knows. Store no profiling, chat logs or credentials.

From the local repo, authenticate the Supabase CLI via browser if needed and run `supabase link --project-ref REF` using the exact ref shown in the integration. If the browser account requires a different Supabase organization, help the person navigate from Vercel **Storage → resource → Open in Supabase**. The CLI uses the user’s own credentials. Confirm the target is the database created for this app.

Before testing Auth, in Supabase **Authentication → Sign In / Providers → Email** enable email and email confirmation, and set the minimum password to 12. Keep anonymous sign-ins off. In **Authentication → URL Configuration**, set **Site URL** to the production origin. Allow the exact production URL with `/auth/callback` and `http://localhost:3000/auth/callback`. Add exact trusted preview callbacks only if you test sign-up there. If production uses a custom domain, set server-side `APP_ORIGIN` to that HTTPS origin and redeploy. Keep the default confirmation template with its confirmation URL. Signing up and opening its confirmation link in the same browser preserves the PKCE session. The built-in mail service is for testing with a Supabase organization member’s email and a current limit of two messages per hour. Add custom SMTP only when needed, with approval. [Supabase SSR](https://supabase.com/docs/guides/auth/server-side/creating-a-client) · [Default email service](https://supabase.com/docs/guides/auth/auth-smtp)

## 7. Ship their first slice

Build the agreed feature on the starter and iterate on the local app with the person. Use Supabase’s user session in server-side data operations and enforce row ownership in SQL. Use `supabase migration new NAME`, add an explicit RLS enable statement in the same migration as every table, give each operation the minimum grant and review the policy for both owner and other-user access. No privileged key belongs in project code, the browser or the project’s local env files.

Before any push run `.technically/scripts/guard.sh` from the project root. Run lint and a build, with telemetry disabled. For schema changes review `supabase db push --remote --dry-run`, then run `supabase db push --remote --skip-vault` against the confirmed new database. If an agent session cannot take the CLI confirmation, use `--yes` after the changes and target have been authorized. Get specific consent for destructive changes. Rerun the guard after applying migrations and before pushing the code. Stop for any blocker. Explain warnings with a fix and assess them without stopping the ship. For `ERR_GUARD_PUBLIC_ENV`, move the value to a server-only env name, change its consumers to run on the server, and rotate if it has already been delivered to browsers. Never move a database bypass key into the project. [Supabase CLI destinations](https://supabase.com/docs/guides/local-development/local-and-hosted-projects)

In Vercel Settings, add `TECHNICALLY_SETUP_CHECK=1` to Production for the temporary check. Using [ship-it](skills/ship-it/SKILL.md), update CLAUDE.md, stage the intended changes, run the staged guard, commit and push. Wait for Vercel to deploy the new exact commit. Use the GitHub commit deployment/check and `vercel inspect DEPLOYMENT_URL --wait`; check the deployment’s commit before treating the production alias as current. Use [fix-build](skills/fix-build/SKILL.md) if needed. Verify the actual first feature too.

## 8. Prove it

Run `.technically/scripts/verify.sh LIVE_ORIGIN --browser` and guide the person to create a test account with their Supabase organization email. They open the confirmation email in the same browser, then try sign-out and sign-in. On the account page they click **Check database connection**. Confirm the live browser shows `{"ok":true}`. It posts to `/api/setup-check` using their session. The database writes, reads and deletes a temporary row in one transaction, under the same ownership rules as the app. For automated checks with a disposable authenticated test user, the script also posts directly when given its short-lived user access token on stdin. Keep tokens out of chat, the command line, and saved files.

Remove `TECHNICALLY_SETUP_CHECK` from Vercel and redeploy. This disables the HTTP route on new deployments. To also disable it on older immutable deployments, generate a cleanup migration with `supabase migration new remove_setup_check`, then drop `public.technically_setup_check()` and `public._setup_check` in that order. Explain that the table holds temporary verification rows only and get consent before dropping it. Apply the migration, use the guard and ship it. Verify the current endpoint is disabled and the actual feature still works. If the browser test or deployment is incomplete, say what remains. After verification say **“🎉 Your app is live at ___ and talking to your database.”** Include elapsed time and the short breakdown from `state.sh log`.

## 9. Hand off

Give five short lines with the person’s links and names.

- Your code is saved on GitHub.
- Your app is live on Vercel.
- Your data lives in Supabase.
- Say “ship it” to update the live app.
- Say “undo” or “explain ___” anytime.

Finish with *Technically, you’re a builder now.*
