---
name: fix-leaked-key
description: Rotate a leaked credential, remove it from Git and coordinate history cleanup.
---

Stop the ship. Identify the provider and rotation path without repeating the value. Revoke or rotate it promptly, save the replacement in the correct secret settings, then test and remove the value from all tracked files. Keep credentials that bypass Supabase RLS outside the app. If already pushed, explain that removing a commit will leave copies in forks, caches and other clones until those are addressed. With the user's explicit approval to install and rewrite history, use `git filter-repo` in a fresh private clone to remove the offending paths or replace the secret text using a protected local replacement file. Check all affected refs, coordinate with other collaborators, and force-push only the agreed refs with explicit consent. Rotate first even if history cleanup has to wait.
