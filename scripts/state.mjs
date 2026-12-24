import { mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs'
import { homedir } from 'node:os'
import { join } from 'node:path'
import { randomUUID } from 'node:crypto'

const folder = process.env.TECHNICALLY_HOME || join(homedir(), '.technically')
const names = ['Resume', 'Computer check', 'Setup approval', 'Tools', 'GitHub', 'Vercel',
  'First save point', 'First launch', "You're set up"]
const keys = ['approved', 'login', 'hello', 'path', 'project', 'slug', 'repo', 'scope', 'ref', 'live',
  'idea', 'later', 'phase']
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

function load() {
  const state = read(stateFile, { version: 2, details: {}, steps: {} })
  if (!state.details || !state.steps) throw Error()
  const old = state.version === undefined
  // Files without a version had a 'Where to set up' step 1, so later steps move down by one.
  if (old) for (const field of ['visual', 'now', 'link', 'label']) delete state.details[field]
  const steps = Object.entries(state.steps)
    .filter(([index, timing]) => /^\d$/.test(index) && !(old && index === '1') && Number.isFinite(timing?.started))
    .map(([index, timing]) => [old && index > 1 ? index - 1 : Number(index), timing])
    .filter(([index]) => names[index])
  return { ...state, version: old ? 2 : state.version, steps: Object.fromEntries(steps) }
}

// Derived from the state, so retries never duplicate timing records.
const log = (state) => Object.entries(state.steps)
  .filter(([, timing]) => Number.isFinite(timing.finished))
  .map(([index, timing]) => ({
    step: Number(index), name: names[index],
    seconds: Math.max(0, Math.round((timing.finished - timing.started) / 1000)),
  }))

const json = (data) => JSON.stringify(data, null, 2) + '\n'

try {
  const state = load()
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
      if (!keys.includes(key) || !value || extra !== undefined || value.length > 4000 ||
          (key === 'phase' && !['setup', 'building'].includes(value))) throw Error()
      state.details[key] = value
      save(stateFile, json(state))
      break
    case 'start':
    case 'finish': {
      const time = value === undefined ? now : Date.parse(value)
      if (!/^[0-8]$/.test(key ?? '') || !Number.isFinite(time) || extra !== undefined) throw Error()
      const record = state.steps[step] ?? { started: time }
      if (command === 'finish') {
        if (time < record.started) throw Error()
        record.finished ??= time
      }
      state.steps[step] = record
      save(stateFile, json(state))
      save(logFile, json(log(state)))
      break
    }
    case 'log':
      process.stdout.write(json(log(state)))
      break
    default:
      error = 'ERR_ARGS'
      throw Error()
  }
} catch {
  console.error(error)
  process.exitCode = 1
}
