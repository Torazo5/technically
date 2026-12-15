import { NextResponse, type NextRequest } from 'next/server'
import { connect } from './lib/supabase'

export async function proxy(request: NextRequest) {
  let response = NextResponse.next({ request })
  const supabase = connect(() => request.cookies.getAll(), (updates, headers) => {
    for (const { name, value } of updates) request.cookies.set(name, value)
    response = NextResponse.next({ request })
    for (const { name, value, options } of updates) response.cookies.set(name, value, options)
    for (const [name, value] of Object.entries(headers)) response.headers.set(name, value)
  })
  await supabase?.auth.getClaims()
  response.headers.set('Cache-Control', 'private, no-store')
  return response
}

export const config = {
  matcher: ['/', '/account/:path*'],
}
