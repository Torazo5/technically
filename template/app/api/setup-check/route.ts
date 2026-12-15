import { NextRequest, NextResponse } from 'next/server'
import { serverClient } from '../../../lib/supabase'

function reply(body: object, status: number) {
  return NextResponse.json(body, { status, headers: { 'Cache-Control': 'private, no-store' } })
}

export async function POST(request: NextRequest) {
  if (process.env.TECHNICALLY_SETUP_CHECK !== '1') return reply({ error: 'ERR_VERIFY_DISABLED' }, 404)
  const authorization = request.headers.get('authorization')
  const token = authorization?.match(/^Bearer ([\w.-]+)$/)?.[1]
  if (!token && request.headers.get('sec-fetch-site') !== 'same-origin') {
    return reply({ error: 'ERR_VERIFY_AUTH' }, 403)
  }

  const supabase = await serverClient()
  if (!supabase) return reply({ error: 'ERR_ENV_MISSING' }, 503)
  const { data } = await supabase.auth.getClaims(token)
  if (!data?.claims.sub) return reply({ error: 'ERR_VERIFY_AUTH' }, 401)

  // The RPC runs as the current user. Pass the CLI test user's JWT on to the Data API.
  const { data: passed, error } = await (token
    ? supabase.rpc('technically_setup_check').setHeader('Authorization', `Bearer ${token}`)
    : supabase.rpc('technically_setup_check'))
  if (error || passed !== true) return reply({ error: 'ERR_VERIFY_DATABASE' }, 503)
  return reply({ ok: true }, 200)
}
