# Add a service when the project needs it

Confirm current prices and free allowances in the provider’s dashboard before any signup or install. Pick what fits the first slice, offer the rest later, and ask before adding each service or package. Provider names are options.

| Need in the first slice | Service | Effort and cost | How to connect |
| --- | --- | --- | --- |
| Accounts, saved records, private lists | Supabase Auth + Postgres | Included with each new project on Free | Connect the Marketplace resource, keep email confirmation on, add owner-scoped policies and migrations. |
| Photos, attachments, receipts | Supabase Storage | Small. Free allowance shares the account’s limits | Create a private bucket, enable ownership-scoped object policies and issue short-lived signed links as needed. |
| Email confirmations for people outside the Supabase team | An SMTP provider such as Resend | Medium. Provider may have a free allowance. A sending domain can cost money | Verify a sender domain with the provider, use Supabase Auth’s custom SMTP settings, then test a confirmation message. Keep SMTP credentials in the provider settings. |
| Invitations, receipts, reminders from the app | Transactional email such as Resend | Medium. Free allowance or paid as usage grows. A domain can cost money | Connect a verified sender, save an API key in Vercel’s server-side settings, send from a server route with authorization and test limits. |
| Pay once, checkout, subscriptions | Stripe Checkout or Payment Links | Medium. Free test mode. Live transactions carry fees | Start in test mode. If the app must record payments, verify webhook signatures server-side and record events idempotently. Ask before switching to live mode. |
| A nicer web address | Custom domain through Vercel | Small. Registration or renewal usually costs money | Connect a domain already owned or get explicit approval for a purchase. Follow Vercel’s DNS directions, then update the Supabase redirect URL. |

[Supabase free plans](https://supabase.com/pricing) · [Supabase SMTP](https://supabase.com/docs/guides/auth/auth-smtp) · [Supabase Storage policies](https://supabase.com/docs/guides/storage/security/access-control) · [Resend pricing](https://resend.com/pricing) · [Stripe pricing](https://stripe.com/pricing) · [Vercel pricing](https://vercel.com/pricing)
