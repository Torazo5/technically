import { execFileSync, spawnSync } from 'node:child_process'
import { lstatSync, readFileSync, readdirSync } from 'node:fs'
import { basename } from 'node:path'

const mode = process.argv[2]
const staged = mode === '--staged'
const quiet = { stdio: ['ignore', 'pipe', 'ignore'], maxBuffer: 32 * 1024 * 1024, timeout: 20_000 }
const git = (...args) => execFileSync('git', args, quiet).toString()
const warned = new Set()
const warn = (code) => { if (!warned.has(code)) console.error(code); warned.add(code) }
const blocked = new Set()
const keyPattern = /sb_secret_[\w-]{12,}|(?:sk|rk)_live_[\w-]{12,}|-----BEGIN (?:[A-Z0-9]+ )*PRIVATE KEY-----|(?:ghp_|github_pat_|gho_)[\w]{20,}|postgres(?:ql)?:\/\/[^:/@\s]+:[^@\s]+@/i

function secret(text) {
  if (keyPattern.test(text)) return true
  const jwtPayloads = text.matchAll(/\beyJ[\w-]{5,}\.([\w-]{10,})\.[\w-]{8,}/g)
  for (const [, payload] of jwtPayloads) {
    try {
      if (JSON.parse(Buffer.from(payload, 'base64url')).role === 'service_role') return true
    } catch { /* This was not a JWT. */ }
  }
  return false
}

function workingFile(file) {
  try {
    return lstatSync(file).isFile() ? readFileSync(file, 'utf8') : ''
  } catch (error) {
    if (error.code === 'ENOENT') return ''
    throw error
  }
}

function publicSecret(text) {
  return text.split(/\r?\n/).some((line) => {
    const setting = line.match(/^\s*(?:export\s+)?(NEXT_PUBLIC_\w+)\s*=\s*(.+)/)
    return setting && (secret(setting[2]) || /SECRET|SERVICE_ROLE|PASSWORD|PRIVATE|TOKEN/.test(setting[1]))
  })
}

// A conservative lint for ordinary migrations. The hosted catalog check below measures actual RLS.
function migrationLint(migrations) {
  const unprotected = new Set()
  const identifier = '("[^"]+"|[\\w$]+)(?:\\s*\\.\\s*("[^"]+"|[\\w$]+))?'
  const create = new RegExp('^create\\s+(?:unlogged\\s+)?table\\s+(?:if\\s+not\\s+exists\\s+)?' + identifier, 'i')
  const alter = new RegExp('^alter\\s+table\\s+(?:if\\s+exists\\s+)?(?:only\\s+)?' + identifier + '\\s+(enable|disable)\\s+row\\s+level\\s+security\\b', 'i')
  const drop = new RegExp('^drop\\s+table\\s+(?:if\\s+exists\\s+)?' + identifier, 'i')
  const normalize = (word) => word.startsWith('"') ? word.slice(1, -1) : word.toLowerCase()
  for (const text of migrations) {
    const sql = text.replace(/--[^\n]*|\/\*[\s\S]*?\*\/|(\$[\w]*\$)[\s\S]*?\1|'(?:''|[^'])*'/g, ' ')
    for (const statement of sql.split(';')) {
      const chunk = statement.trim()
      const match = create.exec(chunk) || alter.exec(chunk) || drop.exec(chunk)
      if (!match) continue
      const [, first, second, action] = match
      if (second && normalize(first) !== 'public') continue
      const table = normalize(second || first)
      // An explicit hole may never be introduced by a shipped migration, even if a later
      // migration would close it. A later drop can remove a table that was protected.
      if (/^drop/i.test(chunk)) unprotected.delete(table)
      else if (action?.toLowerCase() === 'enable') unprotected.delete(table)
      else unprotected.add(table)
    }
    if (unprotected.size) return false
  }
  return true
}

function hostedRls() {
  const sql = "select exists (select 1 from pg_catalog.pg_class c join pg_catalog.pg_namespace n on n.oid = c.relnamespace where n.nspname = 'public' and c.relkind in ('r', 'p') and not c.relrowsecurity) as open_tables"
  try {
    const result = JSON.parse(execFileSync('supabase',
      ['db', 'query', '--remote', '--read-only', '--agent', 'no', '--output-format', 'json', sql], quiet))
    if (typeof result[0]?.open_tables !== 'boolean') throw Error()
    if (result[0].open_tables) blocked.add('ERR_GUARD_RLS')
  } catch {
    blocked.add('ERR_GUARD_RLS_CHECK')
  }
}

