# Your app

This project uses Next.js App Router and Supabase email/password authentication. The account page needs a signed-in user. The database policies in `supabase/migrations` control what each user can reach.

Run `npm install` and `npm run dev`, then open `http://localhost:3000`. Configure these in a local, ignored `.env.local` and the matching Vercel environments.

- `NEXT_PUBLIC_SUPABASE_URL` for the project URL.
- `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY` for the public key. `NEXT_PUBLIC_SUPABASE_ANON_KEY` is supported for legacy projects.
- `APP_ORIGIN` if sign-up uses a custom domain. Use an origin such as `https://example.com`.

Keep confirmation on, set the minimum password length to 12, and allow the exact app callback `/auth/callback` in Supabase Authentication settings. Use the default confirmation email and open the link in the same browser. The built-in mail service is restricted to organization members and is intended for testing.

For first deployment, apply the reviewed migration, temporarily enable `TECHNICALLY_SETUP_CHECK=1`, and use the authenticated account page to test the database. Disable that setting after the check. See the [Technically playbook](https://github.com/Torazo5/technically/blob/main/go.md).
