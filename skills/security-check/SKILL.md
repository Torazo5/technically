---
name: security-check
description: Check for secret exposure, database access issues and dependency risks.
---

Run `.technically/scripts/guard.sh` and `supabase db advisors --remote --type security --level info` against the correct project. Inspect applicable GitHub scanning and Vercel preview protection settings. Report a short ✅ or ⚠️ list in plain words and use the error guide for fixes. Say which checks could not run. Keep raw output and values out of chat. Move browser-exposed secrets to server-only usage and rotate leaked values before shipping.
