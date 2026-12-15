import { parseEnv } from 'node:util'
import { readFileSync, writeFileSync } from 'node:fs'

let error = 'ERR_ENV_PULL'
try {
  const vars = parseEnv(readFileSync(process.argv[2], 'utf8'))
  const url = vars.NEXT_PUBLIC_SUPABASE_URL
  const publishable = vars.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY
  const anon = vars.NEXT_PUBLIC_SUPABASE_ANON_KEY
  error = 'ERR_ENV_MISSING'
  if (!/^https:\/\/[a-z0-9]+\.supabase\.co\/?$/.test(url ?? '')) throw Error()
  const lines = [`NEXT_PUBLIC_SUPABASE_URL=${url}`]
  if (/^sb_publishable_[\w-]+$/.test(publishable ?? '')) {
    lines.push(`NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY=${publishable}`)
  } else if (/^[\w-]+\.[\w-]+\.[\w-]+$/.test(anon ?? '') &&
             JSON.parse(Buffer.from(anon.split('.')[1], 'base64url')).role === 'anon') {
    lines.push(`NEXT_PUBLIC_SUPABASE_ANON_KEY=${anon}`)
  } else {
    throw Error()
  }
  error = 'ERR_ENV_PULL'
  writeFileSync(process.argv[3], lines.join('\n') + '\n', { mode: 0o600, flag: 'wx' })
} catch {
  console.error(error)
  process.exitCode = 1
}
