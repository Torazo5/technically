# Error codes

Share the sentence and fix, without provider output or credentials.

| Code | What happened | Fix |
| --- | --- | --- |
| `ERR_ARGS` | The command is missing a detail or has an invalid option. | Use the arguments shown in the playbook. |
| `ERR_BROWSER` | The browser did not open automatically. | Open the provided local page or account link. |
| `ERR_CLONE` | The project’s GitHub copy could not be opened safely. | Confirm the repo, sign in again if needed, and move or rename any unrelated folder using the same project name. |
| `ERR_CONSENT` | The install approval is missing. | Show the install list and use the approved command after the user says yes. |
| `ERR_DEPLOY` | Vercel could not launch the page. | Check the Vercel sign-in and connection, then run the launch step again. |
| `ERR_DEV` | The local app did not start. | Check the local server privately, fix the startup issue and retry. |
| `ERR_DEV_PORT` | Another app is using port 3000. | Stop the other server or choose a new port and update the exact Supabase callback. |
| `ERR_DOWNLOAD` | A tool download failed or did not match its published checksum. | Retry from the official release address and discard the failed download. |
| `ERR_ENV_MISSING` | The app is missing a valid Supabase URL or public key. | Connect Supabase and check both public settings in the matching environment. |
| `ERR_ENV_PULL` | Vercel settings could not be saved safely for local use. | Check the link, Development settings and local file permissions, then try again. |
| `ERR_ENV_TRACKED` | A project settings file can get into Git. | Ignore env and Vercel files, remove them from Git tracking and rotate any committed secrets. |
| `ERR_GIT_IDENTITY` | Git does not know which name and email to put on your save points. | Set the Git name and the private GitHub noreply email from the GitHub step, then retry. |
| `ERR_GIT_INSTALL` | Apple’s Git installer did not start. | Check for the Apple dialog or finish the pending Command Line Tools installation. |
| `ERR_GITHUB_SIGNIN` | The GitHub sign-in is missing or expired. | Sign in to GitHub again from the terminal, then retry. |
| `ERR_GUARD_AUDIT` | A dependency has a serious warning or the audit could not finish. | Review the audit privately and update the affected packages when possible. |
| `ERR_GUARD_AUTH` | A route or action appears to write data without checking who is signed in. | Review the write and add an authenticated user check and ownership rules. |
| `ERR_GUARD_PACKAGE` | A new package looks unusual or its registry details could not be checked. | Confirm the exact name, source and need for the package. |
| `ERR_GUARD_PUBLIC_ENV` | A browser-visible setting looks like it contains a secret. | Move the value and its use to the server, and rotate it if the browser has already received it. |
| `ERR_GUARD_RLS` | A database table is missing rules that limit who can see its rows. | Enable row-level security and add the intended access policies before shipping. |
| `ERR_GUARD_RLS_CHECK` | The database access rules could not be checked. | Connect the correct Supabase project using the supported CLI and retry when it is running. |
| `ERR_GUARD_SCAN` | The project files could not be checked for secrets. | Resolve any Git conflicts or file access errors and rerun the check. |
| `ERR_GUARD_SECRET` | A project file appears to contain a private key or credential. | Remove it from the commit and rotate it if anyone else could have received it. |
| `ERR_HELLO_EXISTS` | A different folder named hello-technically is already in Projects. | Move or rename that folder, then create the first page again. |
| `ERR_HELLO_MISSING` | The first page has not been created yet. | Run the create step for the first page, then retry. |
| `ERR_HELLO_REMOTE` | The first page folder points to a different GitHub repository. | Check the folder’s GitHub link and point it at your own hello-technically repository. |
| `ERR_HOOK` | The local Git check could not be installed automatically. | Add the staged guard to the existing hook or repair the hooks folder. |
| `ERR_INTERRUPTED` | Setup was interrupted. | Resume from the Technically line after checking any resources that were already created. |
| `ERR_NODE` | Node or npm is unavailable in this shell. | Use the approved Node install and add its tools directory to the shell path. |
| `ERR_NODE_PERMS` | The tool files could not be written in your user folder. | Check the permissions of the Technically folder and retry without administrator access. |
| `ERR_NPM_INSTALL` | The app dependencies did not install. | Check the network and Node version and inspect the install failure privately before retrying. |
| `ERR_OS` | This setup needs a Mac with Apple silicon or Intel. | Use an eligible Mac for this version. |
| `ERR_PROGRESS` | The local progress page could not be saved. | Check that the Technically folder is writable, then refresh the page. |
| `ERR_PROJECT` | The local project folder could not be prepared. | Check the path and folder permissions or choose an unused project name. |
| `ERR_PUSH` | The save point could not be uploaded to GitHub. | Check the GitHub sign-in and connection, then run the save step again. |
| `ERR_REPO_CREATE` | The private GitHub repository could not be created. | Check the GitHub sign-in and whether a repository with that name already exists, then retry. |
| `ERR_REPO_PRIVATE` | The GitHub repository could not be confirmed as private. | Sign in to the correct GitHub account and confirm private visibility before continuing. |
| `ERR_SAVE` | Git could not make the save point. | Check the folder permissions and Git setup privately, then retry. |
| `ERR_STATE` | Setup progress could not be read or saved. | Check permissions and repair the JSON from the last confirmed steps before resuming. |
| `ERR_TEMPLATE_UNAVAILABLE` | Vercel cannot read the Technically starter. | Use the released public source when it is available. |
| `ERR_TOOL_INSTALL` | An approved command-line tool could not be set up. | Check the official tool release and retry its install in the user folder. |
| `ERR_TOOL_MISSING` | A required command-line tool is missing. | Add the existing tool to the shell path or ask before installing it. |
| `ERR_VERCEL_LINK` | This folder could not be linked to the selected Vercel project. | Confirm the team, project and Vercel login before retrying. |
| `ERR_VERIFY_AUTH` | The database check needs a signed-in app user. | Sign in with a confirmed test account and retry from the account page. |
| `ERR_VERIFY_DATABASE` | The live app could not complete the database check. | Check the migration, confirmed user session and Supabase project, then try again. |
| `ERR_VERIFY_DISABLED` | The temporary database check is off. | Enable it for the initial check and redeploy, or leave it off if setup is complete. |
| `ERR_VERIFY_HTTP` | The live address did not return a usable database-check response. | Confirm the deployment URL, wait for it to be ready, and use the signed-in browser if it is protected. |
