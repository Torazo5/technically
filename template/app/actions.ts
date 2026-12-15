'use server'

import { redirect } from 'next/navigation'
import { serverClient } from '../lib/supabase'

export async function authenticate(form: FormData) {
  const supabase = await serverClient()
  if (!supabase) redirect('/?status=unavailable')
  const email = form.get('email')
  const password = form.get('password')
  if (typeof email !== 'string' || typeof password !== 'string') redirect('/?status=invalid')

  if (form.get('mode') === 'signup') {
    if (password.length < 12) redirect('/?status=short')
    const domain = process.env.VERCEL_ENV === 'production'
      ? process.env.VERCEL_PROJECT_PRODUCTION_URL
      : process.env.VERCEL_URL
    const origin = process.env.APP_ORIGIN || (domain ? `https://${domain}` : 'http://localhost:3000')
    const { error } = await supabase.auth.signUp({
      email,
      password,
      options: { emailRedirectTo: new URL('/auth/callback', origin).href },
    })
    redirect(error ? '/?status=signup-failed' : '/?status=confirm')
  }

  const { error } = await supabase.auth.signInWithPassword({ email, password })
  redirect(error ? '/?status=invalid' : '/account')
}

export async function signOut() {
  const supabase = await serverClient()
  const { error } = await supabase?.auth.signOut() ?? {}
  redirect(error ? '/account?status=signout-failed' : '/')
}
