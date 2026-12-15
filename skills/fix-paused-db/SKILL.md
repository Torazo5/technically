---
name: fix-paused-db
description: Diagnose a paused Supabase database and guide the user to restore it.
---

Check the exact project status in the Supabase dashboard. If it is paused, say that the database is taking a break and point to `https://supabase.com/dashboard/project/REF` with the actual ref. Ask the user to click **Restore project** if offered. After the dashboard shows it is healthy, retest the live data operation. If restore is unavailable, guide them to the dashboard's available backup or recovery option and get consent for any paid step.
