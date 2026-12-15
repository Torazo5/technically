# Working on this app

Speak the user's language and keep replies short. Ask before installing anything, adding charges, sharing publicly, or taking destructive action. Keep credential values out of chat and Git. Use authenticated Supabase sessions, RLS and owner-scoped policies for data access. Keep Supabase administrator keys outside this project. Read [Technically's playbook](https://github.com/Torazo5/technically/blob/main/go.md) for onboarding or error recovery.

Skills live under `.agents/skills/<name>/SKILL.md` and `.claude/skills/<name>/SKILL.md` after onboarding. Read the matching skill when the user asks.

| Request | Skill |
| --- | --- |
| Scope a new idea | `idea-to-v1` |
| Ship it | `ship-it` |
| What changed? | `history`, `what-just-happened` |
| Undo | `undo` |
| Explain or show me around | `explain`, `tour` |
| Is this safe? Check security | `is-this-safe`, `security-check` |
| Fix missing configuration, a paused database, a leaked key, or a failed deploy | `fix-env`, `fix-paused-db`, `fix-leaked-key`, `fix-build` |

Before every ship, run `.technically/scripts/guard.sh`. Use [error meanings](https://github.com/Torazo5/technically/blob/main/errors.md) for codes.
