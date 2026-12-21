// Renders the local setup page from setup-state.json. Every saved value is escaped.
const steps = [
  ['Where to set up', 'Chat or this page'],
  ['Computer check', 'Making sure your Mac is ready'],
  ['Setup approval', 'Your yes before anything installs'],
  ['Tools', 'Git, Node and the GitHub and Vercel tools'],
  ['GitHub', 'Where your code is saved'],
  ['Vercel', 'Where your apps go live'],
  ['First save point', 'Your first commit, saved privately on GitHub'],
  ['First launch', 'Your first page, live on the internet'],
  ["You're set up", 'Your link and what comes next'],
]

const escape = (text) => String(text).replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`)
const safeLink = (url) => {
  try { return new URL(url).protocol === 'https:' ? url : '' } catch { return '' }
}
const clock = (ms) => {
  const s = Math.max(0, Math.floor(ms / 1000))
  return `${Math.floor(s / 60)}:${String(s % 60).padStart(2, '0')}`
}
const icon = {
  done: '<svg class="ic" viewBox="0 0 14 14"><circle cx="7" cy="7" r="7" fill="#5e6ad2"/><path d="M4.2 7.2l1.9 1.9 3.8-4" fill="none" stroke="#fff" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  now: '<svg class="ic" viewBox="0 0 14 14"><circle cx="7" cy="7" r="6" fill="none" stroke="#f2c94c" stroke-width="1.5"/><path d="M7 3.2A3.8 3.8 0 0 1 7 10.8Z" fill="#f2c94c"/></svg>',
  next: '<svg class="ic" viewBox="0 0 14 14"><circle cx="7" cy="7" r="6" fill="none" stroke="#62666d" stroke-width="1.5" stroke-dasharray="2.2 2.2"/></svg>',
}

export function progressPage(state, now) {
  const d = state.details
  const timing = (i) => state.steps[i + 1]
  const done = steps.map((_, i) => Boolean(timing(i)?.finished))
  const current = done.findIndex((x) => !x)
  const first = state.steps[0]?.started ?? timing(0)?.started ?? now
  const last = timing(8)?.finished
  const describe = (i) =>
    (i === 2 && d.approved && `Approved: ${d.approved}`) || (i === 7 && d.hello) || steps[i][1]

  const row = (i, status) => {
    const t = timing(i)
    const time = t?.finished ? clock(t.finished - t.started) : ''
    const live = status === 'now' && t?.started ? ` data-start="${t.started}"` : ''
    const link = status === 'now' && safeLink(d.link)
    const extra = status !== 'now' ? '' : `<div class="sub">
      ${d.now ? `<p>${escape(d.now)}</p>` : '<p class="mut">Your agent is working on this. Keep the chat open.</p>'}
      ${link ? `<a class="btn" href="${escape(link)}" target="_blank" rel="noopener">${escape(d.label || 'Open')} ↗</a>` : ''}
    </div>`
    return `<div class="row ${status}">${icon[status]}<span class="n">${String(i + 1).padStart(2, '0')}</span>
      <span class="ti">${escape(steps[i][0])}</span><span class="ds">${escape(describe(i))}</span>
      <span class="tm"${live}>${time}</span>${extra}</div>`
  }
  const group = (title, items) => items.length
    ? `<div class="grp">${title}<span>${items.length}</span></div>${items.join('')}` : ''

  const rows = steps.map((_, i) => done[i] ? 'done' : i === current ? 'now' : 'next')
  const pick = (status) => rows.flatMap((s, i) => s === status ? [row(i, s)] : [])
  const count = done.filter(Boolean).length
  const hello = safeLink(d.hello)
  const finished = last ? `<div class="live">🎉 You're set up${hello
    ? `. Your first page: <a href="${escape(hello)}" target="_blank" rel="noopener">${escape(hello)}</a>` : ''}
<p class="nx">Next: your first project. Your agent will ask what you want to work on.</p></div>` : ''

  return `<!doctype html><html lang="en"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">${last ? '' : '<meta http-equiv="refresh" content="5">'}
<title>Technically · setup</title>
<style>
*{box-sizing:border-box}
body{margin:0;background:#08090a;color:#f7f8f8;font:13px/1.4 Inter,-apple-system,BlinkMacSystemFont,system-ui,sans-serif;-webkit-font-smoothing:antialiased}
main{max-width:860px;margin:48px auto;border:1px solid #23252a;border-radius:12px;overflow:hidden;background:#08090a}
.mut{color:#8a8f98}.ic{width:14px;height:14px;flex:none}
header{display:flex;align-items:center;gap:10px;padding:14px 18px;border-bottom:1px solid #23252a}
header .sp{flex:1}.slash{color:#62666d}
.bar{width:80px;height:4px;border-radius:2px;background:#23252a;overflow:hidden}
.bar i{display:block;height:100%;background:#5e6ad2}
.grp{display:flex;gap:8px;padding:8px 18px;background:#0f1011;color:#8a8f98;font-size:12px;font-weight:500;border-bottom:1px solid #1a1b1e}
.grp span{color:#62666d}
.row{display:flex;align-items:center;gap:12px;padding:10px 18px;border-bottom:1px solid #16171a}
.n{width:22px;color:#62666d;font-variant-numeric:tabular-nums}
.ti{min-width:140px;font-weight:500}
.ds{flex:1;color:#8a8f98;overflow:hidden;text-overflow:ellipsis;white-space:nowrap}
.tm{color:#62666d;font-variant-numeric:tabular-nums}
.next .ti{color:#8a8f98}.next .ds{color:#62666d}
.now{background:#121318;border-left:2px solid #5e6ad2;padding-left:16px;flex-wrap:wrap}
.now .tm{color:#f2c94c}
.sub{width:100%;padding:6px 0 4px 48px;color:#d0d6e0}
.sub p{margin:0 0 10px}
.btn{display:inline-flex;align-items:center;height:28px;padding:0 12px;border-radius:6px;background:#5e6ad2;color:#fff;font-weight:500;text-decoration:none}
.btn:hover{background:#6e79e0}
.live{padding:14px 18px;border-bottom:1px solid #23252a;font-size:14px}
.live a{color:#9ba3ff}
.nx{margin:6px 0 0;color:#8a8f98;font-size:13px}
footer{padding:12px 18px;color:#62666d;font-size:12px}
@media (max-width:640px){main{margin:0;border-radius:0;border-width:0}.ds{display:none}}
</style></head><body><main>
<header><span>Technically</span><span class="slash">/</span><span class="mut">Setup</span><span class="sp"></span>
<span class="bar"><i style="width:${Math.round((count / steps.length) * 100)}%"></i></span>
<span class="mut">${count} / ${steps.length}</span><span class="slash">·</span><span class="mut" id="elapsed">${clock((last ?? now) - first)}</span></header>
${finished}${group('Done', pick('done'))}${group('In progress', pick('now'))}${group('Up next', pick('next'))}
<footer>Decisions happen in your chat. This page updates on its own.</footer>
</main>
${last ? '' : `<script>
const clock=(ms)=>{const s=Math.max(0,Math.floor(ms/1000));return Math.floor(s/60)+':'+String(s%60).padStart(2,'0')}
const tick=()=>{document.getElementById('elapsed').textContent=clock(Date.now()-${first})
document.querySelectorAll('[data-start]').forEach((el)=>{el.textContent=clock(Date.now()-Number(el.dataset.start))})}
tick();setInterval(tick,1000)
</script>`}
</body></html>
`
}
