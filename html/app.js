// The page of a vending machine: its products, the stock and how many to buy.
const page = document.getElementById('page')
let labels = {}, view = null, busy = false, counts = {}

const t = (key, ...args) => { let s = labels[key] ?? key; for (const a of args) s = s.replace('%s', () => a); return s }
const money = n => '$' + Number(n || 0).toLocaleString('en-US')
const arr = v => Array.isArray(v) ? v : Object.values(v || {}) // empty Lua tables can arrive as objects
const post = (name, data = {}) => fetch('https://' + GetParentResourceName() + '/' + name, { method: 'POST', body: JSON.stringify(data) }).catch(() => {})

function h(tag, props, ...kids) {
  const el = document.createElement(tag)
  for (const [k, v] of Object.entries(props || {})) {
    if (v === undefined || v === null) continue
    if (k.startsWith('on')) el.addEventListener(k.slice(2), v)
    else if (k.includes('-')) el.setAttribute(k, v)
    else el[k] = v
  }
  el.append(...kids.flat().filter(k => k !== null && k !== undefined && k !== false))
  return el
}

function picture(p) {
  const file = p.image || p.item + '.webp'
  const src = /^https?:/.test(file) ? file : 'https://cfx-nui-rsg-inventory/html/images/' + encodeURI(file)
  return h('img', { src, alt: '', draggable: false, onerror: e => { e.target.style.visibility = 'hidden' } })
}

// At least 1, and never more than the machine has or the player can pay.
const limit = p => Math.max(1, Math.min(p.left, Math.floor(view.money / Math.max(1, p.price))))

function buy(p) {
  if (busy) return
  busy = true
  post('buy', { index: p.index, count: counts[p.index], price: p.price })
  draw()
}

function card(p) {
  const n = counts[p.index] = Math.min(counts[p.index] || 1, limit(p)), out = p.left < 1, poor = view.money < p.price
  const step = (key, text, by, off) => h('button', { textContent: text, title: t(key), 'aria-label': t(key) + ': ' + p.label, 'data-key': key + p.index, disabled: busy || out || off, onclick: () => { counts[p.index] += by; draw() } })
  const does = [p.thirst ? t('ui_thirst', p.thirst) : null, p.hunger ? t('ui_hunger', p.hunger) : null].filter(Boolean).join(' · ')
  return h('section', { className: 'card' + (out ? ' out' : '') }, picture(p), h('h2', { textContent: p.label }), h('div', { className: 'price', textContent: money(p.price) }),
    h('div', { className: 'mut does', textContent: does }),
    h('div', { className: 'slots', 'aria-hidden': 'true' }, Array.from({ length: view.max }, (_, i) => h('i', { className: i < p.left ? 'on' : '' }))),
    h('div', { className: out ? 'warn' : 'mut', textContent: out ? '✕ ' + t('ui_sold_out') : t('ui_left', p.left) }),
    h('div', { className: 'step' }, step('ui_less', '−', -1, n < 2), h('b', { textContent: n }), step('ui_more', '+', 1, n >= limit(p))),
    h('button', { className: 'pri', 'data-key': 'buy' + p.index, disabled: busy || out || poor, textContent: poor && !out ? '✕ ' + t('ui_no_money') : t('ui_buy', money(p.price * n)), onclick: () => buy(p) }))
}

function draw() {
  if (!view) return
  const focused = document.activeElement?.dataset?.key, title = t('kind_' + view.kind)
  page.replaceChildren(h('div', { className: 'box', role: 'dialog', 'aria-label': title },
    h('header', {}, h('h1', { textContent: title }), h('span', { textContent: t('ui_money', money(view.money)) }),
      h('button', { className: 'x', textContent: '×', title: t('ui_close'), 'aria-label': t('ui_close'), 'data-key': 'close', onclick: () => post('close') })),
    view.err ? h('div', { className: 'err', role: 'alert', textContent: '! ' + t(view.err) }) : null,
    h('main', {}, arr(view.items).map(card)), h('footer', { textContent: t('ui_help') })))
  page.hidden = false
  if (focused) page.querySelector('[data-key="' + focused + '"]')?.focus()
}

window.addEventListener('message', ({ data }) => {
  if (data.action === 'page') { labels = data.labels || labels; if (!view) counts = {}; view = data.data; busy = false; draw() }
  else if (data.action === 'idle') { busy = false; draw() }
  else if (data.action === 'close') { view = null; busy = false; page.hidden = true; page.replaceChildren() }
})
window.addEventListener('keydown', e => { if (e.key === 'Escape' && view) post('close') })
