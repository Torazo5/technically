# Contributing

Read [PLAN.md](PLAN.md), then build and check the change in a branch. Keep prose readable for a first-time builder. Test account-independent changes locally and describe any browser or account steps you could not verify.

- To add a catalog entry, include the requirement that triggers it, effort, free or paid terms, an official pricing link and the smallest safe connection path.
- To add an error, emit one `ERR_…` code on stderr and return nonzero for a blocker. Add one sentence and a fix to [errors.md](errors.md). Warnings use the same format and return success when there are no blockers. Keep provider logs and credentials out of normal output.
- To add a fix skill, create `skills/<name>/SKILL.md` with a name and description in the frontmatter. Give it a clear trigger and one small diagnostic and recovery path. Update the template’s AGENTS.md and CLAUDE.md so agents can also find it by intent.

Use Node 24. From `template/` run `npm ci`, `npm run lint` and `npm run build`. Run `shellcheck -x scripts/*.sh tests/*.sh`, `sh tests/guard.sh`, `sh tests/state.sh` and `sh tests/hello.sh` from the repo root.
