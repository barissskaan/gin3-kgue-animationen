/* Übungsaufgaben-Seite (aufgaben/index.html):
   - "‹ Übersicht" links in der blauen Leiste
   - Fortschritt: eine Aufgabe gilt als erledigt, wenn alle ihre Lösungen einmal geöffnet wurden.
     Gespeichert nur im eigenen Browser: localStorage['gin3-aufgaben'] = { "threads-1": { o: [0,2], n: 5 }, ... }
     Die Startseite liest das für die Fortschrittsringe. */
(function () {
  var KEY = 'gin3-aufgaben';
  function load() { try { return JSON.parse(localStorage.getItem(KEY) || '{}') || {}; } catch (e) { return {}; } }
  function save(d) { try { localStorage.setItem(KEY, JSON.stringify(d)); } catch (e) {} }

  var ARROW = '<svg width="14" height="14" viewBox="0 0 16 16" aria-hidden="true"><path d="M10 3 L5 8 L10 13" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></svg>';
  var CHECK = '<svg width="12" height="12" viewBox="0 0 16 16" aria-hidden="true"><path d="M3 8.5 L6.5 12 L13 4.5" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"/></svg>';

  var css = document.createElement('style');
  css.textContent =
    '.a-back{display:inline-flex;align-items:center;gap:4px;flex:none;color:#fff;text-decoration:none;font:600 12.5px var(--sans,system-ui);' +
    'border:1px solid rgba(255,255,255,.35);border-radius:999px;padding:5px 11px 5px 7px;margin-right:12px;background:rgba(255,255,255,.08)}' +
    '.a-back:hover{background:rgba(255,255,255,.2)}' +
    '.a-done{display:inline-flex;align-items:center;gap:4px;margin-left:8px;font:600 11.5px var(--sans,system-ui);color:#047857;' +
    'background:#ecfdf5;border:1px solid #a7f3d0;border-radius:999px;padding:2px 8px;vertical-align:middle}' +
    '@media (max-width:480px){.a-back span{display:none}.a-back{padding:5px 7px;margin-right:8px}}';
  document.head.appendChild(css);

  function backLink() {
    var a = document.createElement('a');
    a.className = 'a-back';
    a.href = '../index.html#aufgaben';
    a.setAttribute('aria-label', 'Zurück zur Übersicht');
    a.innerHTML = ARROW + '<span>Übersicht</span>';
    a.addEventListener('click', function (e) {
      try {
        var r = document.referrer ? new URL(document.referrer) : null;
        if (r && r.origin === location.origin && /\/(index\.html)?$/.test(r.pathname) && history.length > 1) {
          e.preventDefault(); history.back();
        }
      } catch (_) {}
    });
    return a;
  }

  function mark(sec, done) {
    var h = sec.querySelector('.head span');
    if (!h) return;
    var b = h.querySelector('.a-done');
    if (done && !b) { b = document.createElement('span'); b.className = 'a-done'; b.innerHTML = CHECK + 'erledigt'; h.appendChild(b); }
  }

  function init() {
    var bar = document.querySelector('.top');
    if (bar && !bar.querySelector('.a-back')) bar.insertBefore(backLink(), bar.firstChild);

    var d = load();
    var tasks = document.querySelectorAll('section.task[id]');
    Array.prototype.forEach.call(tasks, function (sec) {
      var btns = sec.querySelectorAll('.sol-btn');
      var e = d[sec.id];
      if (e && e.o && e.o.length >= btns.length) mark(sec, true);
      Array.prototype.forEach.call(btns, function (btn, i) {
        btn.addEventListener('click', function () {
          var all = load();
          var x = all[sec.id] || { o: [], n: btns.length };
          x.n = btns.length;
          if (x.o.indexOf(i) < 0) x.o.push(i);
          all[sec.id] = x;
          save(all);
          if (x.o.length >= x.n) mark(sec, true);
        });
      });
    });
  }
  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init); else init();
})();
