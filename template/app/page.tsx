import { redirect } from 'next/navigation'
import { authenticate } from './actions'
import { serverClient } from '../lib/supabase'

const messages: Record<string, string> = {
  unavailable: 'Sign-in is still being set up.',
  short: 'Choose a password with at least 12 characters.',
  confirm: 'Check your email. Open the confirmation link in the same browser you used to sign up.',
  invalid: 'Sign-in failed. Check your email and password and confirm your email first.',
  'signup-failed': 'Sign-up failed. Check the address or try again in a few minutes.',
  'confirmation-failed': 'That confirmation link did not work. Try signing in or request a fresh link.',
}

export default async function Home({ searchParams }: { searchParams: Promise<{ status?: string }> }) {
  const supabase = await serverClient()
  if (supabase && (await supabase.auth.getClaims()).data?.claims.sub) redirect('/account')
  const { status } = await searchParams
  const message = status && Object.hasOwn(messages, status) ? messages[status] : undefined

  return <>
    <h1>Your app</h1>
    {message && <p role="status">{message}</p>}
    {supabase ? (
      <form action={authenticate}>
        <label>Email <input name="email" type="email" autoComplete="email" required /></label>
        <label>Password <input name="password" type="password" autoComplete="current-password" maxLength={72} required /></label>
        <button name="mode" value="signin">Sign in</button>
        <button name="mode" value="signup">Create an account</button>
      </form>
    ) : <p>Sign-in will be available once your database is connected.</p>}
  </>
}
