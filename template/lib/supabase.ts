import { createServerClient, type SetAllCookies } from '@supabase/ssr'
import { cookies } from 'next/headers'

export function connect(getAll: () => { name: string; value: string }[], setAll: SetAllCookies) {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL
  const key = process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY || process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY
  if (!url || !key) return null

  // A legacy key must explicitly identify the unprivileged anon role.
  if (!key.startsWith('sb_publishable_')) {
    try {
      if (JSON.parse(Buffer.from(key.split('.')[1], 'base64url').toString()).role !== 'anon') return null
    } catch {
      return null
    }
  }

  return createServerClient(url, key, { cookies: { getAll, setAll } })
}

export async function serverClient() {
  const jar = await cookies()
  return connect(() => jar.getAll(), (updates) => {
    try {
      for (const { name, value, options } of updates) jar.set(name, value, options)
    } catch {
      // Server Components cannot set cookies. Proxy refreshes them before rendering.
    }
  })
}
