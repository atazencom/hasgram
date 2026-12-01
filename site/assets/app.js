(() => {
'use strict';
const API = '/api/fiyat.php';
const POLL = 15000;
let data = null, raw = null, prev = null, lastAt = 0, timer = null, range = '1g';
let city = null, cityData = {}, cityAt = 0;
const seriesCache = {};
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => [...r.querySelectorAll(s)];
const fmt = (n, d = 2) => new Intl.NumberFormat('tr-TR', { minimumFractionDigits: d, maximumFractionDigits: d }).format(Number(n) || 0);
const typeOf = k => data?.types?.find(t => t.key === k);
const MK = { gram: 'gram', ceyrek: 'ceyrek', yarim: 'yarim', tam: 'tam', cumhuriyet: 'ata', resat: 'resat', gremse: 'gremse', bilezik22: 'bilezik22', ayar18: 'ayar18', ayar14: 'ayar14' };
const mk = k => data?.piyasa?.find(x => x.key === k);
const buyPrice = k => mk(MK[k] || k)?.satis || (typeOf(k)?.has_value ?? 0);
const sellPrice = k => mk(MK[k] || k)?.alis || (typeOf(k)?.has_value ?? 0);
const valueOf = (key, src = data) => {
  if (!src) return null;
  if (key.startsWith('type:')) return src.types?.find(t => t.key === key.slice(5))?.has_value ?? null;
  if (key.startsWith('mk:')) { const [, k, f] = key.split(':'); return src.piyasa?.find(x => x.key === k)?.[f] ?? null; }
  if (key === 'demo_total') return demoTotal(src);
  return src[key] ?? null;
};
const svgArrow = up => `<svg viewBox="0 0 12 12" fill="currentColor" aria-hidden="true"><path d="${up ? 'M6 2.5 10.5 9h-9Z' : 'M6 9.5 1.5 3h9Z'}"/></svg>`;

/* rolling number */
function rollMarkup(str) {
  return [...str].map(ch => /\d/.test(ch)
    ? `<span class="d"><span style="transform:translateY(-${ch}em)">${'0123456789'.split('').map(n => `<span>${n}</span>`).join('')}</span></span>`
    : `<span class="sep">${ch}</span>`).join('');
}
function setRoll(el, value, { decimals = 2, currency = true } = {}) {
  const s = fmt(value, decimals);
  const [int, dec] = s.split(',');
  const sig = `${int.length}|${dec ? dec.length : 0}`;
  if (el.dataset.sig !== sig || !el.querySelector('.roll')) {
    el.dataset.sig = sig;
    el.setAttribute('aria-label', s + (currency ? ' TL' : '')); el.innerHTML = `<span class="roll" aria-hidden="true"><span class="int">${rollMarkup(int)}</span>${dec !== undefined ? `<span class="dec">,${rollMarkup(dec)}</span>` : ''}${currency ? '<span class="cur">₺</span>' : ''}</span>`;
    const strips = $$('.d>span', el);
    strips.forEach(st => { const t = st.style.transform; st.style.transition = 'none'; st.style.transform = 'translateY(0)'; requestAnimationFrame(() => requestAnimationFrame(() => { st.style.transition = ''; st.style.transform = t; })); });
    return;
  }
  const digits = (int + (dec || '')).replace(/\D/g, '');
  $$('.d>span', el).forEach((st, i) => { st.style.transform = `translateY(-${digits[i]}em)`; });
}
function tickColor(el, delta) {
  if (!delta) return;
  el.classList.remove('tick-up', 'tick-down');
  void el.offsetWidth;
  el.classList.add(delta > 0 ? 'tick-up' : 'tick-down');
  clearTimeout(el._t); el._t = setTimeout(() => el.classList.remove('tick-up', 'tick-down'), 1400);
}
function flash(el, delta) {
  if (!el || !delta) return;
  el.classList.remove('flash-up', 'flash-down');
  void el.offsetWidth;
  el.classList.add(delta > 0 ? 'flash-up' : 'flash-down');
}
function chg(pct) {
  const p = Number(pct) || 0;
  const cls = p > 0.005 ? 'up' : p < -0.005 ? 'down' : 'flat';
  const sign = p > 0 ? '+' : p < 0 ? '−' : '';
  return `<span class="chg ${cls}">${cls === 'flat' ? '' : svgArrow(cls === 'up')}${sign}%${fmt(Math.abs(p))}</span>`;
}

/* market tabs */
document.addEventListener('click', e => {
  const b = e.target.closest('[data-mtab]'); if (!b) return;
  $$('[data-mtab]').forEach(x => x.classList.toggle('active', x === b));
  $$('[data-mgroup]').forEach(t => t.hidden = t.dataset.mgroup !== b.dataset.mtab);
});

/* render */
function render() {
  $$('[data-num]').forEach(el => {
    const v = valueOf(el.dataset.num); if (v == null) return;
    const old = prev ? valueOf(el.dataset.num, prev) : null;
    setRoll(el, v, { decimals: Number.isInteger(v) && v >= 1000 ? 0 : 2 });
    if (old != null) { tickColor(el, v - old); flash(el.closest('[data-flash],.price-card'), v - old); }
  });
  $$('[data-num-plain]').forEach(el => {
    const v = data[el.dataset.numPlain]; if (!v) { el.textContent = '—'; return; }
    el.textContent = fmt(v, el.dataset.numPlain === 'ons_try' ? 0 : el.dataset.numPlain === 'gram_intl' ? 2 : 4).replace(/,?0+$/, m => m.length > 3 ? m.slice(0, -2) : m) + ' ₺';
  });
  data.types.forEach(t => {
    const pct = t.change_pct ?? data.change?.dailyPercent ?? 0;
    $$(`[data-badge="${t.key}"]`).forEach(el => el.innerHTML = chg(pct));
    $$(`[data-delta="${t.key}"]`).forEach(el => {
      if (t.prev_value == null) { el.textContent = ''; return; }
      const d = t.has_value - t.prev_value;
      el.className = 'delta ' + (d > 0 ? 'up' : d < 0 ? 'down' : '');
      el.textContent = `${d > 0 ? '+' : d < 0 ? '−' : ''}${fmt(Math.abs(d))} ₺ bugün`;
    });
  });
  const c = data.change;
  const main = $('[data-change-main]');
  if (main && c) main.innerHTML = `${chg(c.dailyPercent)}<span>${c.daily >= 0 ? '+' : '−'}${fmt(Math.abs(c.daily))} ₺ bugün</span>`;
  const demo = $('[data-change-demo]');
  if (demo && c) demo.innerHTML = chg(c.dailyPercent);
  if (c && c.high > c.low) {
    $('[data-low]') && ($('[data-low]').textContent = fmt(c.low) + ' ₺');
    $('[data-high]') && ($('[data-high]').textContent = fmt(c.high) + ' ₺');
    const dot = $('[data-range-dot]');
    if (dot) dot.style.left = Math.max(0, Math.min(100, (data.gram_has - c.low) / (c.high - c.low) * 100)) + '%';
  }
  const demoMap = { ceyrek5: 5 * typeOf('ceyrek').has_value, tam1: typeOf('tam').has_value, bilezik20: 20 * typeOf('bilezik22').has_value };
  $$('[data-demo]').forEach(el => el.textContent = fmt(demoMap[el.dataset.demo]) + ' ₺');
  $$('[data-row]').forEach(tr => {
    const t = typeOf(tr.dataset.row); if (!t) return;
    $('[data-has]', tr).textContent = fmt(t.has_gram, 3) + ' g';
    const cell = $('[data-val]', tr), before = cell.dataset.v ? Number(cell.dataset.v) : null;
    cell.dataset.v = t.has_value; cell.textContent = fmt(t.has_value) + ' ₺';
    if (before != null) tickColor(cell, t.has_value - before);
  });
  $$('[data-mk]').forEach(el => { const [k, f] = el.dataset.mk.split(':'); const v = mk(k)?.[f]; if (v) el.textContent = fmt(v, v < 100 ? 2 : 0) + ' ₺'; else if (city) el.textContent = '—'; });
  $$('[data-mrow]').forEach(tr => {
    const it = mk(tr.dataset.mrow); if (!it) { tr.style.display = 'none'; return; }
    const dec = it.satis < 100 ? (it.unit === 'döviz' ? 3 : 2) : 0, cur = it.unit === 'dolar' ? ' $' : ' ₺';
    const a = $('[data-a]', tr), s = $('[data-s]', tr), old = Number(s.dataset.v || 0);
    a.textContent = fmt(it.alis, dec) + cur; s.textContent = fmt(it.satis, dec) + cur; s.dataset.v = it.satis;
    $('[data-m]', tr).textContent = it.alis > 0 && it.satis > it.alis ? '%' + fmt((it.satis - it.alis) / it.satis * 100, 1) : '—';
    if (old) { tickColor(s, it.satis - old); tickColor(a, it.satis - old); }
  });
  const mt = $('[data-mk-time]'); if (mt && data.piyasa_time) mt.textContent = 'Güncelleme ' + data.piyasa_time.slice(11, 16);
  const ck = city && cityData[city] ? cityData[city].fiyatlar : null;
  $$('.price-card').forEach(card => {
    const k = (card.querySelector('[data-num]')?.dataset.num || '').split(':')[1];
    const d = card.querySelector('[data-delta]');
    if (d && ck && ck[k]?.satis) { d.textContent = 'il fiyatı'; d.className = 'delta'; }
  });
  renderTicker();
  $$('.is-loading').forEach(el => el.classList.remove('is-loading'));
  calculate();
}
function demoTotal(src) {
  const t = k => src.types?.find(x => x.key === k)?.has_value || 0;
  return 5 * t('ceyrek') + t('tam') + 20 * t('bilezik22');
}
function renderTicker() {
  const root = $('[data-ticker]'); if (!root) return;
  const names = { gram: 'Gram', ceyrek: 'Çeyrek', yarim: 'Yarım', tam: 'Tam', cumhuriyet: 'Cumhuriyet', resat: 'Reşat', gremse: 'Gremse', bilezik22: '22 ayar', ayar18: '18 ayar', ayar14: '14 ayar' };
  const items = data.types.map(t => {
    const p = t.change_pct ?? 0;
    return `<span class="ticker-item" data-tk="${t.key}"><b>${names[t.key] || t.name}</b><span class="tv">${fmt(buyPrice(t.key), buyPrice(t.key) >= 1000 ? 0 : 2)} ₺</span><i class="${p >= 0 ? 'up' : 'down'}">${p >= 0 ? '+' : '−'}%${fmt(Math.abs(p))}</i></span>`;
  }).join('') + (mk('gumus') ? `<span class="ticker-item"><b>Gümüş</b><span class="tv">${fmt(mk('gumus').satis)} ₺</span></span>` : '') + (data.usd_try ? `<span class="ticker-item"><b>Dolar</b><span class="tv">${fmt(data.usd_try, 4)} ₺</span></span>` : '') + (data.eur_try ? `<span class="ticker-item"><b>Euro</b><span class="tv">${fmt(data.eur_try, 4)} ₺</span></span>` : '');
  const set = `<span class="ticker-set">${items}</span>`;
  if (!root.dataset.ready) { root.innerHTML = set + set.replace('ticker-set', 'ticker-set" aria-hidden="true'); root.dataset.ready = 1; return; }
  data.types.forEach(t => {
    const old = prev?.types?.find(x => x.key === t.key)?.has_value;
    $$(`[data-tk="${t.key}"]`, root).forEach(it => {
      const tv = $('.tv', it), bp = buyPrice(t.key); tv.textContent = fmt(bp, bp >= 1000 ? 0 : 2) + ' ₺';
      if (old != null) tickColor(tv, t.has_value - old);
      const p = t.change_pct ?? 0, i = $('i', it);
      i.className = p >= 0 ? 'up' : 'down'; i.textContent = `${p >= 0 ? '+' : '−'}%${fmt(Math.abs(p))}`;
    });
  });
}

/* charts */
function pathFrom(pts, w, h, pad) {
  const vals = pts.map(p => p.v), min = Math.min(...vals), max = Math.max(...vals), span = max - min || 1;
  const xy = pts.map((p, i) => [pad + i / Math.max(1, pts.length - 1) * (w - pad * 2), pad + (1 - (p.v - min) / span) * (h - pad * 2)]);
  let d = `M${xy[0][0].toFixed(1)} ${xy[0][1].toFixed(1)}`;
  for (let i = 1; i < xy.length; i++) {
    const [x0, y0] = xy[i - 1], [x1, y1] = xy[i], cx = (x0 + x1) / 2;
    d += ` C${cx.toFixed(1)} ${y0.toFixed(1)},${cx.toFixed(1)} ${y1.toFixed(1)},${x1.toFixed(1)} ${y1.toFixed(1)}`;
  }
  return { d, xy, min, max };
}
let gid = 0;
const dayUp = () => data?.change?.dailyPercent != null ? data.change.dailyPercent >= 0 : null;
function drawChart(box, pts, { big = false, up: forceUp = null } = {}) {
  if (!box) return;
  if (!pts || pts.length < 2) { box.innerHTML = big ? '<div class="chart-empty">Grafik verisi şu anda alınamıyor.</div>' : ''; return; }
  const step = Math.ceil(pts.length / (big ? 90 : 40)); if (step > 1) pts = pts.filter((p, i) => i % step === 0 || i === pts.length - 1);
  const w = big ? 600 : 300, h = big ? 190 : 60, pad = big ? 18 : 6;
  const up = forceUp ?? (pts.at(-1).v >= pts[0].v), dk = !!box.closest('.dark'), col = up ? (dk ? '#4ade80' : '#16a34a') : (dk ? '#f87171' : '#dc2626'), id = 'cg' + (++gid);
  const { d, xy } = pathFrom(pts, w, h, pad);
  const [lx, ly] = xy.at(-1);
  box.innerHTML = `<svg viewBox="0 0 ${w} ${h}" preserveAspectRatio="none" role="img" aria-label="Fiyat grafiği"><defs><linearGradient id="${id}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="${col}" stop-opacity="${big ? .22 : .18}"/><stop offset="1" stop-color="${col}" stop-opacity="0"/></linearGradient></defs><path d="${d} L${lx} ${h} L${xy[0][0]} ${h}Z" fill="url(#${id})"/><path class="line" d="${d}" fill="none" stroke="${col}" stroke-width="${big ? 2.2 : 1.6}" vector-effect="non-scaling-stroke"/>${big ? `<line class="cross" x1="0" x2="0" y1="0" y2="${h}" vector-effect="non-scaling-stroke" style="display:none"/>` : ''}</svg>${big ? `<span class="last-dot" style="position:absolute;left:${lx / w * 100}%;top:${ly / h * 100}%"><svg width="12" height="12" viewBox="0 0 12 12" style="position:absolute;transform:translate(-50%,-50%)"><circle class="ping" cx="6" cy="6" r="5" fill="${col}"/><circle cx="6" cy="6" r="4" fill="${col}" stroke="#fff" stroke-width="2"/></svg></span>` : ''}`;
  const line = $('.line', box);
  if (big && line.getTotalLength) { const len = line.getTotalLength(); line.style.setProperty('--len', len); line.classList.add('draw'); }
  if (big) bindScrub(box, pts, xy, w);
}
function bindScrub(box, pts, xy, w) {
  const cross = $('.cross', box);
  let tip = $('.chart-tip', box);
  const move = e => {
    const r = box.getBoundingClientRect(), x = (e.touches ? e.touches[0].clientX : e.clientX) - r.left;
    const fx = x / r.width * w; let i = 0, best = 1e9;
    xy.forEach((p, k) => { const dd = Math.abs(p[0] - fx); if (dd < best) { best = dd; i = k; } });
    const p = pts[i];
    if (!tip) { tip = document.createElement('div'); tip.className = 'chart-tip'; box.appendChild(tip); }
    tip.style.display = ''; tip.style.left = Math.max(60, Math.min(r.width - 60, xy[i][0] / w * r.width)) + 'px';
    const t = new Date(p.t);
    const when = range === '1g' || range === '1h' ? t.toLocaleString('tr-TR', { weekday: range === '1h' ? 'short' : undefined, hour: '2-digit', minute: '2-digit' }) : t.toLocaleDateString('tr-TR', { day: 'numeric', month: 'short', year: range === '1y' ? '2-digit' : undefined });
    tip.innerHTML = `${fmt(p.v)} ₺<small>${when}</small>`;
    cross.style.display = ''; cross.setAttribute('x1', xy[i][0]); cross.setAttribute('x2', xy[i][0]);
  };
  const leave = () => { if (tip) tip.style.display = 'none'; cross.style.display = 'none'; };
  box.onpointermove = move; box.onpointerdown = move; box.onpointerleave = leave; box.ontouchend = leave;
}
async function series(key) {
  const c = seriesCache[key];
  if (c && Date.now() - c.at < (key === '1g' ? 120000 : 900000)) return c.pts;
  const r = await fetch(`${API}?seri=${key}`, { cache: 'no-store' });
  const j = await r.json();
  const pts = (j.points || []).map(p => ({ t: p.time, v: Number(p.gram_has) }));
  seriesCache[key] = { at: Date.now(), pts };
  return pts;
}
async function drawMain() {
  const box = $('[data-chart]'); const needSpark = $('[data-spark]');
  if (!box && !needSpark) return;
  try {
    let pts = await series(range);
    if (data && pts.length) pts = [...pts, { t: data.updated_at, v: data.gram_has }];
    drawChart(box, pts, { big: true, up: range === '1g' ? dayUp() : null });
    if (needSpark) {
      let day = await series('1g');
      if (data && day.length) day = [...day, { t: data.updated_at, v: data.gram_has }];
      const base = typeOf('gram')?.has_gram || .995;
      $$('[data-spark]').forEach(el => { const f = (typeOf(el.dataset.spark)?.has_gram || base) / base; drawChart(el, day.map(p => ({ t: p.t, v: p.v * f })), { up: dayUp() }); });
    }
  } catch (e) { if (box) box.innerHTML = '<div class="chart-empty">Grafik verisi şu anda alınamıyor.</div>'; }
}

/* calculators */
const parseNum = v => { const s = String(v || '0').replace(/\s/g, ''); return parseFloat(s.includes(',') || /\.\d{3}(\.|$)/.test(s) ? s.replace(/\./g, '').replace(',', '.') : s) || 0; };
const num = id => parseNum($('#' + id)?.value);
function setText(el, txt) { if (!el || el.textContent === txt) return; el.textContent = txt; el.classList.remove('bump'); void el.offsetWidth; el.classList.add('bump'); }
function calculate() {
  if (!data) return;
  const tl = num('money');
  $$('[data-buy]').forEach(row => {
    const k = row.dataset.buy, p = buyPrice(k); if (!p) return;
    const n = k === 'gram' ? tl / p : Math.floor(tl / p);
    setText($('.count', row), k === 'gram' ? fmt(n, 2) + ' g' : String(n));
    $('.left', row).textContent = k === 'gram' ? `${fmt(p)} ₺ / g` : `${fmt(tl - n * p)} ₺ artar`;
  });
  const mr = $('#moneyResult');
  if (mr) {
    setRoll(mr, tl);
    ['gram', 'ceyrek', 'yarim', 'tam', 'cumhuriyet'].forEach(k => {
      const el = $(`[data-result="${k}"]`), p = buyPrice(k); if (!el || !p) return;
      setText(el, k === 'gram' ? `${fmt(tl / p)} g` : `${Math.floor(tl / p)} adet · ${fmt(tl - Math.floor(tl / p) * p)} ₺ artar`);
    });
  }
  const gv = $('#goldValue');
  if (gv) { const k = $('#goldType').value, q = num('quantity'), t = typeOf(k); setRoll(gv, q * sellPrice(k)); setText($('#goldBuy'), fmt(q * buyPrice(k)) + ' ₺'); if (t) setText($('#pureGram'), fmt(q * t.has_gram, 3) + ' g'); }
  const kn = $('#karNow');
  if (kn) {
    const k = $('#karType').value, now = num('karQty') * sellPrice(k), paid = num('karPaid'), d = now - paid;
    setRoll(kn, now);
    const kd = $('#karDiff'); setText(kd, `${d >= 0 ? '+' : '−'}${fmt(Math.abs(d))} ₺`); kd.className = d >= 0 ? 'pos' : 'neg';
    const kp = $('#karPct'); setText(kp, paid > 0 ? `${d >= 0 ? '+' : '−'}%${fmt(Math.abs(d / paid * 100))}` : '—'); kp.className = d >= 0 ? 'pos' : 'neg';
  }
  const bm = $('#birikimMonths');
  if (bm) {
    const k = $('#birikimType').value, p = buyPrice(k), total = num('birikimQty') * p, have = num('birikimHave'), m = num('birikimMonthly');
    const left = Math.max(0, total - have), months = m > 0 ? Math.ceil(left / m) : 0;
    setText(bm, left <= 0 ? 'Hazır' : m > 0 ? (months >= 12 ? `${Math.floor(months / 12)} yıl ${months % 12 ? months % 12 + ' ay' : ''}` : `${months} ay`) : '—');
    setText($('#birikimTotal'), fmt(total) + ' ₺');
    setText($('#birikimPerMonth'), p ? `${fmt(m / p, 2)} adet` : '—');
  }
  const it = $('#iscTotal');
  if (it) {
    const k = $('#iscAyar').value, g = num('iscGram'), pct = num('iscPct'), gold = g * (typeOf(k)?.has_value || 0), labor = gold * pct / 100;
    setRoll(it, gold + labor); setText($('#iscGold'), fmt(gold) + ' ₺'); setText($('#iscLabor'), fmt(labor) + ' ₺'); setText($('#iscSell'), fmt(g * sellPrice(k)) + ' ₺');
  }
  const cr = $('#convertResult'), ct = typeOf($('#convertType')?.value || 'ceyrek');
  if (cr && ct) {
    const q = num('convertQty'), pure = q * ct.has_gram;
    setText(cr, `${fmt(pure, 3)} g saf altın`);
    setText($('#convertValue'), fmt(q * sellPrice(ct.key)) + ' ₺');
    setText($('#convertFull'), fmt(pure / typeOf('tam').has_gram) + ' adet');
    setText($('#convertQuarter'), fmt(pure / typeOf('ceyrek').has_gram) + ' adet');
    setText($('#convertGram'), fmt(pure / typeOf('gram').has_gram) + ' g');
  }
  const bv = $('#basketValue');
  if (bv) {
    let sell = 0, buy = 0, pure = 0;
    $$('[data-basket]').forEach(i => { const k = i.dataset.basket, t = typeOf(k), q = parseNum(i.value); sell += q * sellPrice(k); buy += q * buyPrice(k); if (t) pure += q * t.has_gram; });
    setRoll(bv, sell); setText($('#basketBuy'), fmt(buy) + ' ₺'); setText($('#basketPure'), fmt(pure, 3) + ' g');
  }
  const dt = $('#dovizTl');
  if (dt) {
    const c = $('#dovizCur').value, rate = mk(c)?.alis || data[c + '_try'] || 0, sum = num('dovizAmt') * rate;
    const sym = { usd: '$', eur: '€', gbp: '£', chf: 'CHF' }[c]; const s = $('[data-cur-sym]'); if (s) s.textContent = sym;
    setRoll(dt, sum);
    setText($('#dovizGram'), fmt(sum / buyPrice('gram'), 2) + ' g');
    setText($('#dovizCeyrek'), Math.floor(sum / buyPrice('ceyrek')) + ' adet');
    setText($('#dovizTam'), Math.floor(sum / buyPrice('tam')) + ' adet');
  }
  const gm = $('#gumusValue'), ag = mk('gumus');
  if (gm && ag) {
    const g = num('gumusGram'); setRoll(gm, g * ag.alis); setText($('#gumusBuy'), fmt(g * ag.satis) + ' ₺');
    setText($('#gumusCan'), fmt(num('gumusTl') / ag.satis, 1) + ' g'); setText($('#gumusPrice'), `${fmt(ag.alis)} / ${fmt(ag.satis)} ₺`);
  }
  const zv = $('#zakatValue');
  if (zv) {
    const g = num('zakatGram'), ok = g >= 80.18;
    if (ok) setRoll(zv, g * .025 * data.gram_has); else { zv.dataset.sig = ''; zv.textContent = 'Nisap altında'; }
    $('#zakatStatus').textContent = ok ? `${fmt(g * .025, 3)} g has altının değeri (%2,5)` : '80,18 g nisap ölçüsüne ulaşılmadı';
  }
}
function formatMoneyInput(inp) {
  const pos = inp.value.length - inp.selectionStart;
  const raw = inp.value.replace(/[^\d,]/g, ''); const [a, b] = raw.split(',');
  const intp = (a || '').replace(/^0+(?=\d)/, '').replace(/\B(?=(\d{3})+(?!\d))/g, '.');
  inp.value = b !== undefined ? `${intp},${b.slice(0, 2)}` : intp;
  const p = Math.max(0, inp.value.length - pos); inp.setSelectionRange(p, p);
}

/* polling */
async function load() {
  if (document.hidden) return;
  try {
    const r = await fetch(API, { cache: 'no-store' });
    if (!r.ok) throw new Error('api');
    const next = await r.json();
    if (next.error) throw new Error(next.error);
    if (city || Date.now() - cityAt > 60000) await loadCities(false);
    raw = next; prev = data; data = withCity(next); lastAt = Date.now();
    $('[data-live]')?.classList.toggle('stale', !!next.stale);
    render(); if (city) cityNote();
    if (!prev || range === '1g') drawMain();
  } catch (e) {
    $('[data-live]')?.classList.add('stale');
    $$('[data-age],[data-age-text]').forEach(el => el.textContent = 'Bağlantı bekleniyor');
  }
}
function age() {
  if (!lastAt) return;
  const s = Math.floor((Date.now() - lastAt) / 1000);
  const txt = s < 5 ? 'şimdi güncellendi' : `${s} sn önce`;
  $$('[data-age]').forEach(el => el.textContent = 'Canlı · ' + txt);
  $$('[data-age-text]').forEach(el => el.textContent = s < 5 ? 'az önce güncellendi' : 'son güncelleme ' + txt);
}
function schedule() { clearInterval(timer); if (!document.hidden) timer = setInterval(load, POLL); }

/* il fiyatı: seçili ilin kuyumcu fiyatları, o ilde olan ürünlerde genel piyasa satırlarının yerine geçer */
const CITY_KEY = 'hg_il';
const ilAd = slug => (window.ILLER || []).find(x => x[1] === slug)?.[2] || slug;
function withCity(src) {
  const c = city && cityData[city];
  if (!src || !c || !src.piyasa) return src;
  return { ...src, piyasa: src.piyasa.map(it => {
    const f = c.fiyatlar[it.key]; if (!f || !f.satis) return it;
    return { ...it, alis: f.alis || null, satis: f.satis };
  }) };
}
function cityNote() {
  const n = $('[data-city-note]'); if (!n) return;
  const c = city && cityData[city];
  if (!city) { n.textContent = 'Türkiye geneli fiyatlar gösteriliyor.'; return; }
  if (!c) { n.textContent = `${ilAd(city)} için yerel fiyat yok, Türkiye geneli gösteriliyor.`; return; }
  const t = new Date(c.guncelleme);
  const zaman = c.eski
    ? 'son güncelleme ' + t.toLocaleString('tr-TR', { day: 'numeric', month: 'long', hour: '2-digit', minute: '2-digit' })
    : t.toLocaleTimeString('tr-TR', { hour: '2-digit', minute: '2-digit', second: '2-digit' }) + ' güncellendi';
  const ad = c.tur === 'oda' ? `${c.il} kuyumcu fiyatı` : `${c.il} piyasa fiyatı`;
  n.textContent = `${ad} · ${zaman} · ilde olmayan ürünlerde Türkiye geneli`;
}
function fillCitySelect() {
  const sel = $('[data-city]'); if (!sel || !window.ILLER) return;
  const have = window.ILLER.filter(x => cityData[x[1]]), rest = window.ILLER.filter(x => !cityData[x[1]]);
  const opt = x => `<option value="${x[1]}">${x[2]}</option>`;
  sel.innerHTML = '<option value="">Türkiye geneli</option>'
    + (have.length ? `<optgroup label="Yerel fiyatı olan iller">${have.map(opt).join('')}</optgroup>` : '')
    + `<optgroup label="Diğer iller">${rest.map(opt).join('')}</optgroup>`;
  sel.value = city || '';
}
function saveCity() {
  try { if (city) localStorage.setItem(CITY_KEY, city); else localStorage.setItem(CITY_KEY, ''); } catch (e) { /* depolama kapalı */ }
}
function setCity(slug, save = true) {
  city = slug || null;
  if (save) saveCity();
  const sel = $('[data-city]'); if (sel) sel.value = city || '';
  if (raw) { prev = data; data = withCity(raw); render(); }
  cityNote();
}
async function loadCities(draw = true) {
  cityAt = Date.now();
  try {
    const r = await fetch('/api/il.php', { cache: 'no-store' });
    const j = await r.json(); cityData = j.iller || {};
  } catch (e) { /* il verisi yoksa genel fiyat kalır */ }
  if (draw || !document.querySelector('[data-city] optgroup')) fillCitySelect();
  if (draw && raw) { data = withCity(raw); render(); }
  cityNote();
}
function nearestIl(lat, lon) {
  let best = null, bd = Infinity;
  for (const x of window.ILLER || []) {
    const dy = x[3] - lat, dx = (x[4] - lon) * Math.cos(lat * Math.PI / 180), d = dx * dx + dy * dy;
    if (d < bd) { bd = d; best = x[1]; }
  }
  return best;
}
document.addEventListener('change', e => { if (e.target.matches('[data-city]')) setCity(e.target.value); });
document.addEventListener('click', e => {
  const g = e.target.closest('[data-geo]'); if (!g) return;
  const n = $('[data-city-note]');
  if (!navigator.geolocation) { if (n) n.textContent = 'Tarayıcın konum desteklemiyor, listeden il seç.'; return; }
  g.disabled = true; if (n) n.textContent = 'Konum alınıyor…';
  navigator.geolocation.getCurrentPosition(
    p => { g.disabled = false; setCity(nearestIl(p.coords.latitude, p.coords.longitude)); },
    () => { g.disabled = false; if (n) n.textContent = 'Konum izni verilmedi, listeden il seçebilirsin.'; },
    { timeout: 10000, maximumAge: 3600000 });
});
try { city = localStorage.getItem(CITY_KEY) || null; } catch (e) { city = null; }

/* ui */
document.addEventListener('visibilitychange', () => { schedule(); if (!document.hidden) load(); });
const MONEY = ['money', 'karPaid', 'birikimMonthly', 'birikimHave', 'dovizAmt', 'gumusTl'];
document.addEventListener('input', e => { if (MONEY.includes(e.target.id)) formatMoneyInput(e.target); calculate(); $$('.quick-amounts button.on').forEach(b => b.classList.remove('on')); });
document.addEventListener('change', calculate);
document.addEventListener('click', e => {
  const q = e.target.closest('[data-amount]');
  if (q) { const inp = $('#' + q.parentElement.dataset.quick); inp.value = Number(q.dataset.amount).toLocaleString('tr-TR'); $$('button', q.parentElement).forEach(b => b.classList.toggle('on', b === q)); calculate(); }
  const rt = e.target.closest('[data-range]');
  if (rt) { range = rt.dataset.range; $$('[data-range]').forEach(b => b.classList.toggle('active', b === rt)); drawMain(); }
  const tab = e.target.closest('.tab');
  if (tab) { $$('.tab,.panel').forEach(x => x.classList.remove('active')); tab.classList.add('active'); $('#' + tab.dataset.tab)?.classList.add('active'); showResult(); calculate(); }
  const mb = e.target.closest('.menu-button');
  if (mb) { const h = $('.site-header'); h.classList.toggle('open'); mb.setAttribute('aria-expanded', h.classList.contains('open')); }
});
function showResult() {
  const id = $('.panel.active')?.id;
  ['money', 'value', 'kar', 'birikim', 'iscilik', 'convert', 'basket', 'doviz', 'gumus'].forEach(x => { const el = $(`#${x}-results`); if (el) el.style.display = id === `${x}-panel` ? '' : 'none'; });
}
const boot = window.__HG || {};
if (boot.day && boot.day.length) seriesCache['1g'] = { at: Date.now() - 60000, pts: boot.day.map(p => ({ t: p.time, v: Number(p.gram_has) })) };
if (boot.price && boot.price.types) { raw = boot.price; data = withCity(boot.price); lastAt = Date.parse(boot.price.updated_at) || Date.now(); render(); drawMain(); }
const hash = location.hash.slice(1).replace('donustur', 'convert'); if (hash) $(`[data-hash="${hash}"]`)?.click();
MONEY.forEach(id => { const m = $('#' + id); if (m) formatMoneyInput(m); });
showResult();
loadCities(); load(); schedule(); setInterval(age, 1000);
})();
