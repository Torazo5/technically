---
name: fix-build
description: Find and fix the cause of a failed Vercel build.
---

Find the failed deployment for the intended commit. Read `vercel inspect DEPLOYMENT_URL --logs` privately and find the first actionable error. Give one plain sentence about the cause. Reproduce locally with `npm run build` where possible, use `fix-env` if settings are missing, and make the smallest repair. Run the ship checks, push and confirm the resulting deployment is ready.
