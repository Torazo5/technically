import { redirect } from 'next/navigation'
import { signOut } from '../actions'
import { serverClient } from '../../lib/supabase'

export default async function Account({ searchParams }: { searchParams: Promise<{ status?: string }> }) {
  const supabase = await serverClient()
  const claims = (await supabase?.auth.getClaims())?.data?.claims
  if (!claims?.sub) redirect('/')
  const { status } = await searchParams

  return <>
    <h1>Your account</h1>
    <p>Signed in as {claims.email}.</p>
    {status === 'signout-failed' && <p role="status">Sign-out failed. Try again.</p>}
    <form action={signOut}><button>Sign out</button></form>
    {process.env.TECHNICALLY_SETUP_CHECK === '1' && (
      <form action="/api/setup-check" method="post">
        <p>Check that your app can save, read and remove a temporary row.</p>
        <button>Check database connection</button>
      </form>
    )}
  </>
}
