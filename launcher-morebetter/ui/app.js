// LARP More Better Launcher: interface no estilo do launcher do VODKA (marcação e CSS do VODKA, GPL-3.0-or-later).
// Fala só com MoreBetterLauncher.ps1 em 127.0.0.1. Nada é gravado até "Salvar".
'use strict'

const icons = {
  play: '<svg viewBox="0 0 16 16" fill="currentColor" aria-hidden="true"><path d="M4.2 2.8a.6.6 0 0 1 .9-.52l8.1 4.8a.6.6 0 0 1 0 1.04l-8.1 4.8a.6.6 0 0 1-.9-.52V2.8Z"/></svg>',
  settings: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" aria-hidden="true"><path d="M2.5 4.2h11M2.5 8h11M2.5 11.8h11"/><circle cx="5.5" cy="4.2" r="1.5" fill="var(--bg-elevated)"/><circle cx="10.5" cy="8" r="1.5" fill="var(--bg-elevated)"/><circle cx="6.8" cy="11.8" r="1.5" fill="var(--bg-elevated)"/></svg>',
  folder: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 4.2A1.2 1.2 0 0 1 3.2 3h3l1.3 1.5h5.3A1.2 1.2 0 0 1 14 5.7v6.1a1.2 1.2 0 0 1-1.2 1.2H3.2A1.2 1.2 0 0 1 2 11.8V4.2Z"/></svg>',
  mods: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3 5.5h2.2a1.4 1.4 0 1 1 2.6 0H10v2.3a1.4 1.4 0 1 1 0 2.6V13H3V5.5Z"/></svg>',
  setup: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 1.8 13.2 4v3.6c0 3.1-2.2 5.6-5.2 6.6-3-1-5.2-3.5-5.2-6.6V4L8 1.8Z"/><path d="m5.6 8 1.7 1.7 3.2-3.4"/></svg>',
  console: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="2" y="2.5" width="12" height="11" rx="1.8"/><path d="M4.8 6.4 7 8.4l-2.2 2M8.4 10.4h2.8"/></svg>',
  search: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" aria-hidden="true"><circle cx="7.2" cy="7.2" r="4.5"/><path d="m10.8 10.8 2.8 2.8"/></svg>',
  revert: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M4 5.5H10a3.5 3.5 0 1 1 0 7H6.5"/><path d="M6.2 3.2 3.8 5.5l2.4 2.3"/></svg>',
  chevron: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m4.5 6.2 3.5 3.6 3.5-3.6"/></svg>',
  close: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" aria-hidden="true"><path d="m4.2 4.2 7.6 7.6M11.8 4.2l-7.6 7.6"/></svg>',
  check: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m3.5 8.4 3 3 6-6.4"/></svg>',
  trash: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2.5 4.5h11M6 4.5V2.8h4v1.7m2 0-.6 8.5H4.6L4 4.5m2.5 2.5v3.5m3-3.5v3.5"/></svg>',
  refresh: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M13 8a5 5 0 1 1-1.3-3.4L13 6"/><path d="M13 2.8V6H9.8"/></svg>',
  arrowRight: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M3.5 8h9M8.8 4.2 12.5 8l-3.7 3.8"/></svg>',
  winMin: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" aria-hidden="true"><path d="M3.5 8.5h9"/></svg>',
  winMax: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.35" aria-hidden="true"><rect x="3.5" y="3.5" width="9" height="9" rx="1"/></svg>',
  winRestore: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.35" aria-hidden="true"><rect x="3.2" y="5" width="7.8" height="7.8" rx="1"/><path d="M5.5 5V3.8a1 1 0 0 1 1-1h5.8a1 1 0 0 1 1 1v5.8a1 1 0 0 1-1 1H11"/></svg>',
  winClose: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.45" stroke-linecap="round" aria-hidden="true"><path d="m4 4 8 8M12 4l-8 8"/></svg>',
  runtimes: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round" aria-hidden="true"><path d="M8 1.8 13.5 4.8v6.4L8 14.2 2.5 11.2V4.8L8 1.8Z"/><path d="M2.5 4.8 8 7.8l5.5-3M8 7.8v6.4"/></svg>',
  saves: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linejoin="round" aria-hidden="true"><path d="M2.5 3.5a1 1 0 0 1 1-1h7.3l2.7 2.7v7.3a1 1 0 0 1-1 1h-9a1 1 0 0 1-1-1v-9Z"/><path d="M5 2.5v3h5v-3M5 13.5v-4h6v4"/></svg>',
  shieldCheck: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 1.8 13.2 4v3.6c0 3.1-2.2 5.6-5.2 6.6-3-1-5.2-3.5-5.2-6.6V4L8 1.8Z"/><path d="m5.6 8 1.7 1.7 3.2-3.4"/></svg>',
  external: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M9 3h4v4M13 3 7.5 8.5M11.5 9.5v3a1 1 0 0 1-1 1h-7a1 1 0 0 1-1-1v-7a1 1 0 0 1 1-1h3"/></svg>',
  history: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2.5 8a5.5 5.5 0 1 0 1.6-3.9"/><path d="M2.5 2.5v2.2h2.2M8 5v3.2l2 1.3"/></svg>',
  download: '<svg viewBox="0 0 16 16" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 2.5v7.8M5 7.5 8 10.6l3-3.1M3 13h10"/></svg>',
}

const pages = {
  Play: { label: 'Jogar', icon: icons.play },
  Settings: { label: 'Configurações', icon: icons.settings },
  Profiles: { label: 'Perfis', icon: icons.folder },
  History: { label: 'Histórico', icon: icons.history },
  Saves: { label: 'Saves', icon: icons.saves },
  Mods: { label: 'Mods', icon: icons.mods },
  Runtimes: { label: 'Runtimes', icon: icons.runtimes },
  System: { label: 'Sistema', icon: icons.setup },
  Logs: { label: 'Logs', icon: icons.console },
}
const sections = [
  ['graficos', 'Gráficos'], ['tela', 'Tela e FPS'], ['hud', 'HUD e F10'], ['efeitos', 'HDR e efeitos'], ['memoria', 'Memória e VRAM'],
  ['controles', 'Controles'], ['teclas', 'Teclas'], ['audio', 'Áudio'], ['avancado', 'Avançado'],
]
const valueNames = {
  default: 'Padrão', on: 'Ligado', off: 'Desligado', auto: 'Auto', menu: 'Menu do jogo', none: 'Nenhum',
  low: 'Baixo', medium: 'Médio', high: 'Alto', ultra: 'Ultra', full: 'Completo', native: 'Nativo', unlimited: 'Sem limite',
  quality: 'Qualidade', balanced: 'Equilibrado', performance: 'Desempenho', 'ultra performance': 'Ultra desempenho',
  'ultra quality': 'Ultra qualidade', '1 level down': '1 nível abaixo', '2 levels down': '2 níveis abaixo', monitor: 'Monitor',
  primary: 'Principal', title: 'Do jogo', intro: 'Só a abertura', once: 'Uma vez', all: 'Todos', fast: 'Rápido', free: 'Livre',
  cap: 'Limitar', smooth: 'Suave', static: 'Fixo', game: 'Do jogo', strong: 'Forte', weak: 'Fraco', vibration: 'Vibração',
  borderless: 'Sem bordas', windowed: 'Janela', fullscreen: 'Tela cheia', 'screen edges': 'Bordas da tela', centered: 'Centralizado',
  dlss: 'DLSS', fsr: 'FSR', xess: 'XeSS', 'dlss-rr': 'DLSS RR', boost: 'Boost', display: 'Da tela', keys: 'Teclado',
  xbox: 'Xbox', playstation: 'PlayStation', stable: 'Estável', experimental: 'Experimental', exact: 'Exato',
}

const state = {
  boot: null, current: {}, pending: {}, defs: new Map(), tab: 'Play',
  section: localStorage.getItem('mb-section') || 'graficos', search: '', changedOnly: false,
  status: {}, logName: '', notice: null,
  perf: null, runtimes: null, verifying: false, update: null, updateChecking: false, updateBusy: false, updateDismissed: '',
  bindings: null, bindPending: {}, saves: null,
}
const isHost = window.MB_HOST === 'webview2'
function hostSend(m) { try { window.chrome.webview.postMessage(m) } catch { } }