function dependencies(text) {
  const { dependencies, devDependencies, optionalDependencies } = JSON.parse(text || '{}')
  return { ...dependencies, ...devDependencies, ...optionalDependencies }
}

function near(first, second) {
  if (first === second || Math.abs(first.length - second.length) > 1) return false
  const index = [...first].findIndex((letter, i) => letter !== second[i])
  const split = index < 0 ? Math.min(first.length, second.length) : index
  const a = first.slice(split)
  const b = second.slice(split)
  return a.slice(1) === b || a === b.slice(1) || a.slice(1) === b.slice(1) ||
    (a[0] === b[1] && a[1] === b[0] && a.slice(2) === b.slice(2))
}

async function packageWarnings(current, previous) {
  const names = Object.keys(current).filter((name) => !Object.hasOwn(previous, name))
  const common = ['react', 'react-dom', 'next', 'express', 'eslint', 'typescript', 'lodash', 'zod',
    'tailwindcss', 'stripe', 'resend', '@supabase/ssr', '@supabase/supabase-js', ...Object.keys(previous)]
  await Promise.all(names.map(async (name) => {
    if (typeof current[name] !== 'string' || !/^[~^]?\d/.test(current[name]) ||
        common.some((known) => near(name, known))) warn('ERR_GUARD_PACKAGE')
    try {
      const encoded = encodeURIComponent(name)
      const metadata = await fetch('https://registry.npmjs.org/' + encoded,
        { signal: AbortSignal.timeout(4000) }).then((response) => response.ok ? response.json() : null)
      const downloads = await fetch('https://api.npmjs.org/downloads/point/last-week/' + encoded,
        { signal: AbortSignal.timeout(4000) }).then((response) => response.ok ? response.json() : null)
      const age = Date.now() - Date.parse(metadata?.time?.created)
      if (!Number.isFinite(age) || age < 30 * 86400_000 || !(downloads?.downloads >= 1000)) {
        warn('ERR_GUARD_PACKAGE')
      }
    } catch {
      warn('ERR_GUARD_PACKAGE')
    }
  }))
}

try {
  process.chdir(git('rev-parse', '--show-toplevel').trimEnd())
  const index = new Set(git('ls-files', '-z').split('\0').filter(Boolean))
  const paths = new Set(index)
  if (!staged) {
    for (const file of git('ls-files', '--others', '--exclude-standard', '-z').split('\0').filter(Boolean)) {
      paths.add(file)
    }
  }
  const sql = { index: [], working: [] }
  for (const file of [...paths].sort()) {
    if (basename(file).startsWith('.env') || file.startsWith('.vercel/')) blocked.add('ERR_ENV_TRACKED')
    const variants = []
    if (index.has(file)) variants.push(['index', git('show', ':' + file)])
    if (!staged) variants.push(['working', workingFile(file)])

    for (const [version, text] of variants) {
      if (secret(text)) blocked.add('ERR_GUARD_SECRET')
      if (/\.sql$/i.test(file)) sql[version].push(text)
    }

    const source = variants.at(-1)?.[1] ?? ''
    if (!staged && /(?:^|\/)(?:route|actions?)\.[jt]sx?$/.test(file) &&
        /\.(?:insert|update|upsert|delete|rpc)\s*\(/.test(source) &&
        !/\bauth\.(?:getUser|getClaims)\s*\(/.test(source)) warn('ERR_GUARD_AUTH')
  }

  if (!staged) {
    if (!migrationLint(sql.index) || !migrationLint(sql.working)) blocked.add('ERR_GUARD_RLS')
    if (!mode && !blocked.size) hostedRls()
    for (const file of readdirSync('.').filter((name) => name.startsWith('.env'))) {
      if (publicSecret(workingFile(file))) warn('ERR_GUARD_PUBLIC_ENV')
    }
    if (workingFile('package-lock.json') && !blocked.size) {
      const audit = spawnSync('npm', ['audit', '--audit-level=high'], { ...quiet, timeout: 30_000 })
      if (audit.status !== 0) warn('ERR_GUARD_AUDIT')
      const current = dependencies(workingFile('package.json'))
      let previous = {}
      try { previous = dependencies(git('show', 'HEAD:package.json')) } catch { /* First commit. */ }
      await packageWarnings(current, previous)
    }
  }

  for (const code of blocked) warn(code)
  process.exitCode = blocked.size ? 1 : 0
} catch {
  warn('ERR_GUARD_SCAN')
  process.exitCode = 1
}
