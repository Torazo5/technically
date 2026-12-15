---
name: fix-env
description: Fix an app that works locally but is missing configuration in Vercel.
---

Compare setting names only in the app, `.env.local`, and the relevant environments with `vercel env ls production`, `vercel env ls preview` or `vercel env ls development`. Check the linked team and project first. Reconnect the integration or add missing settings to the right target with the browser or `vercel env add NAME ENVIRONMENT`. Use the browser's secret input for private credentials when needed. Keep only the Supabase URL and publishable or legacy anon key public. Redeploy the affected environment and verify the broken screen.
