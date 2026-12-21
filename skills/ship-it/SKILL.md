---
name: ship-it
description: Check the project, save the changes, and verify the Vercel deployment.
---

Review the diff and confirm the destination branch is the one connected to the expected live project. Run `.technically/scripts/guard.sh`, lint and the build. For DB changes review and apply only the intended migration to the confirmed target, with specific consent for destructive changes. Run the guard again after the migration. Stop for blockers, explain warnings and continue when the blocking checks pass.

Update the bottom of `CLAUDE.md` under **Where we are** and **Next up** with the shipped change and the next useful task. Stage the intended files, run `.technically/scripts/guard.sh --staged`, commit with a plain message and push without force. Use the deployment attached to that exact commit and `vercel inspect DEPLOYMENT_URL --wait`. Check the live feature. While it builds, give a time estimate only if the deployment status supports it. When ready, give the live link with a one-line **What just happened** (it's a deploy: Vercel built this commit and put it live), skipping terms already in `learner.md`. Use `fix-build` if it fails.
