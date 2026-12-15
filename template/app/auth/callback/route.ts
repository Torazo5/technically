import { serverClient } from '../../../lib/supabase'

export async function GET(request: Request) {
  const code = new URL(request.url).searchParams.get('code')
  const supabase = await serverClient()
  const result = code && supabase && await supabase.auth.exchangeCodeForSession(code)
  return new Response(null, {
    status: 303,
    headers: {
      Location: result && !result.error ? '/account' : '/?status=confirmation-failed',
      'Cache-Control': 'private, no-store',
    },
  })
}
