import { mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs'
import { homedir } from 'node:os'
import { join } from 'node:path'
import { randomUUID } from 'node:crypto'

const folder = process.env.TECHNICALLY_HOME || join(homedir(), '.technically')
const names = ['Resume', 'Idea', 'Computer check', 'Setup approval', 'Tools and sign-ins',
  'Project creation', 'Local copy', 'Build and deploy', 'Database check', 'Hand-off']
const stateFile = 'setup-state.json'
const logFile = 'setup-log.json'
const [command, key, value, extra] = process.argv.slice(2)
const now = Date.now()
const step = Number(key)
let error = 'ERR_STATE'

function read(file, fallback) {
  try {
    return JSON.parse(readFileSync(join(folder, file), 'utf8'))
  } catch (error) {
    if (error.code === 'ENOENT') return fallback
    throw error
  }
}

function save(file, data) {
  mkdirSync(folder, { mode: 0o700, recursive: true })
  const target = join(folder, file)
  const temp = target + '.' + randomUUID()
  writeFileSync(temp, data, { mode: 0o600, flag: 'wx' })
  renameSync(temp, target)
}

const json = (data) => JSON.stringify(data, null, 2) + '\n'

try {
  const state = read(stateFile, { details: {}, steps: {} })
  if (!state.details || !state.steps) throw Error()
  switch (command) {
    case 'show':
      process.stdout.write(json(state))
      break
    case 'get':
      if (!key || value !== undefined) throw Error()
      process.stdout.write(json(state.details[key] ?? null))
      break
    case 'set':
      // Only resume metadata is stored here. Credentials and transcripts belong elsewhere.
      if (!['idea', 'later', 'slug', 'repo', 'scope', 'project', 'ref', 'live', 'path', 'visual', 'approved'].includes(key) ||
          !value || extra !== undefined || value.length > 4000) throw Error()
      state.details[key] = value
      save(stateFile, json(state))
      break
    case 'start':
    case 'finish': {
      const time = value === undefined ? now : Date.parse(value)
      if (!/^\d$/.test(key ?? '') || !Number.isFinite(time) || extra !== undefined) throw Error()
      const record = state.steps[step] ?? { started: time }
      if (command === 'finish') {
        if (time < record.started) throw Error()
        record.finished ??= time
      }
      state.steps[step] = record
      save(stateFile, json(state))
      // Rebuild from the canonical state so retries never duplicate timing records.
      save(logFile, json(Object.entries(state.steps)
        .filter(([, timing]) => timing.finished)
        .map(([index, timing]) => ({
          step: Number(index), name: names[index],
          seconds: Math.max(0, Math.round((timing.finished - timing.started) / 1000)),
        }))))
      break
    }
    case 'log':
      process.stdout.write(json(read(logFile, [])))
      break
    case 'progress': {
      error = 'ERR_PROGRESS'
      const first = state.steps[0]?.started ?? now
      const last = state.steps[9]?.finished
      const seconds = Math.max(0, Math.floor(((last ?? now) - first) / 1000))
      const rows = names.map((name, index) => {
        const record = state.steps[index]
        const status = record?.finished ? 'Done' : record?.started ? 'In progress' : 'Waiting'
        return `<li>${name} <strong>${status}</strong></li>`
      }).join('\n')
      const reload = last ? '' : '<meta http-equiv="refresh" content="5">'
      save('progress.html', `<!doctype html><html lang="en"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">${reload}
<title>Technically setup</title>
<style>body{font:1rem system-ui;max-width:35rem;margin:3rem auto;padding:0 1rem;color:#19362f;background:#f1f5ef}li{padding:.55rem;border-bottom:1px solid #b4c7be}strong{float:right}nav a{display:inline-block;margin:0 .7rem .7rem 0;padding:.5rem;color:white;background:#215347;border-radius:.3rem}</style>
<h1>Your app setup</h1><p>Elapsed time: <output id="time">${seconds}s</output></p>
<nav aria-label="Sign in"><a href="https://github.com/login">GitHub</a><a href="https://vercel.com/login">Vercel</a><a href="https://supabase.com/dashboard/sign-in">Supabase</a></nav>
<ol>${rows}</ol>
${last ? '' : `<script>const started=${first};setInterval(()=>document.getElementById('time').textContent=Math.max(0,Math.floor((Date.now()-started)/1000))+'s',1000)</script>`}
</html>`)
      console.log(join(folder, 'progress.html'))
      break
    }
    default:
      error = 'ERR_ARGS'
      throw Error()
  }
} catch {
  console.error(error)
  process.exitCode = 1
}