const el = id => document.getElementById(id)
const esc = s => String(s ?? '').replace(/[&<>"']/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]))
const vname = v => valueNames[String(v).toLowerCase()] ?? v

async function api(path, body) {
  const r = await fetch(path, { method: 'POST', headers: { 'X-Token': window.MB_TOKEN, 'Content-Type': 'application/json' }, body: JSON.stringify(body ?? {}) })
  if (!r.ok) throw new Error('HTTP ' + r.status)
  return r.json()
}

function effective(id) { return Object.hasOwn(state.pending, id) ? state.pending[id] : (state.current[id] ?? '') }
function isPending(id) { return Object.hasOwn(state.pending, id) }
function setValue(id, value) {
  value = String(value).trim()
  if (value.toLowerCase() === String(state.current[id] ?? '').toLowerCase()) delete state.pending[id]
  else state.pending[id] = value
  updateChrome()
}

// ------------------------------------------------------------------ casca (igual ao VODKA)
function mountShell() {
  el('app').innerHTML = `
  <div class="app-frame" id="app-frame">
    <div class="titlebar" id="titlebar">${isHost ? `
      <div class="win-controls" role="group" aria-label="Controles da janela">
        <button type="button" class="win-btn" data-action="win-min" title="Minimizar">${icons.winMin}</button>
        <button type="button" class="win-btn" id="win-max-btn" data-action="win-max" title="Maximizar">${icons.winMax}</button>
        <button type="button" class="win-btn close" data-action="win-close" title="Fechar">${icons.winClose}</button>
      </div>` : ''}</div>
    <div class="shell">
      <aside class="rail" aria-label="Navegação">
        <div class="wordmark">
          <span class="wordmark-name">LARP</span>
          <span class="wordmark-by">MORE BETTER</span>
        </div>
        <nav class="rail-nav" role="tablist" aria-orientation="vertical">
          ${Object.entries(pages).map(([id, p]) => `
          <button type="button" class="nav-item" id="tab-${id}" role="tab" data-tab="${id}" aria-selected="${id === state.tab}">
            ${p.icon}<span class="nav-label">${p.label}</span>
            <span class="nav-meta">${id === 'Settings' ? '<span class="nav-pill" id="nav-badge-pending" hidden>0</span>' : ''}${id === 'System' ? '<span class="nav-pill" id="nav-badge-system" hidden>0</span>' : ''}</span>
          </button>`).join('')}
        </nav>
        <div class="rail-footer">
          <button type="button" class="rail-update-btn" id="rail-update-btn" popovertarget="update-menu" aria-label="Versão do More Better"></button>
          <div class="action-menu" popover id="update-menu" role="group" aria-label="Atualização do More Better">
            <p>Instalada ${esc(state.boot.version)}</p>
            <button type="button" data-action="review-update" id="menu-update" hidden></button>
            <button type="button" data-action="check-update" id="menu-check">${icons.refresh}Procurar atualizações</button>
            <button type="button" data-tab="Runtimes">${icons.runtimes}Runtimes e versões</button>
            <button type="button" data-action="open-url" data-url="https://github.com/larp-more-better/larp-more-better/releases">${icons.external}Abrir no GitHub</button>
            <p role="status" id="update-result" hidden></p>
          </div>
        </div>
      </aside>
      <div class="workspace">
        <main class="canvas" id="canvas">
          <div class="canvas-inner">
            <header class="page-head">
              <h1 class="page-title" id="topbar-title"></h1>
              <p class="page-meta" id="topbar-meta"></p>
              <div class="facts-bar" id="play-facts" hidden></div>
            </header>
            <div class="update-banner" id="update-banner" role="status" hidden></div>
            <div class="notice" id="notice" role="status" hidden></div>
            <div id="pane" role="tabpanel"></div>
          </div>
        </main>
      </div>
    </div>
    <footer class="actionbar">
      <button type="button" class="foot-status" id="foot-status" data-action="go-changed" hidden>
        <span class="dot warn" id="rail-status-dot"></span><span class="rail-status-text" id="rail-status-text"></span>
      </button>
      <div class="save-group" id="save-group" hidden>
        <button type="button" class="btn sm ghost" data-action="discard">${icons.revert}<span>Descartar</span></button>
        <button type="button" class="btn sm" data-action="save">${icons.check}<span>Salvar alterações</span></button>
      </div>
      <div class="launch-group">
        <button type="button" class="btn ghost" id="play-nokero" data-action="play-kero" data-on="0" title="Desliga o Kerosene.asi (renomeia para .off) e abre o jogo">Jogar sem Kerosene</button>
        <button type="button" class="btn primary btn-launch" id="topbar-launch" data-action="play">${icons.play}<span>Jogar</span></button>
      </div>
    </footer>
    <div class="update-banner" id="update-progress" role="status" hidden></div>
  </div>`
  if (isHost) {
    document.documentElement.classList.add('in-host')
    el('titlebar').addEventListener('mousedown', e => { if (e.button === 0 && !e.target.closest('button')) hostSend('drag') })
    el('titlebar').addEventListener('dblclick', e => { if (!e.target.closest('button')) hostSend('max') })
    for (const w of document.querySelectorAll('.wordmark')) w.addEventListener('mousedown', e => { if (e.button === 0) hostSend('drag') })
    window.chrome?.webview?.addEventListener('message', ev => {
      const b = el('win-max-btn'); if (!b) return
      const max = ev.data === 'maximized'
      b.innerHTML = max ? icons.winRestore : icons.winMax; b.title = max ? 'Restaurar' : 'Maximizar'
    })
  }
  document.addEventListener('click', onClick)
  document.addEventListener('change', onChange)
  document.addEventListener('input', onInput)
}

function updateChrome() {
  const n = Object.keys(state.pending).length
  const fs = el('foot-status'), sg = el('save-group'), b = el('nav-badge-pending')
  if (fs) {
    const run = state.status.gameRunning
    fs.hidden = !n && !run
    el('rail-status-dot').className = 'dot ' + (n ? 'warn' : 'ok live')
    el('rail-status-text').textContent = n ? `${n} ${n === 1 ? 'alteração não salva' : 'alterações não salvas'}` : 'Jogo em execução'
  }
  if (sg) sg.hidden = !n
  if (b) { b.hidden = !n; b.textContent = n }
  const launch = el('topbar-launch')
  if (launch) {
    launch.disabled = !!state.status.gameRunning
    launch.querySelector('span').textContent = state.status.gameRunning ? 'Em execução' : 'Jogar'
  }
  for (const row of document.querySelectorAll('[data-row-key]')) {
    const id = row.dataset.rowKey
    const def = state.defs.get(id)
    row.classList.toggle('is-pending', isPending(id))
    if (def) row.classList.toggle('is-modified', String(effective(id)).toLowerCase() !== String(def.def).toLowerCase())
  }
  for (const s of sections) {
    const c = el('changed-' + s[0])
    if (c) { const k = Object.keys(state.pending).filter(id => state.defs.get(id)?.page === s[0]).length; c.textContent = k || '' }
  }
  const cc = el('changed-count'); if (cc) cc.textContent = Object.keys(state.pending).length || ''
}

function showNotice(text, error = false) {
  state.notice = { text, error }
  const n = el('notice')
  n.hidden = false
  n.className = 'notice' + (error ? ' error' : '')
  n.innerHTML = `<div class="notice-body">${esc(text).replace(/\n/g, '<br>')}</div><button type="button" class="notice-close" data-action="close-notice" aria-label="Fechar">${icons.close}</button>`
}
function hideNotice() { const n = el('notice'); n.hidden = true; state.notice = null }

// ------------------------------------------------------------------ controles
function choiceList(def) {
  const cur = effective(def.id)
  const items = [...def.items]
  if (cur && !items.some(i => i.toLowerCase() === String(cur).toLowerCase())) items.push(cur)
  return items
}
function renderControl(def) {
  const cur = String(effective(def.id))
  const items = choiceList(def)
  const lower = def.items.map(i => i.toLowerCase()).sort().join(',')
  if (!def.open && lower === 'off,on') {
    return { cell: 'setting-control-cell', html: `<span class="switch"><input type="checkbox" role="switch" data-switch="${esc(def.id)}"${cur === 'on' ? ' checked' : ''}><span class="switch-track" aria-hidden="true"></span></span>` }
  }
  const short = items.reduce((a, i) => a + vname(i).length, 0)
  if (!def.open && items.length <= 4 && short <= 34) {
    return {
      cell: 'setting-control-cell',
      html: `<div class="segmented" role="radiogroup">${items.map(i => `<button type="button" class="seg-btn" role="radio" data-seg="${esc(def.id)}" data-value="${esc(i)}" aria-checked="${i.toLowerCase() === cur.toLowerCase()}">${esc(vname(i))}</button>`).join('')}</div>`,
    }
  }
  if (def.open) {
    const listId = 'dl-' + def.id.replace(/[^a-z0-9]/gi, '-')
    return {
      cell: 'setting-control-cell wide',
      html: `<div class="open-input"><input class="input" data-open="${esc(def.id)}" value="${esc(cur)}" list="${listId}" spellcheck="false" autocomplete="off">
        <datalist id="${listId}">${items.map(i => `<option value="${esc(i)}">${esc(vname(i))}</option>`).join('')}</datalist></div>`,
    }
  }
  return {
    cell: 'setting-control-cell wide',
    html: `<div class="select-wrap"><select class="select-native" data-select="${esc(def.id)}">
      ${items.map(i => `<option value="${esc(i)}"${i.toLowerCase() === cur.toLowerCase() ? ' selected' : ''}>${esc(vname(i))}</option>`).join('')}
    </select><span class="select-chevron">${icons.chevron}</span></div>`,
  }
}
function renderRow(def) {
  const c = renderControl(def)
  const file = def.src === 'opt' ? 'options.ini' : 'settings.ini · F10'
  const modified = String(effective(def.id)).toLowerCase() !== String(def.def).toLowerCase()
  const tip = `${def.about ? def.about + '\n\n' : ''}Chave: ${def.key}\nArquivo: ${file}\nValores aceitos: ${def.hint}${def.src === 'opt' ? '\nPadrão: ' + def.def : ''}`
  return `<div class="setting-row ${modified ? 'is-modified' : ''} ${isPending(def.id) ? 'is-pending' : ''}" data-row-key="${esc(def.id)}" title="${esc(tip)}">
    <div class="setting-info">
      <div class="setting-label-row"><span class="setting-label">${esc(def.label)}</span><span class="mod-dot" title="Diferente do padrão"></span><span class="pending-tag">não salvo</span></div>
      <p class="setting-desc"><code>${esc(def.key)}</code> <span class="file-tag">${file}</span></p>
    </div>
    <div class="${c.cell}">
      <button type="button" class="btn sm icon-only ghost revert-btn" data-revert="${esc(def.id)}" title="Voltar ao padrão (${esc(vname(def.def))})" aria-label="Voltar ao padrão">${icons.revert}</button>
      ${c.html}
    </div>
  </div>`
}

// ------------------------------------------------------------------ páginas
function setHead(title, meta) {
  el('topbar-title').textContent = title
  el('topbar-meta').textContent = meta || ''
}
function renderFacts() {
  const bar = el('play-facts')
  if (state.tab !== 'Play') { bar.hidden = true; return }
  const s = state.status
  const cons = effective('special:console') === 's' ? 'Series S' : 'Series X'
  const facts = [
    [s.gameRunning ? 'ok' : 'hollow', s.gameRunning ? 'Jogo aberto' : 'Jogo fechado'],
    [s.origLauncherOpen ? 'warn' : 'ok', s.origLauncherOpen ? 'Launcher original aberto' : 'Launcher original fechado'],
    ['ok', 'Console: ' + cons],
    [effective('opt:mfg_unlocker') === 'off' ? 'warn' : 'ok', 'MFG Unlocker: ' + vname(effective('opt:mfg_unlocker'))],
    ['hollow', s.lastPlay ? 'Última partida ' + s.lastPlay : 'Sem partida registrada'],
  ]
  bar.hidden = false
  bar.innerHTML = facts.map(([d, t]) => `<span class="fact-item"><span class="dot ${d}"></span><span>${esc(t)}</span></span>`).join('')
}

function quickItem(label, hint, control) {
  return `<div class="quick-item"><div class="quick-copy"><span class="quick-label">${esc(label)}</span>${hint ? `<small class="quick-hint">${esc(hint)}</small>` : ''}</div><div class="quick-pair">${control}</div></div>`
}
function quickDef(id) {
  const def = state.defs.get(id)
  if (!def) return ''
  const c = renderControl(def)
  return `<div class="quick-item" data-row-key="${esc(id)}" title="${esc(def.key + ' · ' + (def.src === 'opt' ? 'options.ini' : 'settings.ini'))}">
    <div class="quick-copy"><span class="quick-label">${esc(def.label)}</span><small class="quick-hint">${esc(def.src === 'opt' ? 'options.ini' : 'settings.ini · F10')}</small></div>
    <div class="quick-pair">${c.html}</div></div>`
}
function renderPlay() {
  setHead('Jogar', [state.boot.gpu, 'LARP More Better ' + state.boot.version].filter(Boolean).join(' · '))
  const profileNames = Object.keys(state.boot.profiles)
  const cons = effective('special:console')
  const owned = effective('opt:owned_addons')
  const addonsOn = owned === state.boot.addonIds
  const consoleSeg = `<div class="segmented" role="radiogroup">
      <button type="button" class="seg-btn" role="radio" data-seg="special:console" data-value="s" aria-checked="${cons === 's'}">Series S</button>
      <button type="button" class="seg-btn" role="radio" data-seg="special:console" data-value="x" aria-checked="${cons !== 's'}">Series X</button></div>`
  const addonSwitch = `<span class="switch"><input type="checkbox" role="switch" data-addons="1"${addonsOn ? ' checked' : ''}><span class="switch-track" aria-hidden="true"></span></span>`
  const group = keys => keys.map(k => quickDef(k)).join('')
  return `<div class="play-stack">
    <section class="quick-card">
      <div class="section-head">
        <label class="section-title" for="play-profile">Perfil de configurações</label>
        <button type="button" class="link-btn" data-tab="Profiles">Gerenciar perfis${icons.arrowRight}</button>
      </div>
      <div class="quick-item">
        <small class="quick-copy quick-hint">Escolha as configurações para a próxima vez que jogar. Fica pendente até você salvar.</small>
        <div class="quick-pair"><div class="select-wrap"><select class="select-native" id="play-profile" data-apply-profile="1">
          <option value="">Atual (arquivos)</option>
          ${profileNames.length ? `<optgroup label="Meus perfis">${profileNames.map(n => `<option value="p:${esc(n)}">${esc(n)}</option>`).join('')}</optgroup>` : ''}
          <optgroup label="Presets do More Better">${state.boot.presets.map(p => `<option value="b:${esc(p.name)}">${esc(p.name)}</option>`).join('')}</optgroup>
        </select><span class="select-chevron">${icons.chevron}</span></div></div>
      </div>
    </section>
    ${renderPerfCard()}
    <section class="quick-card">
      <div class="section-head"><h2 class="section-title">Ao abrir o jogo</h2></div>
      <div class="quick-grid">${quickItem('Este launcher', 'Fechar libera RAM e processador para o jogo (recomendado com 16 GB). O histórico e o FPS da partida aparecem quando você abrir o launcher de novo.', `<div class="segmented" role="radiogroup">${[['close', 'Fechar'], ['minimize', 'Minimizar'], ['keep', 'Manter aberto']].map(([v, n]) => `<button type="button" class="seg-btn" role="radio" data-onplay="${v}" aria-checked="${state.boot.onPlay === v}">${n}</button>`).join('')}</div>`)}</div>
    </section>
    <section class="quick-card">
      <div class="section-head">
        <h2 class="section-title">Console e conteúdo</h2>
      </div>
      <div class="quick-grid">
        ${quickItem('Perfil do console', 'O Series S usa menos memória de vídeo. O Series X mostra mais detalhes.', consoleSeg)}
        <div class="quick-item" data-row-key="opt:owned_addons">${''}<div class="quick-copy"><span class="quick-label">Ultimate Edition e Vice City Pack</span><small class="quick-hint">${addonsOn || owned === 'none' ? 'owned_addons' : 'owned_addons: ' + esc(owned)}</small></div><div class="quick-pair">${addonSwitch}</div></div>
        ${quickDef('opt:movies')}
        ${quickDef('game:language')}
      </div>
    </section>
    <section class="quick-card">
      <div class="section-head">
        <h2 class="section-title">Gráficos</h2>
        <button type="button" class="link-btn" data-jump="graficos"><span>Todas as configurações</span>${icons.arrowRight}</button>
      </div>
      <div class="quick-grid">${group(['game:resolution', 'game:upscaler', 'game:upscaler_mode', 'game:upscaler_sharpening', 'opt:dlss_preset', 'game:texture_detail', 'game:global_illumination_quality'])}</div>
    </section>
    <section class="quick-card">
      <div class="section-head">
        <h2 class="section-title">Geração de quadros e FPS</h2>
        <button type="button" class="link-btn" data-jump="tela"><span>Tela e FPS</span>${icons.arrowRight}</button>
      </div>
      <div class="quick-grid">${group(['game:frame_generation', 'game:frame_generator', 'game:reflex', 'game:frame_rate', 'opt:mfg_unlocker'])}</div>
    </section>
    <section class="quick-card">
      <div class="section-head">
        <h2 class="section-title">Memória</h2>
        <button type="button" class="link-btn" data-jump="memoria"><span>Memória e VRAM</span>${icons.arrowRight}</button>
      </div>
      <div class="quick-grid">${group(['opt:stream_budget', 'opt:card_budget', 'opt:kept_textures'])}</div>
    </section>
  </div>`
}

function settingsDefs(sectionId) {
  const q = state.search.trim().toLowerCase()
  return state.boot.catalog.filter(d => {
    if (q) {
      if (d.page === 'jogar' && !state.boot.quick.includes(d.id)) return false
      if (!(d.label + ' ' + d.key + ' ' + d.about).toLowerCase().includes(q)) return false
    } else {
      const page = state.boot.quick.includes(d.id) ? quickHome(d) : d.page
      if (page !== sectionId) return false
    }
    if (state.changedOnly && !isPending(d.id) && String(effective(d.id)).toLowerCase() === String(d.def).toLowerCase()) return false
    return true
  })
}
// As opções da tela Jogar também aparecem na sua seção em Configurações.
function quickHome(d) {
  const k = d.key
  if (['frame_generation', 'frame_generator', 'reflex', 'frame_rate'].includes(k)) return 'tela'
  if (['stream_budget', 'card_budget', 'kept_textures'].includes(k)) return 'memoria'
  if (k === 'language') return 'hud'
  if (k === 'movies') return 'avancado'
  return 'graficos'
}
function renderSettings() {
  setHead('Configurações', 'Opções do jogo (settings.ini, as mesmas do F10) e do More Better (options.ini). Passe o mouse para ver a chave e os valores aceitos.')
  return `<div class="settings-shell">
    <div class="settings-tools">
      <div class="search-wrap">
        <span class="search-icon">${icons.search}</span>
        <input type="text" class="input" id="setting-search" value="${esc(state.search)}" placeholder="Buscar configurações…" autocomplete="off" spellcheck="false">
        <button type="button" class="search-clear" data-action="clear-search" aria-label="Limpar busca">${icons.close}</button>
      </div>
      <button type="button" class="btn sm" data-action="changed-filter" aria-pressed="${state.changedOnly}">Alteradas <b id="changed-count"></b></button>
      <button type="button" class="btn sm ghost" data-action="reset-section" title="Voltar a seção ao padrão">${icons.revert}<span>Restaurar seção</span></button>
      <button type="button" class="btn sm ghost" data-action="open" data-what="bindings">${icons.settings}<span>Teclas (bindings.ini)</span></button>
    </div>
    <div class="settings-layout">
      <div class="settings-sections" role="tablist" aria-orientation="vertical">
        ${sections.map(([id, label]) => `<button type="button" role="tab" data-settings-tab="${id}" aria-selected="${!state.search && id === state.section}"><span>${label}</span><b id="changed-${id}"></b></button>`).join('')}
      </div>
      <div class="settings-content" id="settings-content">${renderSettingsContent()}</div>
    </div>
  </div>`
}
function renderSettingsContent() {
  if (!state.search && state.section === 'teclas') return renderBindings()
  const defs = settingsDefs(state.section)
  if (!defs.length) return `<div class="settings-group"><p class="setting-desc">${state.search ? 'Nada encontrado.' : 'Nenhuma opção alterada nesta seção.'}</p></div>`
  const groups = [
    ['Jogo (settings.ini · F10)', defs.filter(d => d.src === 'game' && d.section === 'picture')],
    ['Jogo: opções não testadas no PC', defs.filter(d => d.src === 'game' && d.section === 'untested')],
    ['Jogo: camada (lidas ao iniciar)', defs.filter(d => d.src === 'game' && d.section === 'layer')],
    ['More Better (options.ini)', defs.filter(d => d.src === 'opt')],
  ]
  const title = state.search ? `Resultados para “${state.search}”` : sections.find(s => s[0] === state.section)[1]
  return `<div class="settings-group"><h2>${esc(title)}</h2>
    ${groups.filter(g => g[1].length).map(([label, list]) => `<div class="adv-section">
      <h3 class="adv-section-title">${esc(label)}</h3>
      ${label.includes('não testadas') ? '<div class="experimental-warning" role="note"><strong>Configurações não testadas</strong> Não testadas no PC. Podem causar erros de imagem.</div>' : ''}
      <div class="flat-rows">${list.map(renderRow).join('')}</div></div>`).join('')}
    ${!state.search && state.section === 'hud' ? renderHudExtra() : ''}
  </div>`
}

function renderProfiles() {
  setHead('Perfis', 'Salve o estado atual com um nome e volte a ele depois. Aplicar deixa as mudanças pendentes: confira e clique em Salvar.')
  const prof = state.boot.profiles
  return `<div class="play-stack">
    <section class="quick-card">
      <div class="section-head"><h2 class="section-title">Meus perfis</h2></div>
      <div class="quick-item">
        <div class="quick-copy"><span class="quick-label">Salvar o estado atual</span><small class="quick-hint">Guarda todas as opções diferentes do padrão, incluindo as não salvas.</small></div>
        <div class="quick-pair profile-new"><input class="input" id="profile-name" placeholder="Nome do perfil" spellcheck="false"><button type="button" class="btn sm" data-action="profile-save">${icons.download}<span>Salvar perfil</span></button></div>
      </div>
      <div class="flat-rows">
        ${Object.keys(prof).length ? Object.entries(prof).map(([n, v]) => `<div class="setting-row">
          <div class="setting-info"><span class="setting-label">${esc(n)}</span><p class="setting-desc">${Object.keys(v).length} valores · console ${v['special:console'] === 's' ? 'Series S' : 'Series X'}</p></div>
          <div class="setting-control-cell"><button type="button" class="btn sm" data-action="profile-apply" data-name="${esc(n)}">Aplicar</button>
          <button type="button" class="btn sm ghost icon-only" data-action="profile-delete" data-name="${esc(n)}" title="Excluir">${icons.trash}</button></div>
        </div>`).join('') : '<p class="setting-desc">Nenhum perfil ainda.</p>'}
      </div>
    </section>
    <section class="quick-card">
      <div class="section-head"><h2 class="section-title">Presets do More Better</h2></div>
      <p class="setting-desc">Os presets da própria build (bin\\presets\\launcher). Aplicar volta as outras opções ao padrão, como o More Better faz, mantendo idioma, monitor e add-ons.</p>
      <div class="flat-rows">
        ${state.boot.presets.map(p => `<div class="setting-row">
          <div class="setting-info"><span class="setting-label">${esc(p.name)}</span><p class="setting-desc">${esc(p.desc)}</p></div>
          <div class="setting-control-cell"><button type="button" class="btn sm" data-action="preset-apply" data-name="${esc(p.name)}">Aplicar</button></div>
        </div>`).join('')}
      </div>
    </section>
    <section class="quick-card">
      <div class="section-head"><h2 class="section-title">Backups</h2>
        <button type="button" class="link-btn" data-action="open" data-what="backups"><span>Abrir pasta</span>${icons.arrowRight}</button></div>
      <p class="setting-desc">Cada vez que você salva, o launcher copia options.ini, launcher.ini e settings.ini antes. Restaurar faz um backup novo antes.</p>
      <div class="flat-rows">
        ${state.boot.backups.length ? state.boot.backups.map(b => `<div class="setting-row">
          <div class="setting-info"><span class="setting-label">${esc(b.replace(/^launcher-mb-/, ''))}</span></div>
          <div class="setting-control-cell"><button type="button" class="btn sm" data-action="restore" data-name="${esc(b)}">${icons.revert}<span>Restaurar</span></button></div>
        </div>`).join('') : '<p class="setting-desc">Nenhum backup deste launcher ainda.</p>'}
      </div>
    </section>
  </div>`
}

function renderMods() {
  setHead('Mods', 'Arquivos nas pastas de mods do More Better. Feche o jogo antes de adicionar ou remover. Use só mods confiáveis.')
  setTimeout(async () => {
    const r = await api('/api/mods')
    const box = el('mods-body'); if (!box) return
    const ker = await api('/api/kerosene')
    const isMod = n => /\.(asi|dll)(\.off)?$/i.test(n)
    box.innerHTML = `<section class="quick-card"><div class="section-head"><h2 class="section-title">Instalar e controlar</h2>
        <button type="button" class="btn sm primary" data-action="mod-install">${icons.download}<span>Instalar mod…</span></button></div>
      <div class="quick-grid">${quickItem('Kerosene', ker.present ? 'mods\\Kerosene.asi · desligar renomeia para .off' : 'Não encontrado em mods\\', ker.present ? `<span class="switch"><input type="checkbox" role="switch" data-mod-toggle="Kerosene.asi"${ker.on ? ' checked' : ''}><span class="switch-track" aria-hidden="true"></span></span>` : '')}</div>
      <p class="setting-desc">Instalar copia os arquivos (ou o conteúdo de um .zip) para mods\\; o que for substituído vai para optimization\\backups. Os .asi e .dll podem ser ligados e desligados abaixo.</p></section>` + r.folders.map(f => `<section class="quick-card">
      <div class="section-head"><h2 class="section-title">${esc(f.folder)}\\</h2>
        <button type="button" class="link-btn" data-action="open" data-what="${esc(f.folder)}"><span>Abrir pasta</span>${icons.arrowRight}</button></div>
      <div class="flat-rows">${f.items.length ? f.items.map(i => `<div class="setting-row">
        <div class="setting-info"><span class="setting-label">${esc(i.name.replace(/\.off$/, ''))}</span><p class="setting-desc">${i.dir ? 'Pasta' : esc(i.size)} · ${esc(i.date)}${/\.off$/.test(i.name) ? ' · desligado' : ''}</p></div>
        ${f.folder === 'mods' && isMod(i.name) ? `<div class="setting-control-cell"><span class="switch"><input type="checkbox" role="switch" data-mod-toggle="${esc(i.name.replace(/\.off$/, ''))}"${/\.off$/.test(i.name) ? '' : ' checked'}><span class="switch-track" aria-hidden="true"></span></span></div>` : ''}</div>`).join('') : `<p class="setting-desc">${f.exists ? 'Vazia.' : 'A pasta não existe.'}</p>`}</div>
    </section>`).join('')
  })
  return '<div class="play-stack" id="mods-body"><p class="setting-desc">Carregando…</p></div>'
}

function renderCrashes(c) {
  if (!c) return '<section class="quick-card"><p class="setting-desc">Lendo os registros do Windows…</p></section>'
  const rows = c.crashes.slice(0, 12).map(x => `<div class="setting-row"><div class="setting-info"><div class="setting-label-row"><span class="dot ${x.game ? 'danger' : 'hollow'}"></span><span class="setting-label">${esc(x.time)}</span><span class="file-tag">${esc(x.code)}</span></div>
    <p class="setting-desc">${esc(x.name || 'código desconhecido')}${x.arg1 ? ' · ' + esc(x.arg1) : ''}${x.dump ? ' · ' + esc(x.dump) : ''}</p></div>
    <div class="setting-control-cell wide"><span class="check-value ${x.game ? 'danger' : ''}">${x.game ? 'Jogo aberto' + (x.mfg === 'on' ? ' · MFG Unlocker ligado' : '') : 'Sem registro do jogo'}</span></div></div>`).join('')
  return `<section class="quick-card"><div class="section-head"><h2 class="section-title">Telas pretas e reinícios</h2>
      <span class="setting-desc">${c.total} nos últimos 30 dias · ${c.last7} nos últimos 7</span></div>
    ${c.testActive ? '<div class="experimental-warning" role="note"><strong>Teste de estabilidade em andamento</strong> A geração de quadros e o MFG Unlocker estão desligados só para esta partida. Quando o jogo fechar, o launcher volta ao normal sozinho.</div>' : ''}
    ${rows ? `<div class="flat-rows">${rows}</div>` : '<p class="setting-desc">Nenhuma queda registrada pelo Windows. </p>'}
    <p class="setting-desc">"Jogo aberto" quer dizer que havia uma partida até 15 minutos antes do reinício. Quedas antigas podem aparecer como "sem registro" porque o jogo só guarda as duas últimas partidas.</p>
    <div class="setting-row"><div class="setting-info"><span class="setting-label">Teste de estabilidade</span><p class="setting-desc">Abre o jogo uma vez sem geração de quadros e sem MFG Unlocker, pelo env.ini (com backup). O seu perfil e o settings.ini não mudam. Jogue uns 30 minutos: se não cair, a geração é a suspeita principal. O FPS na tela vai ser bem menor durante o teste.</p></div>
      <div class="setting-control-cell"><button type="button" class="btn sm primary" data-action="stability-test">${icons.play}<span>Abrir o teste</span></button></div></div>
  </section>`
}
function renderSystem() {
  setHead('Sistema', 'O que costuma causar travadas, FPS baixo e telas pretas, mais as ferramentas do launcher.')
  setTimeout(async () => {
    api('/api/crashes').then(c => { state.crashes = c; const x = el('crash-card'); if (x) x.innerHTML = renderCrashes(c) })
    const r = await api('/api/pc')
    const box = el('system-body'); if (!box) return
    const groups = [...new Set(r.checks.map(c => c.group))]
    box.innerHTML = groups.map(g => `<section class="quick-card"><div class="section-head"><h2 class="section-title">${esc(g)}</h2></div>
      <div class="flat-rows">${r.checks.filter(c => c.group === g).map(c => `<div class="setting-row">
        <div class="setting-info"><div class="setting-label-row"><span class="dot ${c.state === 'info' ? 'hollow' : c.state}"></span><span class="setting-label">${esc(c.name)}</span></div></div>
        <div class="setting-control-cell wide"><span class="check-value ${esc(c.state)}">${esc(c.value)}</span></div></div>`).join('')}</div></section>`).join('')
    const bad = r.checks.filter(c => c.state === 'warn' || c.state === 'danger').length
    const b = el('nav-badge-system'); if (b) { b.hidden = !bad; b.textContent = bad }
  })
  return `<div class="play-stack"><div id="crash-card">${renderCrashes(state.crashes)}</div>
    <section class="quick-card"><div class="section-head"><h2 class="section-title">Ferramentas</h2></div><div class="flat-rows">
      <div class="setting-row"><div class="setting-info"><span class="setting-label">Relatório para suporte</span><p class="setting-desc">Um .zip com os logs, a configuração, o resumo do PC, as quedas e o histórico. Sem saves; o seu nome de usuário vira %USERNAME%. Fica em optimization\relatorios.</p></div>
        <div class="setting-control-cell"><button type="button" class="btn sm" data-action="report">${icons.download}<span>Gerar relatório</span></button></div></div>
      <div class="setting-row"><div class="setting-info"><span class="setting-label">Atalho na área de trabalho</span><p class="setting-desc">Cria "LARP More Better" na área de trabalho, apontando para este launcher.</p></div>
        <div class="setting-control-cell"><button type="button" class="btn sm" data-action="shortcut">${icons.external}<span>Criar atalho</span></button></div></div>
    </div></section>
    <div class="play-stack" id="system-body"><p class="setting-desc">Verificando…</p></div></div>`
}

function renderLogs() {
  setHead('Logs', 'Últimas linhas dos logs do More Better. Útil para ver erros, engasgos e a geração de quadros.')
  setTimeout(async () => {
    const r = await api('/api/logs')
    const sel = el('log-pick'); if (!sel) return
    if (!state.logName) state.logName = r.names.includes('play.log') ? 'play.log' : (r.names[0] || '')
    sel.innerHTML = r.names.map(n => `<option${n === state.logName ? ' selected' : ''}>${esc(n)}</option>`).join('')
    loadLog()
  })
  return `<section class="quick-card log-card">
    <div class="section-head log-head">
      <div class="select-wrap"><select class="select-native" id="log-pick" data-log="1"></select><span class="select-chevron">${icons.chevron}</span></div>
      <div class="search-wrap log-search"><span class="search-icon">${icons.search}</span><input type="text" class="input" id="log-filter" value="${esc(state.logFilter || '')}" placeholder="Filtrar linhas…" spellcheck="false"></div>
      <div class="segmented" role="radiogroup">${[['all', 'Tudo'], ['err', 'Erros'], ['warn', 'Avisos'], ['hitch', 'Engasgos'], ['fps', 'FPS']].map(([k, l]) => `<button type="button" class="seg-btn" role="radio" data-log-level="${k}" aria-checked="${(state.logLevel || 'all') === k}">${l}</button>`).join('')}</div>
      <button type="button" class="btn sm" data-action="log-refresh">${icons.refresh}<span>Atualizar</span></button>
      <button type="button" class="btn sm ghost" data-action="log-copy">Copiar</button>
      <label class="log-auto"><span class="switch"><input type="checkbox" role="switch" id="log-auto"${state.logAuto ? ' checked' : ''}><span class="switch-track" aria-hidden="true"></span></span>Ao vivo</label>
      <button type="button" class="btn sm ghost" data-action="open" data-what="logs">${icons.folder}<span>Abrir pasta</span></button>
    </div>
    <p class="setting-desc" id="log-count"></p>
    <pre class="log-view" id="log-view">Carregando…</pre>
  </section>`
}
async function loadLog() {
  const view = el('log-view'); if (!view || !state.logName) return
  const r = await api('/api/log', { name: state.logName })
  state.logText = r.text || ''
  drawLog(true)
}
function drawLog(stick) {
  const view = el('log-view'); if (!view) return
  const atEnd = view.scrollTop + view.clientHeight >= view.scrollHeight - 30
  const lv = state.logLevel || 'all', q = (state.logFilter || '').toLowerCase()
  const re = { err: /\b(ERROR|error|failed|fatal|panic)\b/, warn: /\b(WARN|warn|warning)\b/, hitch: /hitch|interval exceeded|pso_wait/, fps: / fps\b/ }[lv]
  const lines = state.logText.split('\n').filter(l => (!re || re.test(l)) && (!q || l.toLowerCase().includes(q)))
  view.textContent = lines.length ? lines.join('\n') : '(nenhuma linha)'
  const meta = el('log-count'); if (meta) meta.textContent = `${lines.length} de ${state.logText ? state.logText.split('\n').length : 0} linhas`
  if (stick || atEnd) view.scrollTop = view.scrollHeight
}

function renderPane() {
  for (const b of document.querySelectorAll('.nav-item')) b.setAttribute('aria-selected', String(b.dataset.tab === state.tab))
  const r = { Play: renderPlay, Settings: renderSettings, Profiles: renderProfiles, Saves: renderSaves, History: renderHistory, Mods: renderMods, Runtimes: renderRuntimes, System: renderSystem, Logs: renderLogs }[state.tab] || renderPlay
  el('pane').innerHTML = r()
  renderFacts()
  updateChrome()
}
function refreshSettingsContent() {
  const c = el('settings-content'); if (!c) return
  c.innerHTML = renderSettingsContent()
  for (const b of document.querySelectorAll('[data-settings-tab]')) b.setAttribute('aria-selected', String(!state.search && b.dataset.settingsTab === state.section))
  updateChrome()
}

// ------------------------------------------------------------------ desempenho ao vivo (as mesmas medidas do painel F9 do jogo)
function sparkline(samples) {
  if (!samples?.length) return ''
  const w = 560, h = 64, max = Math.max(30, ...samples.map(s => s.fps)) * 1.1
  const step = samples.length > 1 ? w / (samples.length - 1) : w
  const pts = samples.map((s, i) => `${(i * step).toFixed(1)},${(h - (s.fps / max) * h).toFixed(1)}`).join(' ')
  const y15 = (h - (15 / max) * h).toFixed(1)
  return `<svg class="perf-spark" viewBox="0 0 ${w} ${h}" preserveAspectRatio="none" aria-hidden="true">
    <line x1="0" x2="${w}" y1="${y15}" y2="${y15}" class="perf-goal"/>
    <polyline points="${pts}" class="perf-line"/></svg>`
}
function renderPerfCard() {
  const p = state.perf
  const head = `<div class="section-head"><h2 class="section-title">Desempenho</h2>
    <span class="live-chip"><span class="dot ${p?.running ? 'ok live' : 'hollow'}"></span><span class="live-chip-label">${p?.running ? 'Ao vivo · ' + esc(p.updated) : p?.total ? 'Última partida · ' + esc(p.started) : 'Sem partida registrada'}</span></span></div>`
  if (!p || !p.total) return `<section class="quick-card" id="perf-card">${head}<p class="setting-desc">Quando o jogo estiver aberto, o FPS, o tempo de quadro e as chamadas de desenho aparecem aqui, lidos do log do próprio More Better (logs\\play.log.err). No jogo, F9 mostra o painel de desempenho e F10 abre o menu.</p></section>`
  const l = p.latest || {}
  const chip = (label, value, cls = '') => `<div class="perf-stat ${cls}"><span class="perf-value">${value}</span><span class="perf-label">${label}</span></div>`
  const fpsCls = l.fps >= 15 ? 'ok' : 'warn'
  return `<section class="quick-card" id="perf-card">${head}
    <div class="perf-stats">
      ${chip(p.running ? 'FPS real agora' : 'FPS real no fim', l.fps != null ? l.fps.toFixed(1) : '–', fpsCls)}
      ${chip('Tempo de quadro', l.ms != null ? l.ms.toFixed(1) + ' ms' : '–')}
      ${chip('Draws por quadro', l.draws != null ? l.draws.toLocaleString('pt-BR') : '–')}
      ${chip('Média jogando', p.avg != null ? p.avg.toFixed(1) : '–', p.avg >= 15 ? 'ok' : p.avg ? 'warn' : '')}
      ${chip('5% piores', p.low != null ? p.low.toFixed(1) : '–')}
      ${chip('Geração', p.fg ? esc(p.fg) : '–')}
    </div>
    ${sparkline(p.samples)}
    <div class="perf-buckets">${p.buckets.map(b => `<div class="perf-bucket"><span class="perf-bucket-name">${esc(b.name)}</span><small>${esc(b.range)} draws · ${b.count} amostras</small><b class="${b.fps == null ? '' : b.fps >= 15 ? 'ok' : 'warn'}">${b.fps == null ? '–' : b.fps.toFixed(1) + ' fps'}</b></div>`).join('')}</div>
    <p class="setting-desc">Medido: amostras de 5 s que o More Better grava no log (as mesmas do painel F9). A linha tracejada marca 15 fps. O FPS real não conta os quadros gerados.</p>
  </section>`
}
async function refreshPerf() {
  try {
    state.perf = await api('/api/perf')
    const c = el('perf-card'); if (c) c.outerHTML = renderPerfCard()
  } catch { }
}

// ------------------------------------------------------------------ HUD e F10, Teclas
const themeNames = { ember: 'Brasa', obsidian: 'Obsidiana', paper: 'Papel', zinc: 'Zinco', chalk: 'Giz', ink: 'Tinta' }
const panelColorNames = { game: 'Do jogo', black: 'Preto', plum: 'Ameixa', graphite: 'Grafite', navy: 'Azul-marinho', petrol: 'Petróleo', forest: 'Floresta', wine: 'Vinho', violet: 'Violeta', brown: 'Marrom', midnight: 'Meia-noite' }
const panelCornerNames = { game: 'Do jogo', 'top-left': 'Superior esquerdo', 'top-right': 'Superior direito', 'bottom-left': 'Inferior esquerdo', 'bottom-right': 'Inferior direito' }
function lookSelect(key, names) {
  const cur = state.boot.look[key]
  return `<div class="select-wrap"><select class="select-native" data-look="${key}">${Object.entries(names).map(([v, n]) => `<option value="${v}"${v === cur ? ' selected' : ''}>${esc(n)}</option>`).join('')}</select><span class="select-chevron">${icons.chevron}</span></div>`
}
function renderLook() {
  return `<div class="adv-section"><h3 class="adv-section-title">Cores</h3>
    <div class="flat-rows">
      <div class="setting-row"><div class="setting-info"><span class="setting-label">Tema do launcher</span><p class="setting-desc">As mesmas paletas do launcher do VODKA. Muda na hora.</p></div>
        <div class="setting-control-cell wide"><div class="theme-swatches">${Object.entries(themeNames).map(([id, n]) => `<button type="button" class="theme-swatch" data-theme-pick="${id}" aria-pressed="${state.boot.look.theme === id}" title="${n}"><span class="theme-swatch-dot" data-theme="${id}"></span><span>${n}</span></button>`).join('')}</div></div></div>
      <div class="setting-row"><div class="setting-info"><span class="setting-label">Cor do painel de desempenho (F9)</span><p class="setting-desc"><code>LARP_PANEL_COLOR</code> · vale para o jogo aberto por este launcher. "Do jogo" usa o que estiver no F10.</p></div>
        <div class="setting-control-cell wide">${lookSelect('panelColor', panelColorNames)}</div></div>
      <div class="setting-row"><div class="setting-info"><span class="setting-label">Canto do painel de desempenho</span><p class="setting-desc"><code>LARP_PANEL_CORNER</code> · onde ficam o painel pequeno e o médio.</p></div>
        <div class="setting-control-cell wide">${lookSelect('panelCorner', panelCornerNames)}</div></div>
    </div>
    <p class="setting-desc">O More Better não tem opção de cor para o HUD do jogo (radar, mapa, textos). O que dá para mudar é o fundo do painel F9 e o canto dele, e as cores deste launcher.</p>
  </div>`
}
function renderHudExtra() {
  return renderLook() + `<div class="adv-section"><h3 class="adv-section-title">Teclas do jogo</h3>
    <div class="flat-rows">
      <div class="setting-row"><div class="setting-info"><span class="setting-label">F9 · painel de desempenho</span><p class="setting-desc">Alterna entre pequeno, médio, grande e desligado durante o jogo. O tamanho escolhido fica só na partida.</p></div><div class="setting-control-cell"><kbd class="kbd">F9</kbd></div></div>
      <div class="setting-row"><div class="setting-info"><span class="setting-label">F10 · menu sobre o jogo</span><p class="setting-desc">Mostra as mesmas opções desta aba e grava no settings.ini. Quando você muda algo no F10, este launcher atualiza sozinho.</p></div><div class="setting-control-cell"><kbd class="kbd">F10</kbd></div></div>
    </div>
    <div class="experimental-warning" role="note"><strong>Com o jogo aberto</strong> Não troque o modo do DLSS nem a resolução pelo F10 e não use o Reiniciar: isso vaza memória de vídeo e borra as texturas. Mude aqui com o jogo fechado.</div>
  </div>`
}
function renderBindings() {
  const b = state.bindings
  if (!b) { loadBindings(); return '<div class="settings-group"><h2>Teclas</h2><p class="setting-desc">Carregando bindings.ini…</p></div>' }
  const q = state.search.trim().toLowerCase()
  const rows = b.rows.filter(r => !q || (r.key + ' ' + r.value).toLowerCase().includes(q))
  const groups = [...new Set(rows.map(r => r.group))]
  const n = Object.keys(state.bindPending).length
  return `<div class="settings-group"><h2>Teclas</h2>
    <div class="kb-toolbar"><span class="kb-toolbar-hint">Mouse e teclado do jogo (bindings.ini). Várias teclas separadas por vírgula. O jogo lê ao iniciar.</span>
      <span class="kb-toolbar-meta">
        ${n ? `<button type="button" class="btn sm ghost" data-action="bind-discard">${icons.revert}<span>Descartar</span></button><button type="button" class="btn sm primary" data-action="bind-save">${icons.check}<span>Salvar ${n} ${n === 1 ? 'tecla' : 'teclas'}</span></button>` : ''}
        <button type="button" class="btn sm ghost" data-action="open" data-what="bindings">${icons.external}<span>Abrir no Bloco de Notas</span></button>
      </span></div>
    ${groups.map(g => `<div class="adv-section"><h3 class="adv-section-title">${esc(g)}</h3><div class="flat-rows">
      ${rows.filter(r => r.group === g).map(r => {
        const v = Object.hasOwn(state.bindPending, r.key) ? state.bindPending[r.key] : r.value
        return `<div class="setting-row ${Object.hasOwn(state.bindPending, r.key) ? 'is-pending' : ''}"><div class="setting-info"><div class="setting-label-row"><span class="setting-label">${esc(bindName(r.key))}</span><span class="pending-tag">não salvo</span></div><p class="setting-desc"><code>${esc(r.key)}</code></p></div>
          <div class="setting-control-cell wide"><input class="input bind-input" data-bind="${esc(r.key)}" value="${esc(v)}" spellcheck="false" autocomplete="off"></div></div>`
      }).join('')}</div></div>`).join('')}
  </div>`
}
const bindNames = {
  Sensitivity: 'Sensibilidade do mouse', InvertY: 'Inverter eixo Y', NativeAim: 'Mira nativa do mouse', MenuMouse: 'Mouse nos menus',
  MoveUp: 'Andar para frente', MoveDown: 'Andar para trás', MoveLeft: 'Andar para a esquerda', MoveRight: 'Andar para a direita',
  RT: 'Atirar / acelerar (RT)', LT: 'Mirar / frear (LT)', RB: 'RB', LB: 'LB', A: 'A (pular, confirmar)', B: 'B (voltar)', X: 'X', Y: 'Y (entrar no veículo)',
  LS: 'Correr (L3)', RS: 'Agachar / câmera (R3)', View: 'Mapa (View)', Menu: 'Pausa (Menu)', DpadUp: 'Direcional cima', DpadDown: 'Direcional baixo', DpadLeft: 'Direcional esquerda', DpadRight: 'Direcional direita',
  INPUT_RELOAD: 'Recarregar', INPUT_SWITCH_SHOULDER: 'Trocar o ombro da câmera', INPUT_QUICK_THROW_AIM: 'Arremesso rápido', INPUT_DETONATE: 'Detonar',
  INPUT_NEXT_CAMERA: 'Próxima câmera', INPUT_SWITCH_CAMERA: 'Trocar câmera', INPUT_VEH_HANDBRAKE: 'Freio de mão', INPUT_DIVE: 'Mergulhar',
  INPUT_VEH_ACCELERATE: 'Acelerar veículo', INPUT_VEH_BRAKE: 'Frear veículo', INPUT_SELECT_NEXT_WEAPON: 'Próxima arma', INPUT_SELECT_PREV_WEAPON: 'Arma anterior',
}
function bindName(k) { return bindNames[k] || k.replace(/^INPUT_/, '').toLowerCase().replace(/_/g, ' ').replace(/^./, c => c.toUpperCase()) }
async function loadBindings() {
  const r = await api('/api/bindings')
  state.bindings = r
  if (state.tab === 'Settings' && state.section === 'teclas') refreshSettingsContent()
}

// ------------------------------------------------------------------ Runtimes e atualizações
function runtimeStatus(g) {
  const files = g.files
  if (files.every(f => !f.exists)) return g.optional ? ['hollow', 'Não instalado', ''] : ['danger', 'Faltando', 'danger']
  if (files.some(f => f.state === 'changed')) return ['warn', 'Diferente do pacote', 'warn']
  if (files.some(f => !f.exists && !g.optional)) return ['warn', 'Incompleto', 'warn']
  if (files.every(f => !f.exists || f.state === 'verified' || (f.state === 'extra' && g.extra))) return ['ok', files.some(f => f.state === 'verified') ? 'Verificado' : 'Instalado', 'Verified']
  return ['ok', 'Instalado', '']
}
function renderRuntimeRow(g, i) {
  const [dot, label, st] = runtimeStatus(g)
  const ver = [...new Set(g.files.filter(f => f.version).map(f => f.version))].slice(0, 2).join(' · ')
  const bad = g.files.filter(f => f.inPackage && (f.state === 'changed' || !f.exists))
  return `<article class="runtime-row">
    <div class="runtime-info">
      <div class="runtime-title-line"><span class="dot ${dot}"></span><h3 class="runtime-title" id="package-${i}">${esc(g.name)}</h3>${ver ? `<code class="runtime-ver">${esc(ver)}</code>` : ''}</div>
      <p class="runtime-detail">${esc(g.desc)}</p>
      <p class="runtime-files-note">${g.files.map(f => `${esc(f.path.replace(/^bin\//, ''))}${f.exists ? ' · ' + esc(f.size) : ' · não existe'}${f.state === 'changed' ? ' · SHA-256 diferente' : f.state === 'verified' ? ' · ✓' : ''}`).join('<br>')}</p>
    </div>
    <div class="runtime-actions" role="group" aria-labelledby="package-${i}">
      <span class="component-status" data-status="${st}">${state.verifying ? 'Verificando…' : esc(label)}</span>
      ${bad.length ? `<button type="button" class="btn sm primary" data-action="runtime-repair" data-paths="${esc(bad.map(f => f.path).join('|'))}">Reparar</button>` : ''}
      <button type="button" class="btn sm ghost" data-action="open-path" data-path="${esc(state.runtimes.root + '\\' + g.files[0].path.replace(/\//g, '\\').replace(/\\[^\\]+$/, ''))}">${icons.folder}<span>Abrir pasta</span></button>
    </div>
  </article>`
}
function renderRuntimes() {
  setHead('Runtimes', 'Os componentes que o More Better carrega, com a versão de cada um, e as atualizações da build pelo GitHub.')
  if (!state.runtimes) setTimeout(() => refreshRuntimes(false))
  const r = state.runtimes
  const u = state.update
  const cfg = state.boot.updates
  const upd = `<section class="quick-card" id="update-card">
    <div class="section-head"><h2 class="section-title">Atualizações do More Better</h2>
      <button type="button" class="btn sm" data-action="check-update"${state.updateChecking || state.updateBusy ? ' disabled' : ''}>${icons.refresh}<span>${state.updateChecking ? 'Procurando…' : 'Procurar agora'}</span></button></div>
    <div class="quick-grid">
      ${quickItem('Este launcher', state.lupd?.ok ? (state.lupd.newer ? 'Atualização disponível: ' + esc(state.lupd.latest.tag) : 'Em dia com as releases do GitHub') : 'Releases em github.com/Tevinxzz/larp-morebetter-launcher', state.lupd?.newer ? `<button type="button" class="btn sm primary" data-action="install-launcher">${icons.download}<span>Atualizar para ${esc(state.lupd.latest.tag)}</span></button>` : `<span class="check-value ok">v${esc(state.boot.launcherVersion)}</span>`)}
      ${quickItem('Versão instalada', 'BUILD.txt', `<span class="check-value">${esc(state.boot.version)}</span>`)}
      ${quickItem('Última no GitHub', u?.ok ? 'larp-more-better/larp-more-better · ' + esc(u.lastCheck) : u && !u.ok ? esc(u.message) : 'Ainda não verificado', `<span class="check-value ${u?.newer ? 'warn' : 'ok'}">${u?.latest ? esc(u.latest.tag) + (u.newer ? ' · nova' : ' · em dia') : '–'}</span>`)}
      ${quickItem('Procurar ao abrir o launcher', 'Só avisa. Nada é instalado sem você clicar.', `<span class="switch"><input type="checkbox" role="switch" data-upd="autoCheck"${cfg.autoCheck ? ' checked' : ''}><span class="switch-track" aria-hidden="true"></span></span>`)}
      ${quickItem('Canal', 'Experimental inclui versões de teste (pre-release).', `<div class="segmented" role="radiogroup">${['stable', 'experimental'].map(c => `<button type="button" class="seg-btn" role="radio" data-upd-channel="${c}" aria-checked="${cfg.channel === c}">${vname(c)}</button>`).join('')}</div>`)}
    </div>
    ${u?.ok ? `<div class="flat-rows">${u.releases.map(x => `<div class="setting-row">
      <div class="setting-info"><div class="setting-label-row"><span class="setting-label">${esc(x.tag)}</span>${x.prerelease ? '<span class="file-tag">pre-release</span>' : ''}${x.tag === state.boot.version ? '<span class="file-tag">instalada</span>' : ''}</div>
        <p class="setting-desc">${esc(x.date)} · ${(x.zipSize / 1048576).toFixed(0)} MB · ${x.sumsUrl ? 'com SHA-256 oficial' : 'sem SHA-256'}</p></div>
      <div class="setting-control-cell">
        <button type="button" class="btn sm ghost" data-action="release-notes" data-tag="${esc(x.tag)}">Notas</button>
        <button type="button" class="btn sm${x.tag !== state.boot.version && u.latest?.tag === x.tag ? ' primary' : ''}" data-action="install-release" data-tag="${esc(x.tag)}"${state.updateBusy ? ' disabled' : ''}>${icons.download}<span>${x.tag === state.boot.version ? 'Reinstalar' : 'Instalar'}</span></button>
      </div></div>`).join('')}</div>` : ''}
    ${u?.modified?.length ? `<div class="experimental-warning" role="note"><strong>Arquivos mudados à mão</strong> ${u.modified.length} arquivo(s) do pacote estão diferentes do original (${esc(u.modified.slice(0, 4).join(', '))}${u.modified.length > 4 ? '…' : ''}). Uma atualização troca esses arquivos; o backup guarda os seus.</div>` : ''}
    <p class="setting-desc">Antes de instalar: baixa o pacote universal do GitHub, confere o SHA-256 oficial, copia para optimization\\backups os arquivos que vão mudar e só então troca. options.ini, bindings.ini, launcher.ini, game-dir.txt, env.ini e os saves ficam como estão; chaves novas entram no options.ini com o padrão. O MFG Unlocker (bin\\mfg) não faz parte do pacote e fica.</p>
  </section>`
  if (!r) return `<div class="runtimes-stack">${upd}<div class="empty-state">Lendo os runtimes…</div></div>`
  const order = r.groups.map((g, i) => [g, i])
  return `<div id="runtime-section" class="runtimes-stack">
    ${upd}
    <section class="quick-card">
      <div class="card-head"><h2 class="card-title">Runtimes</h2>
        <button type="button" class="btn sm" data-action="verify-runtimes"${state.verifying ? ' disabled' : ''}>${icons.shieldCheck}<span>${state.verifying ? 'Verificando…' : 'Verificar SHA-256 de todos'}</span></button></div>
      ${r.shaderReplace ? `<div class="experimental-warning ok-note" role="note"><strong>bin\\shader-replace: não remova</strong> ${r.shaderReplace} shaders, com shader_replace = ${esc(r.shaderReplaceMode)}. Medido neste PC em 17/12: com shader_replace = auto, 15 fps reais; com off, 7 a 9. Deixe em auto.</div>` : r.shaderBackups?.length ? `<div class="experimental-warning" role="note"><strong>A pasta bin\\shader-replace sumiu</strong> Ela está em optimization\\backups\\${esc(r.shaderBackups[0])}. Sem ela o FPS cai pela metade neste PC.
        <div class="warn-actions"><button type="button" class="btn sm primary" data-action="shader-restore">Trazer de volta</button></div></div>` : ''}
      ${order.map(([g, i]) => renderRuntimeRow(g, i)).join('')}
      <div class="runtimes-dir"><bdi dir="ltr" class="runtimes-dir-text">${esc(r.root)}\\bin</bdi>
        <button type="button" class="btn sm" data-action="open-path" data-path="${esc(r.root + '\\bin')}">${icons.folder}<span>Abrir pasta</span></button></div>
    </section>
  </div>`
}
async function refreshRuntimes(verify) {
  if (verify) { state.verifying = true; if (state.tab === 'Runtimes') renderPaneKeep() }
  try { state.runtimes = await api('/api/runtimes', { verify }) } finally { state.verifying = false }
  if (state.tab === 'Runtimes') renderPaneKeep()
}
function renderPaneKeep() { const c = el('canvas'), y = c.scrollTop; renderPane(); c.scrollTop = y }

async function checkUpdates(manual) {
  state.updateChecking = true; drawUpdateUi()
  if (state.tab === 'Runtimes') renderPaneKeep()
  try {
    state.lupd = await api('/api/launcher-update/check').catch(() => null)
    state.update = await api('/api/update/check')
    if (state.update.ok) state.boot.updates.lastCheck = state.update.lastCheck
    if (manual && state.lupd?.newer) showUpdateResult(`Launcher ${state.lupd.latest.tag} disponível.`)
    else if (manual) showUpdateResult(state.update.ok ? (state.update.newer ? `${state.update.latest.tag} disponível.` : `Você está na versão mais nova (${state.update.installed}).`) : state.update.message, !state.update.ok)
  } catch (e) { if (manual) showUpdateResult('Falha ao procurar: ' + e.message, true) }
  state.updateChecking = false; drawUpdateUi()
  if (state.tab === 'Runtimes') renderPaneKeep()
}
function showUpdateResult(text, error) {
  const r = el('update-result'); if (r) { r.hidden = false; r.textContent = text; r.classList.toggle('error', !!error) }
  if (state.tab !== 'Runtimes') showNotice(text, error)
}
function drawUpdateUi() {
  const u = state.update
  const avail = u?.ok && u.newer ? u.latest : null
  const rail = el('rail-update-btn')
  if (rail) {
    rail.classList.toggle('has-update', !!avail)
    rail.disabled = state.updateBusy
    const label = state.updateBusy ? 'Atualizando…' : state.updateChecking ? 'Procurando…' : avail ? 'Atualizar para ' + avail.tag : 'Atualizações'
    rail.innerHTML = `<bdi dir="ltr" class="rail-update-ver">${esc(state.boot.version)}</bdi><span class="rail-update-label">${esc(label)}</span>${avail ? `<span class="compact-update">${icons.download}<bdi dir="ltr">${esc(avail.tag)}</bdi></span>` : ''}`
    rail.title = `More Better ${state.boot.version} · ${label}`
  }
  const mu = el('menu-update')
  if (mu) { mu.hidden = !avail; if (avail) mu.innerHTML = `${icons.download}Instalar ${esc(avail.tag)}`; mu.dataset.tag = avail?.tag || '' }
  const mc = el('menu-check'); if (mc) mc.disabled = state.updateChecking || state.updateBusy
  const lu = state.lupd?.newer ? state.lupd.latest : null
  const banner = el('update-banner')
  if (banner && lu && state.updateDismissed !== 'L' + lu.tag && !state.updateBusy) {
    banner.hidden = false
    banner.innerHTML = `<div class="update-banner-head">${icons.download}
      <div class="update-banner-copy"><strong>Launcher ${esc(lu.tag)} disponível</strong><small>Você está na v${esc(state.boot.launcherVersion)}. Publicado em ${esc(lu.date)}.</small></div>
      <div class="update-banner-actions"><button type="button" class="btn sm ghost" data-action="dismiss-lupd">Depois</button>
        <button type="button" class="btn sm primary" data-action="install-launcher">Atualizar launcher</button></div></div>`
  } else if (banner) {
    banner.hidden = !avail || state.updateBusy || state.updateDismissed === avail?.tag
    if (!banner.hidden) banner.innerHTML = `<div class="update-banner-head">${icons.download}
      <div class="update-banner-copy"><strong>More Better ${esc(avail.tag)} disponível</strong><small>Publicada em ${esc(avail.date)} no GitHub. Você está na ${esc(state.boot.version)}.</small></div>
      <div class="update-banner-actions"><button type="button" class="btn sm ghost" data-action="dismiss-update">Depois</button>
        <button type="button" class="btn sm primary" data-action="install-release" data-tag="${esc(avail.tag)}">Atualizar</button></div></div>`
  }
}
async function installRelease(tag) {
  const rel = state.update?.releases?.find(r => r.tag === tag)
  if (!rel) return
  if (state.status.gameRunning) { showNotice('Feche o jogo antes de atualizar.', true); return }
  const ok = await confirmDialog(`${tag === state.boot.version ? 'Reinstalar' : 'Instalar'} More Better ${tag}?`,
    `<p>Baixa <b>${esc(rel.zipName)}</b> (${(rel.zipSize / 1048576).toFixed(0)} MB) do GitHub oficial, confere o SHA-256, faz backup em optimization\\backups e troca os arquivos da build.</p>
     <p class="setting-desc">Ficam como estão: options.ini (só ganha chaves novas), bindings.ini, launcher.ini, game-dir.txt, env.ini, saves, cache de shaders e o MFG Unlocker.</p>`, 'Baixar e instalar')
  if (!ok) return
  const r = await api('/api/update/install', { release: rel })
  if (!r.ok) { showNotice(r.message, true); return }
  state.updateBusy = true; drawUpdateUi()
  pollUpdate()
}
async function pollUpdate() {
  const bar = el('update-progress')
  const p = await api('/api/update/progress').catch(() => null)
  if (p && bar) {
    bar.hidden = false
    bar.innerHTML = `<div class="update-banner-head"><div class="update-banner-copy"><strong>${esc(p.message || 'Atualizando…')}</strong></div></div>
      <div class="update-banner-track"><div class="update-banner-fill" style="width:${Math.max(3, p.pct || 0)}%"></div></div>`
  }
  if (p?.done) {
    state.updateBusy = false
    if (bar) bar.hidden = true
    showNotice(p.message + (p.ok ? '\n\nFeche e abra o launcher para carregar as opções da versão nova.' : ''), !p.ok)
    if (p.ok) { state.runtimes = null; checkUpdates(false) } else drawUpdateUi()
    return
  }
  setTimeout(pollUpdate, 700)
}

// ------------------------------------------------------------------ Saves (só leitura + cópia de segurança)
function renderSaveBackups() {
  if (!state.saveBackups) { setTimeout(async () => { state.saveBackups = (await api('/api/save-backups')).items; if (state.tab === 'Saves') renderPaneKeep() }); return '' }
  const b = state.saveBackups
  return `<section class="quick-card"><div class="section-head"><h2 class="section-title">Cópias de segurança</h2><span class="setting-desc">${b.length} em optimization\backups</span></div>
    ${b.length ? `<div class="flat-rows">${b.map(x => `<div class="setting-row"><div class="setting-info"><span class="setting-label">${esc(x.name)}</span><p class="setting-desc">Feita em ${esc(x.made)} · ${x.count} arquivos · save mais novo de ${esc(x.newest || '–')}</p></div>
      <div class="setting-control-cell">${x.restorable ? `<button type="button" class="btn sm" data-action="saves-restore" data-name="${esc(x.name)}">${icons.revert}<span>Restaurar</span></button>` : ''}</div></div>`).join('')}</div>` : '<p class="setting-desc">Nenhuma cópia ainda. Use "Fazer cópia de segurança" abaixo.</p>'}
    <p class="setting-desc">Restaurar troca os saves da pasta do More Better pelos da cópia. Antes, o launcher faz uma cópia nova dos saves atuais e guarda os substituídos em optimization\backups\saves-substituidos-*. Os saves do Vodka não mudam.</p></section>`
}
function renderSaves() {
  setHead('Saves', 'Onde ficam os seus jogos salvos. Esta página só lê; o botão de cópia faz uma cópia extra e não mexe nos originais.')
  if (!state.saves) setTimeout(async () => { state.saves = await api('/api/saves'); if (state.tab === 'Saves') renderPaneKeep() })
  const s = state.saves
  if (!state.editors) setTimeout(async () => { state.editors = (await api('/api/save-editors')).apps; if (state.tab === 'Saves') renderPaneKeep() })
  const eds = state.editors || []
  return `<div class="play-stack">
    <section class="quick-card">
      <div class="section-head"><h2 class="section-title">Editor de save</h2></div>
      <p class="setting-desc">Antes de abrir o editor, o launcher faz uma cópia dos saves em optimization\\backups. Com o jogo fechado. O Save Garage e o GTA VI Save Lab mudam dinheiro, estatísticas e itens; o andamento da história não é editável por eles.</p>
      <div class="flat-rows">${eds.map(e => `<div class="setting-row"><div class="setting-info"><div class="setting-label-row"><span class="dot ${e.installed ? 'ok' : 'hollow'}"></span><span class="setting-label">${esc(e.name)}</span></div><p class="setting-desc">${e.installed ? 'Instalado neste PC' : 'Não instalado'}</p></div>
        <div class="setting-control-cell">${e.installed ? `<button type="button" class="btn sm primary" data-action="save-editor" data-id="${e.id}">${icons.external}<span>Copiar saves e abrir</span></button>` : ''}</div></div>`).join('') || '<p class="setting-desc">Procurando…</p>'}</div>
    </section>
    ${renderSaveBackups()}
    ${s ? s.dirs.map((d, i) => `<section class="quick-card">
      <div class="section-head"><h2 class="section-title">${esc(d.name)}</h2>
        ${i === 0 ? `<button type="button" class="btn sm" data-action="saves-backup">${icons.download}<span>Fazer cópia de segurança</span></button>` : ''}
        ${d.exists ? `<button type="button" class="link-btn" data-action="open-path" data-path="${esc(d.path)}"><span>Abrir pasta</span>${icons.arrowRight}</button>` : ''}</div>
      <div class="facts-bar"><span class="fact-item"><span class="dot ${d.exists ? 'ok' : 'hollow'}"></span>${d.exists ? `${d.count} arquivos · ${esc(d.size)}` : 'Pasta não existe'}</span>${d.newest ? `<span class="fact-item"><span class="dot hollow"></span>Mais novo: ${esc(d.newest)}</span>` : ''}</div>
      <p class="setting-desc"><code>${esc(d.path)}</code></p>
      ${d.files.length ? `<div class="flat-rows">${d.files.map(f => `<div class="setting-row"><div class="setting-info"><span class="setting-label save-file">${esc(f.name)}</span><p class="setting-desc">${esc(f.date)} · ${esc(f.size)}</p></div></div>`).join('')}</div>` : ''}
    </section>`).join('') : '<p class="setting-desc">Lendo…</p>'}
  </div>`
}

// ------------------------------------------------------------------ histórico de partidas (v0.2)
const setNames = { resolution: 'Resolução', upscaler: 'Upscaler', upscaler_mode: 'Modo', frame_generation: 'Geração', frame_generator: 'Gerador', fg_real: 'Geração real', mfg_unlocker: 'MFG Unlocker', global_illumination: 'Iluminação global', texture_quality: 'Texturas', draw_distance: 'Distância' }
function fmtStart(s) { const [d, t] = s.split(' '); const [y, m, dd] = d.split('-'); return `${dd}/${m} ${t}` }
function fpsCls(v) { return v == null ? '' : v >= 15 ? 'ok' : v >= 12 ? 'warn' : 'danger' }
function renderHistory() {
  setHead('Histórico', 'Cada partida aberta neste PC, com o FPS real (sem contar os quadros gerados) por tipo de cena. Marque duas para comparar.')
  if (!state.history) setTimeout(async () => { state.history = (await api('/api/history')).items; if (state.tab === 'History') renderPaneKeep() })
  const h = state.history
  if (!h) return '<div class="empty-state">Lendo os logs…</div>'
  if (!h.length) return '<div class="empty-state">Nenhuma partida ainda. Jogue uma vez e volte aqui.</div>'
  state.cmp = (state.cmp || []).filter(id => h.some(x => x.id === id))
  const sel = state.cmp.map(id => h.find(x => x.id === id))
  const cmp = sel.length === 2 ? renderCompare(sel[1], sel[0]) : ''
  return `<div class="play-stack">${cmp}
    <section class="quick-card"><div class="section-head"><h2 class="section-title">Partidas</h2><span class="setting-desc">${h.length} no histórico · guardado em %LOCALAPPDATA%</span></div>
    <div class="flat-rows">${h.map(x => `<div class="setting-row hist-row">
      <div class="setting-info"><div class="setting-label-row">
        <label class="hist-pick"><input type="checkbox" data-cmp="${esc(x.id)}"${state.cmp.includes(x.id) ? ' checked' : ''}></label>
        <span class="setting-label">${esc(fmtStart(x.start))}</span><span class="file-tag">${x.minutes} min</span>
        ${x.settings.fg_real ? `<span class="file-tag">${esc(x.settings.fg_real)}</span>` : ''}${x.settings.resolution ? `<span class="file-tag">${esc(x.settings.resolution)}</span>` : ''}${x.settings.upscaler ? `<span class="file-tag">${esc(x.settings.upscaler)} ${esc(x.settings.upscaler_mode || '')}</span>` : ''}</div>
        <p class="setting-desc">${x.buckets.filter(b => b.count).map(b => `${esc(b.name)} <b class="check-value ${fpsCls(b.fps)}">${b.fps}</b>`).join(' · ')}${x.hitches ? ` · ${x.hitches} engasgos` : ''}</p>
        <input class="hist-note" data-note="${esc(x.id)}" placeholder="Anotação (ex.: testei texturas altas)" value="${esc(x.note || '')}" maxlength="200"></div>
      <div class="setting-control-cell hist-nums"><span class="hist-big check-value ${fpsCls(x.avg)}">${x.avg}</span><small>média · 5% piores ${x.low}</small></div>
    </div>`).join('')}</div></section></div>`
}
function renderCompare(a, b) {
  const keys = [...new Set([...Object.keys(a.settings), ...Object.keys(b.settings)])]
  const d = (x, y) => { if (x == null || y == null) return ''; const v = Math.round((y - x) * 10) / 10; return `<span class="check-value ${v > 0 ? 'ok' : v < 0 ? 'danger' : ''}">${v > 0 ? '+' : ''}${v}</span>` }
  const row = (n, x, y, delta = '') => `<tr><td>${n}</td><td>${x ?? '–'}</td><td>${y ?? '–'}</td><td>${delta}</td></tr>`
  return `<section class="quick-card"><div class="section-head"><h2 class="section-title">Comparação</h2><button type="button" class="btn sm ghost" data-action="cmp-clear">Limpar</button></div>
    <table class="diff-table cmp-table"><thead><tr><th></th><th>${esc(fmtStart(a.start))}</th><th>${esc(fmtStart(b.start))}</th><th>Diferença</th></tr></thead><tbody>
    ${row('<b>FPS real médio</b>', a.avg, b.avg, d(a.avg, b.avg))}${row('5% piores', a.low, b.low, d(a.low, b.low))}
    ${a.buckets.map((x, i) => row(esc(x.name), x.fps, b.buckets[i].fps, d(x.fps, b.buckets[i].fps))).join('')}
    ${row('Engasgos', a.hitches, b.hitches)}${row('Duração', a.minutes + ' min', b.minutes + ' min')}
    ${keys.map(k => { const x = a.settings[k], y = b.settings[k]; return `<tr${x !== y ? ' class="cmp-diff"' : ''}><td>${esc(setNames[k] || k)}</td><td>${esc(x ?? '–')}</td><td>${esc(y ?? '–')}</td><td>${x !== y ? 'mudou' : ''}</td></tr>` }).join('')}
    </tbody></table>
    <p class="setting-desc">Média por amostra de ~5 s com mais de 500 draws (fora de menus e telas de carregamento). Cenas diferentes mudam o resultado: compare partidas no mesmo lugar do mapa.</p></section>`
}

// ------------------------------------------------------------------ sincronia com o F10
async function pollSync() {
  try {
    const r = await api('/api/sync')
    if (!r.changed) return
    const changed = []
    for (const [id, v] of Object.entries(r.current)) {
      if (String(state.current[id] ?? '') !== String(v)) { changed.push(state.defs.get(id)?.label || id); state.current[id] = v }
    }
    if (!changed.length) return
    for (const id of Object.keys(state.pending)) if (String(state.pending[id]).toLowerCase() === String(state.current[id]).toLowerCase()) delete state.pending[id]
    renderPaneKeep()
    showNotice(`O jogo (F10) gravou o settings.ini às ${r.at}. Já atualizado aqui: ${changed.slice(0, 6).join(', ')}${changed.length > 6 ? ` e mais ${changed.length - 6}` : ''}.`)
  } catch { }
}

// ------------------------------------------------------------------ diálogo de confirmação (como o do VODKA)
function confirmDialog(heading, bodyHtml, action, cancel = 'Cancelar') {
  return new Promise(resolve => {
    const d = document.createElement('dialog')
    d.className = 'save-confirm mb-dialog'
    d.innerHTML = `<h2>${esc(heading)}</h2><div class="mb-dialog-body">${bodyHtml}</div>
      <form method="dialog" class="version-actions">
        ${cancel ? `<button class="btn sm" value="cancel">${esc(cancel)}</button>` : ''}
        <button class="btn sm primary" value="confirm" autofocus>${esc(action)}</button></form>`
    document.body.appendChild(d)
    d.addEventListener('close', () => { resolve(d.returnValue === 'confirm'); d.remove() })
    d.showModal()
  })
}
function diffTable(changes) {
  return `<table class="diff-table"><thead><tr><th>Opção</th><th>Antes</th><th></th><th>Depois</th></tr></thead><tbody>
    ${Object.entries(changes).map(([id, v]) => {
      const d = state.defs.get(id)
      const name = id === 'special:console' ? 'Perfil do console' : id === 'opt:owned_addons' ? 'Ultimate Edition e Vice City Pack' : (d?.label ?? id)
      const key = id === 'special:console' ? 'launcher.ini' : id.split(':')[1]
      return `<tr><td>${esc(name)}<small>${esc(key)}</small></td><td>${esc(state.current[id] ?? '')}</td><td>→</td><td class="after">${esc(v)}</td></tr>`
    }).join('')}</tbody></table>`
}

async function doSave() {
  const changes = { ...state.pending }
  const n = Object.keys(changes).length
  if (!n) return true
  const ok = await confirmDialog(`Gravar ${n} ${n === 1 ? 'alteração' : 'alterações'}?`,
    diffTable(changes) + '<p class="setting-desc">Um backup é feito antes, em optimization\\backups.</p>', 'Gravar')
  if (!ok) return false
  const r = await api('/api/save', { changes })
  if (!r.ok) { showNotice(r.message, true); return false }
  state.current = r.current
  state.pending = {}
  state.boot.backups = r.backups
  showNotice(r.message)
  renderPane()
  return true
}

function applyChanges(changes, label) {
  let n = 0
  for (const [id, v] of Object.entries(changes)) {
    const before = Object.keys(state.pending).length
    setValue(id, v)
    if (isPending(id)) n++
    void before
  }
  renderPane()
  showNotice(`${label}: ${Object.keys(state.pending).length} alteração(ões) pendente(s). Confira em Configurações (filtro “Alteradas”) e clique em Salvar alterações.`)
}

// ------------------------------------------------------------------ eventos
async function onClick(e) {
  const t = e.target.closest('button, [data-tab]')
  if (!t) return
  if (t.dataset.tab) { el('update-menu')?.hidePopover?.(); state.tab = t.dataset.tab; localStorage.setItem('mb-tab', state.tab); hideNotice(); renderPane(); el('canvas').scrollTop = 0; return }
  if (t.dataset.jump) { state.tab = 'Settings'; state.section = t.dataset.jump; state.search = ''; localStorage.setItem('mb-tab', 'Settings'); localStorage.setItem('mb-section', state.section); renderPane(); return }
  if (t.dataset.settingsTab) { state.section = t.dataset.settingsTab; state.search = ''; const s = el('setting-search'); if (s) s.value = ''; localStorage.setItem('mb-section', state.section); refreshSettingsContent(); return }
  if (t.dataset.onplay) {
    state.boot.onPlay = t.dataset.onplay
    for (const b of document.querySelectorAll('[data-onplay]')) b.setAttribute('aria-checked', String(b === t))
    await api('/api/on-play', { mode: t.dataset.onplay }); return
  }
  if (t.dataset.themePick) {
    state.boot.look.theme = t.dataset.themePick; document.documentElement.dataset.theme = t.dataset.themePick
    for (const b of document.querySelectorAll('[data-theme-pick]')) b.setAttribute('aria-pressed', String(b === t))
    await api('/api/look', { theme: t.dataset.themePick }); return
  }
  if (t.dataset.logLevel) { state.logLevel = t.dataset.logLevel; for (const b of t.parentElement.children) b.setAttribute('aria-checked', String(b === t)); drawLog(true); return }
  if (t.dataset.updChannel) {
    state.boot.updates.channel = t.dataset.updChannel
    await api('/api/update/config', { channel: t.dataset.updChannel })
    checkUpdates(false); return
  }
  if (t.dataset.seg) {
    setValue(t.dataset.seg, t.dataset.value)
    for (const b of t.parentElement.querySelectorAll('.seg-btn')) b.setAttribute('aria-checked', String(b === t))
    if (t.dataset.seg === 'special:console') renderFacts()
    return
  }
  if (t.dataset.revert) {
    const d = state.defs.get(t.dataset.revert)
    if (d) { setValue(d.id, d.def); rerenderKeepScroll() }
    return
  }
  const a = t.dataset.action
  if (!a) return
  if (a === 'win-min' || a === 'win-max') hostSend(a.slice(4))
  else if (a === 'win-close') {
    if (Object.keys(state.pending).length && !(await confirmDialog('Fechar sem salvar?', `<p>${Object.keys(state.pending).length} alteração(ões) não salva(s) serão perdidas.</p>`, 'Fechar', 'Voltar'))) return
    state.pending = {}; hostSend('close')
  }
  else if (a === 'check-update') checkUpdates(true)
  else if (a === 'log-copy') { try { await navigator.clipboard.writeText(el('log-view').textContent); showNotice('Log copiado.') } catch { showNotice('Não consegui copiar.', true) } }
  else if (a === 'mod-install') { const r = await api('/api/mod/install'); if (r.message) showNotice(r.message, !r.ok); if (state.tab === 'Mods') renderPaneKeep() }
  else if (a === 'save-editor') { const r = await api('/api/save-editor/open', { id: t.dataset.id }); showNotice(r.message, !r.ok) }
  else if (a === 'play-kero') {
    if (Object.keys(state.pending).length && !(await doSave())) return
    const r = await api('/api/play-kerosene', { on: t.dataset.on === '1' })
    if (!r.ok) showNotice(r.message, true); else { showNotice('Abrindo o jogo sem o Kerosene (mods\\Kerosene.asi virou .off). Para voltar a usar, ligue o Kerosene na aba Mods ou use Jogar com o switch ligado.'); afterLaunch() }
    pollStatus()
  }
  else if (a === 'review-update') { el('update-menu')?.hidePopover?.(); installRelease(t.dataset.tag) }
  else if (a === 'install-release') installRelease(t.dataset.tag)
  else if (a === 'dismiss-lupd') { state.updateDismissed = 'L' + (state.lupd?.latest?.tag || ''); drawUpdateUi() }
  else if (a === 'install-launcher') {
    const lu = state.lupd?.latest; if (!lu) return
    if (!(await confirmDialog(`Atualizar o launcher para ${lu.tag}?`, `<p>Baixa <b>${esc(lu.zipName)}</b> das releases do GitHub do launcher, confere o SHA-256 e faz backup do launcher atual. Seus perfis e o jogo não mudam.</p>`, 'Atualizar'))) return
    const r = await api('/api/update/install', { release: lu })
    if (!r.ok) { showNotice(r.message, true); return }
    state.updateBusy = true; drawUpdateUi(); pollUpdate()
  }
  else if (a === 'dismiss-update') { state.updateDismissed = state.update?.latest?.tag || ''; drawUpdateUi() }
  else if (a === 'release-notes') {
    const rel = state.update?.releases?.find(r => r.tag === t.dataset.tag)
    if (rel) await confirmDialog('Notas da ' + rel.tag, `<pre class="log-view notes-view">${esc(rel.notes || '(sem notas)')}</pre>`, 'Fechar', '')
  }
  else if (a === 'verify-runtimes') refreshRuntimes(true)
  else if (a === 'runtime-repair') {
    const paths = t.dataset.paths.split('|')
    if (!(await confirmDialog('Reparar arquivos?', `<p>Tirar de novo do pacote oficial da versão instalada:</p><p><code>${paths.map(esc).join('<br>')}</code></p><p class="setting-desc">Os arquivos atuais vão para optimization\\backups antes.</p>`, 'Reparar'))) return
    const msgs = []
    for (const path of paths) { const r = await api('/api/runtimes/repair', { path }); msgs.push(r.message) }
    showNotice(msgs.join('\n')); refreshRuntimes(true)
  }
  else if (a === 'open-path') await api('/api/open-path', { path: t.dataset.path })
  else if (a === 'open-url') { el('update-menu')?.hidePopover?.(); await api('/api/open-url', { url: t.dataset.url }) }
  else if (a === 'saves-backup') { const r = await api('/api/saves/backup'); showNotice(r.message, !r.ok); state.saveBackups = null; renderPaneKeep() }
  else if (a === 'saves-restore') {
    const x = state.saveBackups.find(v => v.name === t.dataset.name)
    if (!(await confirmDialog('Restaurar estes saves?', `<p>Os saves da pasta do More Better passam a ser os de <b>${esc(x.name)}</b> (save mais novo de ${esc(x.newest)}).</p><p>Antes disso o launcher faz uma cópia nova dos saves de agora, e os que saírem da pasta ficam em optimization\\backups. Com o jogo fechado.</p>`, 'Restaurar'))) return
    const r = await api('/api/saves/restore', { name: x.name }); showNotice(r.message, !r.ok); state.saveBackups = null; state.saves = null; renderPaneKeep()
  }
  else if (a === 'cmp-clear') { state.cmp = []; renderPaneKeep() }
  else if (a === 'stability-test') {
    if (!(await confirmDialog('Abrir o teste de estabilidade?', '<p>O jogo abre sem geração de quadros e sem MFG Unlocker, só nesta partida. O FPS na tela vai cair bastante; é esperado.</p><p>Jogue uns 30 minutos. Quando fechar o jogo, o launcher volta tudo ao normal. Se o PC não cair, a geração de quadros é a suspeita principal.</p>', 'Abrir o jogo'))) return
    const r = await api('/api/stability-test'); showNotice(r.ok ? 'Teste aberto. Feche o jogo quando terminar.' : r.message, !r.ok); state.crashes = null; if (r.ok) afterLaunch()
  }
  else if (a === 'report') { t.disabled = true; const r = await api('/api/report'); t.disabled = false; showNotice(r.message, !r.ok); if (r.ok) api('/api/open-path', { path: r.path.replace(/\\[^\\]+$/, '') }) }
  else if (a === 'shortcut') { const r = await api('/api/shortcut'); showNotice(r.message, !r.ok) }
  else if (a === 'shader-restore') {
    const back = true
    if (!(await confirmDialog(back ? 'Trazer os shaders antigos de volta?' : 'Mover os shaders antigos?', back ? '<p>A pasta volta para bin\\shader-replace e o jogo volta a usar esses shaders na próxima partida.</p>' : '<p>A pasta bin\\shader-replace vai para optimization\\backups. Na próxima partida o jogo usa os shaders nativos da v0.6.3. Dá para trazer de volta aqui mesmo.</p><p>O efeito no FPS ainda não foi medido neste PC: compare no Histórico depois de jogar.</p>', back ? 'Trazer de volta' : 'Mover'))) return
    const r = await api('/api/shader-replace', { restore: back }); showNotice(r.message, !r.ok); state.runtimes = null; renderPaneKeep()
  }
  else if (a === 'bind-discard') { state.bindPending = {}; refreshSettingsContent() }
  else if (a === 'bind-save') {
    const ch = { ...state.bindPending }
    const rows = Object.entries(ch).map(([k, v]) => `<tr><td>${esc(bindName(k))}<small>${esc(k)}</small></td><td>${esc(state.bindings.rows.find(r => r.key === k)?.value ?? '')}</td><td>→</td><td class="after">${esc(v)}</td></tr>`).join('')
    if (!(await confirmDialog('Gravar teclas?', `<table class="diff-table"><thead><tr><th>Ação</th><th>Antes</th><th></th><th>Depois</th></tr></thead><tbody>${rows}</tbody></table><p class="setting-desc">Backup do bindings.ini antes, em optimization\\backups.</p>`, 'Gravar'))) return
    const r = await api('/api/bindings/save', { changes: ch })
    showNotice(r.message, !r.ok)
    if (r.ok) { state.bindPending = {}; state.bindings = null; loadBindings() }
  }
  else if (a === 'close-notice') hideNotice()
  else if (a === 'save') await doSave()
  else if (a === 'discard') { state.pending = {}; renderPane() }
  else if (a === 'go-changed') { if (Object.keys(state.pending).length) { state.tab = 'Settings'; state.changedOnly = true; state.search = ''; renderPane() } }
  else if (a === 'play') {
    if (Object.keys(state.pending).length) {
      const save = await confirmDialog('Há alterações não salvas', '<p>Salvar antes de jogar? Se não salvar, o jogo abre com as configurações dos arquivos.</p>', 'Salvar e jogar', 'Jogar sem salvar')
      if (save && !(await doSave())) return
    }
    const r = await api('/api/play')
    if (!r.ok) showNotice(r.message, true)
    else { showNotice('Abrindo o jogo pelo bin\\launch.ps1 (' + (effective('special:console') === 's' ? 'Series S' : 'Series X') + ', sem preset automático). A janela preta do More Better mostra o andamento.'); afterLaunch() }
    pollStatus()
  }
  else if (a === 'clear-search') { state.search = ''; el('setting-search').value = ''; refreshSettingsContent() }
  else if (a === 'changed-filter') { state.changedOnly = !state.changedOnly; t.setAttribute('aria-pressed', String(state.changedOnly)); refreshSettingsContent() }
  else if (a === 'reset-section') {
    for (const d of settingsDefs(state.section)) setValue(d.id, d.def)
    refreshSettingsContent()
  }
  else if (a === 'open') await api('/api/open', { what: t.dataset.what })
  else if (a === 'profile-save') {
    const name = el('profile-name').value.trim()
    if (!name) { el('profile-name').focus(); return }
    const values = {}
    for (const d of state.boot.catalog) { const v = effective(d.id); if (v && String(v).toLowerCase() !== String(d.def).toLowerCase()) values[d.id] = v }
    values['special:console'] = effective('special:console')
    values['opt:owned_addons'] = effective('opt:owned_addons')
    await api('/api/profile/save', { name, values })
    state.boot.profiles[name] = values
    renderPane()
    showNotice(`Perfil “${name}” salvo.`)
  }
  else if (a === 'profile-apply') applyProfile('p:' + t.dataset.name)
  else if (a === 'profile-delete') {
    if (!(await confirmDialog('Excluir perfil?', `<p>O perfil “${esc(t.dataset.name)}” será apagado deste launcher. Os arquivos do jogo não mudam.</p>`, 'Excluir'))) return
    await api('/api/profile/delete', { name: t.dataset.name })
    delete state.boot.profiles[t.dataset.name]
    renderPane()
  }
  else if (a === 'preset-apply') applyProfile('b:' + t.dataset.name)
  else if (a === 'restore') {
    if (!(await confirmDialog('Restaurar backup?', `<p>Copiar de volta options.ini, launcher.ini e settings.ini de <b>${esc(t.dataset.name)}</b>. O estado atual vira um backup novo antes.</p>`, 'Restaurar'))) return
    const r = await api('/api/restore', { name: t.dataset.name })
    if (!r.ok) { showNotice(r.message, true); return }
    state.current = r.current; state.pending = {}; state.boot.backups = r.backups
    renderPane(); showNotice(r.message)
  }
  else if (a === 'log-refresh') loadLog()
}
async function applyProfile(v) {
  if (!v) return
  if (v.startsWith('p:')) {
    const name = v.slice(2), want = state.boot.profiles[name] || {}
    const changes = {}
    for (const d of state.boot.catalog) changes[d.id] = Object.hasOwn(want, d.id) ? want[d.id] : d.def
    if (want['special:console']) changes['special:console'] = want['special:console']
    if (want['opt:owned_addons']) changes['opt:owned_addons'] = want['opt:owned_addons']
    applyChanges(changes, `Perfil “${name}”`)
  } else {
    const r = await api('/api/preset', { name: v.slice(2) })
    if (r.ok) applyChanges(r.changes, `Preset “${v.slice(2)}”` + (r.skipped ? ` (${r.skipped} ignorada(s))` : ''))
  }
}
function rerenderKeepScroll() {
  const c = el('canvas'), y = c.scrollTop
  if (state.tab === 'Settings') refreshSettingsContent(); else renderPane()
  c.scrollTop = y
}
async function onChange(e) {
  const t = e.target
  if (t.dataset.select) { setValue(t.dataset.select, t.value); return }
  if (t.dataset.switch) { setValue(t.dataset.switch, t.checked ? 'on' : 'off'); return }
  if (t.dataset.addons) { setValue('opt:owned_addons', t.checked ? state.boot.addonIds : 'none'); return }
  if (t.dataset.applyProfile) { await applyProfile(t.value); return }
  if (t.dataset.log) { state.logName = t.value; loadLog(); return }
  if (t.dataset.cmp) {
    state.cmp = (state.cmp || []).filter(x => x !== t.dataset.cmp)
    if (t.checked) { state.cmp.push(t.dataset.cmp); if (state.cmp.length > 2) state.cmp.shift() }
    renderPaneKeep(); return
  }
  if (t.dataset.note != null) { await api('/api/history/note', { id: t.dataset.note, note: t.value }); const x = state.history?.find(v => v.id === t.dataset.note); if (x) x.note = t.value; return }
  if (t.dataset.look) { state.boot.look[t.dataset.look] = t.value; await api('/api/look', { [t.dataset.look]: t.value }); showNotice('Salvo. Vale na próxima partida aberta por este launcher (fica no env.ini, com backup).'); return }
  if (t.id === 'log-auto') { state.logAuto = t.checked; return }
  if (t.dataset.modToggle) { const r = await api('/api/mod/toggle', { name: t.dataset.modToggle, on: t.checked }); showNotice(r.message, !r.ok); if (!r.ok) t.checked = !t.checked; return }
  if (t.dataset.upd) { state.boot.updates[t.dataset.upd] = t.checked; await api('/api/update/config', { [t.dataset.upd]: t.checked }); return }
  if (t.dataset.open) {
    const r = await api('/api/check', { id: t.dataset.open, value: t.value })
    t.classList.toggle('is-invalid', !r.ok)
    if (r.ok) setValue(t.dataset.open, t.value)
    else showNotice(`Valor não aceito para ${t.dataset.open.split(':')[1]}: “${t.value}”. Valores aceitos: ${state.defs.get(t.dataset.open)?.hint}`, true)
  }
}
let searchTimer, bindTimer
function onInput(e) {
  if (e.target.id === 'log-filter') { state.logFilter = e.target.value; drawLog(true); return }
  if (e.target.dataset.bind) {
    const k = e.target.dataset.bind, v = e.target.value.trim(), orig = state.bindings.rows.find(r => r.key === k)?.value
    if (v === orig || !v) delete state.bindPending[k]; else state.bindPending[k] = v
    e.target.closest('.setting-row').classList.toggle('is-pending', Object.hasOwn(state.bindPending, k))
    clearTimeout(bindTimer); bindTimer = setTimeout(() => { const f = document.activeElement?.dataset?.bind; const pos = document.activeElement?.selectionStart; refreshSettingsContent(); if (f) { const i = document.querySelector(`[data-bind="${f}"]`); i?.focus(); try { i.setSelectionRange(pos, pos) } catch { } } }, 600)
    return
  }
  if (e.target.id === 'setting-search') {
    clearTimeout(searchTimer)
    searchTimer = setTimeout(() => { state.search = e.target.value; refreshSettingsContent() }, 120)
  }
}
document.addEventListener('keydown', e => {
  if ((e.key === '/' || (e.ctrlKey && e.key === 'k')) && state.tab === 'Settings' && document.activeElement?.id !== 'setting-search') {
    e.preventDefault(); el('setting-search')?.focus()
  }
  if (e.ctrlKey && e.key === 's') { e.preventDefault(); doSave() }
})
window.addEventListener('beforeunload', e => { if (Object.keys(state.pending).length) { e.preventDefault(); e.returnValue = '' } })

// Depois de abrir o jogo: espera o larp.exe aparecer, devolve o env.ini ao normal (o teste vale só para esta partida)
// e fecha ou minimiza esta janela, para o launcher não disputar memória e processador com o jogo.
async function afterLaunch() {
  if (state.launching) return
  state.launching = true
  try {
    for (let i = 0; i < 90; i++) {
      await new Promise(r => setTimeout(r, 2000))
      const s = await api('/api/status').catch(() => null)
      if (s?.gameRunning) {
        await api('/api/after-start').catch(() => null)
        const m = state.boot.onPlay
        if (window.MB_HOST === 'webview2') { if (m === 'close') hostSend('close'); else if (m === 'minimize') hostSend('min') }
        return
      }
    }
  } finally { state.launching = false }
}
async function pollStatus() {
  try {
    state.status = await api('/api/status')
    renderFacts(); updateChrome()
  } catch { }
}

async function boot() {
  state.boot = await api('/api/boot')
  state.current = state.boot.current
  state.status = state.boot.status
  for (const d of state.boot.catalog) state.defs.set(d.id, d)
  document.documentElement.dataset.theme = state.boot.look.theme
  if (!pages[state.tab]) state.tab = 'Play'
  if (!sections.some(s => s[0] === state.section)) state.section = 'graficos'
  mountShell()
  renderPane()
  drawUpdateUi()
  refreshPerf()
  setInterval(pollStatus, 3000)
  setInterval(pollSync, 3000)
  setInterval(() => { if (state.tab === 'Play' && (state.status.gameRunning || !state.perf)) refreshPerf() }, 4000)
  setInterval(() => { if (state.tab === 'Logs' && state.logAuto) loadLog() }, 2500)
  if (state.boot.updates.autoCheck) setTimeout(() => checkUpdates(false), 1500)
}
boot().catch(err => { document.body.innerHTML = `<pre style="color:#f87171;padding:24px">Falha ao iniciar: ${esc(err.message)}</pre>` })
