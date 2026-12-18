/* ADEV instruction manuals - navigation tree, sidebar, page tools.
   The tree below is the single source of truth for the sidebar.
   To add a page: create the HTML file, then add one line here.

   path   : path from the site root, no leading slash
   ready  : true when the page has real content, false while in preparation
   clip   : true when the page carries an animation
*/
var NAV = {
  product: 'OxyTrend',
  home: 'oxytrend/',
  groups: [
    {
      title: 'Calibration', path: 'oxytrend/calibration/', items: [
        { title: 'Zero Calibration',     path: 'oxytrend/calibration/zero.html',    ready: true,  clip: true  },
        { title: 'Span Calibration',     path: 'oxytrend/calibration/span.html',    ready: true,  clip: true  },
        { title: 'Sensor Life',          path: 'oxytrend/calibration/life.html',    ready: true , clip: false },
        { title: 'Frozen Output in CAL', path: 'oxytrend/calibration/frozen.html',  ready: true , clip: false }
      ]
    },
    {
      title: 'Display', path: 'oxytrend/display/', items: [
        { title: 'Display Mode',      path: 'oxytrend/display/mode.html',     ready: true , clip: false },
        { title: 'O2 Range Display',  path: 'oxytrend/display/range.html',    ready: true , clip: true  },
        { title: 'Temp. Meas. Unit',  path: 'oxytrend/display/temp.html',     ready: true , clip: false },
        { title: 'Adjust Contrast',   path: 'oxytrend/display/contrast.html', ready: true , clip: false }
      ]
    },
    {
      title: 'mA Output', path: 'oxytrend/ma-output/', items: [
        { title: 'mA Output Range',  path: 'oxytrend/ma-output/output-range.html',     ready: true, clip: true  },
        { title: 'mA Output Error',  path: 'oxytrend/ma-output/output-error.html',     ready: true, clip: false },
        { title: 'Custom Range',     path: 'oxytrend/ma-output/custom-range.html',     ready: true, clip: true  },
        { title: 'Manual Output',    path: 'oxytrend/ma-output/manual-output.html',    ready: true, clip: true  },
        { title: 'Automatic Output', path: 'oxytrend/ma-output/automatic-output.html', ready: true, clip: false }
      ]
    },
    {
      title: 'Settings', path: 'oxytrend/settings/', items: [
        { title: 'Alarms',   path: 'oxytrend/settings/alarms.html',   ready: true , clip: true  },
        { title: 'Language', path: 'oxytrend/settings/language.html', ready: true , clip: false },
        { title: 'Damping',  path: 'oxytrend/settings/damping.html',  ready: true , clip: false },
        { title: 'ModBUS',   path: 'oxytrend/settings/modbus.html',   ready: true , clip: true  }
      ]
    },
    {
      title: 'Service', path: 'oxytrend/service/', items: [
        { title: 'Diagnostic',            path: 'oxytrend/service/diagnostic.html',   ready: true , clip: true  },
        { title: 'Sensor Type',           path: 'oxytrend/service/sensor-type.html',  ready: true , clip: true  },
        { title: 'Force Output',          path: 'oxytrend/service/force-output.html', ready: true , clip: false },
        { title: 'Load Factory Defaults', path: 'oxytrend/service/defaults.html',     ready: true , clip: false },
        { title: 'HW Info',               path: 'oxytrend/service/hw-info.html',      ready: true , clip: false }
      ]
    }
  ],
  extra: {
    title: 'Reference', path: null, items: [
      { title: 'Getting into the menu',   path: 'oxytrend/menu-access.html',      ready: true, clip: true  },
      { title: 'Electrical connections',  path: 'oxytrend/wiring.html',           ready: true, clip: false },
      { title: 'Wiring diagrams',         path: 'oxytrend/diagrams.html',         ready: true, clip: false },
      { title: 'Gas connections and flow',path: 'oxytrend/gas-flow.html',         ready: true, clip: false },
      { title: 'Relay outputs',           path: 'oxytrend/relays.html',           ready: true, clip: false },
      { title: 'Digital inputs',          path: 'oxytrend/digital-inputs.html',   ready: true, clip: false },
      { title: 'Sensor cells',            path: 'oxytrend/cells.html',            ready: true, clip: false },
      { title: 'ModBus register map',     path: 'oxytrend/modbus-registers.html', ready: true, clip: false },
      { title: 'Common questions',        path: 'oxytrend/faq.html',              ready: true, clip: false }
    ]
  }
};

(function () {
  var body = document.body;
  var root = body.getAttribute('data-root') || '.';
  var here = body.getAttribute('data-page') || '';
  var url = function (p) { return root + '/' + p; };
  var esc = function (s) { return s.replace(/&/g, '&amp;').replace(/</g, '&lt;'); };

  /* ------------------------------------------------ sidebar */
  var side = document.getElementById('sidebar');
  if (side) {
    var groups = NAV.groups.slice();
    if (NAV.extra) groups.push(NAV.extra);

    var done = 0, total = 0;
    groups.forEach(function (gr) {
      gr.items.forEach(function (it) { total++; if (it.ready) done++; });
    });

    var html = '';

    html += '<div class="sfilter">' +
            '<input type="search" id="navfilter" placeholder="Filter pages" ' +
            'autocomplete="off" spellcheck="false" aria-label="Filter pages">' +
            '</div>';

    html += '<div class="snav">';
    html += '<a class="shome' + (here === NAV.home ? ' here' : '') + '" href="' + url(NAV.home) + '">' +
            '<span class="t">' + esc(NAV.product) + '</span><span class="s">Overview</span></a>';

    groups.forEach(function (gr, gi) {
      var open = gr.items.some(function (it) { return it.path === here; }) ||
                 (gr.path && here === gr.path);
      var gdone = gr.items.filter(function (it) { return it.ready; }).length;

      html += '<div class="sgroup' + (open ? ' open' : '') + '" data-g="' + gi + '">';
      html += '<button type="button" class="ghead" aria-expanded="' + (open ? 'true' : 'false') + '">' +
              '<svg class="chev" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" ' +
              'stroke-linecap="round" stroke-linejoin="round"><path d="M9 6l6 6-6 6"/></svg>' +
              '<span class="gt">' + esc(gr.title) + '</span>' +
              '<span class="gc">' + gdone + '/' + gr.items.length + '</span>' +
              '</button>';
      html += '<div class="gitems">';
      if (gr.path) {
        html += '<a class="sub idx' + (here === gr.path ? ' here' : '') + '" href="' + url(gr.path) + '">' +
                'All ' + esc(gr.title) + '</a>';
      }
      gr.items.forEach(function (it) {
        html += '<a class="sub' + (it.path === here ? ' here' : '') + (it.ready ? '' : ' na') +
                '" href="' + url(it.path) + '">' + esc(it.title) +
                (it.ready ? '' : '<span class="soon" title="In preparation"></span>') + '</a>';
      });
      html += '</div></div>';
    });
    html += '</div>';

    html += '<div class="sprog" title="' + done + ' of ' + total + ' pages written">' +
            '<div class="bar"><i style="width:' + Math.round(done / total * 100) + '%"></i></div>' +
            '<span>' + done + ' of ' + total + ' pages written</span></div>';

    side.innerHTML = html;

    /* collapse / expand */
    side.addEventListener('click', function (e) {
      var h = e.target.closest ? e.target.closest('.ghead') : null;
      if (!h) return;
      var g = h.parentNode;
      var isOpen = g.classList.toggle('open');
      h.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
    });

    /* filter */
    var fi = document.getElementById('navfilter');
    if (fi) {
      fi.addEventListener('input', function () {
        var q = fi.value.trim().toLowerCase();
        var gs = side.querySelectorAll('.sgroup');
        for (var i = 0; i < gs.length; i++) {
          var g = gs[i], links = g.querySelectorAll('.gitems a'), shown = 0;
          for (var j = 0; j < links.length; j++) {
            var hit = !q || links[j].textContent.toLowerCase().indexOf(q) > -1;
            links[j].style.display = hit ? '' : 'none';
            if (hit) shown++;
          }
          g.style.display = (q && shown === 0) ? 'none' : '';
          if (q) g.classList.add('open'); else g.classList.remove('forced');
        }
        side.classList.toggle('filtering', !!q);
      });
      fi.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') { fi.value = ''; fi.dispatchEvent(new Event('input')); fi.blur(); }
      });
    }
  }

  /* ------------------------------------------------ mobile toggle */
  var tg = document.getElementById('navtoggle');
  if (tg && side) {
    tg.addEventListener('click', function () {
      var open = side.classList.toggle('open');
      tg.textContent = open ? 'Close' : 'Menu';
    });
  }

  /* ------------------------------------------------ on this page */
  var inner = document.querySelector('.inner');
  var main = document.querySelector('main');
  if (inner && main) {
    var secs = [];
    var all = main.querySelectorAll('section[id]');
    for (var i = 0; i < all.length; i++) {
      var h = all[i].querySelector('h2');
      if (h) secs.push({ id: all[i].id, text: h.textContent.trim(), el: all[i] });
    }
    if (secs.length >= 3) {
      var aside = document.createElement('aside');
      aside.className = 'toc';
      var t = '<div class="tl">On this page</div><nav>';
      secs.forEach(function (s) {
        t += '<a href="#' + s.id + '" data-s="' + s.id + '">' + esc(s.text) + '</a>';
      });
      t += '</nav>';
      aside.innerHTML = t;
      inner.appendChild(aside);
      inner.classList.add('has-toc');

      var links = {};
      var la = aside.querySelectorAll('a');
      for (var k = 0; k < la.length; k++) links[la[k].getAttribute('data-s')] = la[k];

      if ('IntersectionObserver' in window) {
        var visible = {};
        var io = new IntersectionObserver(function (entries) {
          entries.forEach(function (en) { visible[en.target.id] = en.isIntersecting; });
          var cur = null;
          for (var n = 0; n < secs.length; n++) {
            if (visible[secs[n].id]) { cur = secs[n].id; break; }
          }
          for (var id in links) links[id].classList.toggle('on', id === cur);
        }, { rootMargin: '-130px 0px -65% 0px', threshold: 0 });
        secs.forEach(function (s) { io.observe(s.el); });
      }
    }
  }

  /* ------------------------------------------------ copy link + download */
  var tools = document.getElementById('tools');
  if (tools) {
    var ICON_LINK = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M10 13a5 5 0 0 0 7 0l3-3a5 5 0 0 0-7-7l-1 1"/><path d="M14 11a5 5 0 0 0-7 0l-3 3a5 5 0 0 0 7 7l1-1"/></svg>';
    var ICON_OK   = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M4 12l5 5L20 6"/></svg>';
    var ICON_DOWN = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3v12"/><path d="M7 11l5 5 5-5"/><path d="M4 20h16"/></svg>';

    var bCopy = document.createElement('button');
    bCopy.type = 'button';
    bCopy.innerHTML = ICON_LINK + '<span>Copy link</span>';
    bCopy.addEventListener('click', function () {
      var text = location.href.split('#')[0];
      var done = function () {
        bCopy.classList.add('done');
        bCopy.innerHTML = ICON_OK + '<span>Link copied</span>';
        setTimeout(function () {
          bCopy.classList.remove('done');
          bCopy.innerHTML = ICON_LINK + '<span>Copy link</span>';
        }, 2000);
      };
      function fallback() {
        var ta = document.createElement('textarea');
        ta.value = text;
        ta.setAttribute('readonly', '');
        ta.style.position = 'fixed';
        ta.style.opacity = '0';
        document.body.appendChild(ta);
        ta.select();
        try { document.execCommand('copy'); done(); } catch (e) { window.prompt('Copy this link:', text); }
        document.body.removeChild(ta);
      }
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(done, fallback);
      } else { fallback(); }
    });

    /* A real file, not the browser print dialog the button used to open.
       One PDF per page lives under assets/pdf, named after the page path,
       and is rebuilt by tools/build-pdf.ps1 whenever the pages change. */
    var slug = location.pathname
      .replace(/^\//, "")
      .replace(/\.html$/, "")
      .replace(/\/$/, "")
      .replace(/(^|\/)index$/, "")
      .replace(/\//g, "-") || "index";
    var fname = (document.title || "ADEV manual").replace(/\s*\u2014\s*/g, " - ") + ".pdf";

    var bDown = document.createElement("a");
    bDown.className = "dl";
    bDown.href = root + "/assets/pdf/" + slug + ".pdf";
    bDown.setAttribute("download", fname);
    bDown.innerHTML = ICON_DOWN + "<span>Download PDF</span>";

    tools.appendChild(bCopy);
    tools.appendChild(bDown);
  }

  /* ------------------------------------------------ keyboard: / focuses the filter */
  document.addEventListener('keydown', function (e) {
    if (e.key !== '/' || e.ctrlKey || e.metaKey || e.altKey) return;
    var t = e.target.tagName;
    if (t === 'INPUT' || t === 'TEXTAREA' || e.target.isContentEditable) return;
    var f = document.getElementById('navfilter');
    if (f) { e.preventDefault(); if (side) side.classList.add('open'); f.focus(); f.select(); }
  });
})();

/* ------------------------------------------------------------------
   Ask box.

   Full-text search over a prebuilt index of every page, run entirely
   in the browser. It matches words, it does not understand questions:
   there is no model and no server behind it. Italian query terms are
   mapped onto the English the pages are written in, so either language
   works for the vocabulary that matters.

   Rebuild the index with:  perl tools/build-search-index.pl
   ------------------------------------------------------------------ */
(function () {
  var body = document.body;
  var root = body.getAttribute('data-root') || '.';
  var bar = document.querySelector('.masthead .in');
  if (!bar) return;

  /* Italian -> English, for the words people actually type */
  var IT = {
    allarme:'alarm', allarmi:'alarm', alimentazione:'supply power voltage',
    ampere:'ma current', calibrazione:'calibration', calibrare:'calibration',
    cavo:'cable', cavi:'cable', cella:'cell sensor', celle:'cell sensor',
    collegamenti:'connections wiring', collegamento:'connection wiring',
    contrasto:'contrast', corrente:'current ma', custom:'custom',
    diagnostica:'diagnostic', display:'display', errore:'error',
    fondoscala:'full scale', ingressi:'inputs', ingresso:'input',
    installazione:'installation', lettura:'reading', lingua:'language',
    morsetti:'terminals', morsettiera:'terminal block',
    negativo:'negative', ossigeno:'oxygen', perdita:'leak',
    portata:'flow', pressione:'pressure', range:'range',
    relè:'relay', rele:'relay', registri:'registers', registro:'register',
    scarico:'vent outlet', schema:'diagram wiring', schemi:'diagrams wiring',
    schermo:'screen shield', seriale:'serial rs485',
    smorzamento:'damping filter', soglia:'threshold',
    sostituzione:'replacing replacement', sostituire:'replacing',
    temperatura:'temperature', tensione:'voltage supply',
    uscita:'output', valore:'value', ventilazione:'vent',
    vita:'life', zero:'zero', span:'span', flusso:'flow',
    ponticello:'jumper', ponte:'jumper', resistenza:'resistor resistance',
    polvere:'powder', bianca:'white', bianco:'white',
    sfiato:'vent outlet', tubo:'tubing', tubi:'tubing',
    raccordi:'fittings', raccordo:'fitting', valvola:'valve',
    contatti:'contacts', dorati:'gold-plated', pulizia:'cleaning',
    rumore:'noise', deriva:'drift', risposta:'response',
    lenta:'slow', lento:'slow', aria:'air', ossido:'oxide',
    spento:'dark off', buio:'dark blank', acceso:'on lit',
    terminazione:'termination', scheda:'board', schede:'boards',
    modulo:'module', isteresi:'hysteresis', ritardo:'delay attack release',
    membrana:'membrane', guarnizione:'o-ring seal', ghiera:'ring',
    purezza:'purity', tracce:'trace', traccia:'trace',
    fuga:'leak', fughe:'leak', bombola:'cylinder bottle',
    taratura:'calibration', campione:'sample', misura:'measurement reading',
    schermatura:'screen shield', terra:'earth ground',
    cablaggio:'wiring cable', manutenzione:'maintenance',
    ricambi:'spare parts', ricambio:'spare part', codice:'part code',
    azoto:'nitrogen', fuoriscala:'out of range', guasto:'fault',
    tastiera:'keys', tasti:'keys', menu:'menu', menù:'menu',
    pressione:'pressure', elettrolita:'electrolyte',
    congelata:'frozen', bloccata:'frozen locked', fabbrica:'factory',
    ripristino:'restore defaults', percento:'percent', ppm:'ppm'
  };
  var STOP = {the:1,a:1,an:1,of:1,to:1,is:1,it:1,in:1,on:1,and:1,or:1,for:1,
    with:1,how:1,do:1,i:1,my:1,me:1,what:1,why:1,does:1,che:1,come:1,si:1,
    il:1,lo:1,la:1,le:1,un:1,una:1,di:1,da:1,del:1,della:1,per:1,non:1,
    cosa:1,quando:1,se:1,ho:1,mi:1,e:1,ed:1,al:1,alla:1,sul:1,sulla:1};

  function norm(s) {
    return s.toLowerCase()
      .replace(/[^\p{L}\p{N}\s]/gu, ' ')
      .split(/\s+/).filter(Boolean);
  }
  function terms(q) {
    var out = [], seen = {};
    norm(q).forEach(function (w) {
      var list = IT[w] ? IT[w].split(' ') : [w];
      list.push(w);
      list.forEach(function (t) {
        /* One-character terms are kept: the alarm letters P, H, L, S, R, T
           and the terminal W are all one character, and whole-word
           matching makes them safe. */
        if (!t.length || STOP[t] || seen[t]) return;
        seen[t] = 1; out.push(t);
      });
    });
    return out;
  }

  var idx = null, loading = false;
  function load(cb) {
    if (idx) { cb(); return; }
    if (loading) return;
    loading = true;
    var x = new XMLHttpRequest();
    x.open('GET', root + '/assets/search-index.json', true);
    x.onreadystatechange = function () {
      if (x.readyState !== 4) return;
      loading = false;
      if (x.status >= 200 && x.status < 400) {
        try { idx = JSON.parse(x.responseText); } catch (e) { idx = []; }
      } else { idx = []; }
      cb();
    };
    x.send();
  }

  /* A query term matches a whole word when it is short, or the start of
     a word when it is longer. Plain substring matching was wrong: the
     unit "mA" matched "manual", "may" and "normal", and swamped the
     real hits. Group 2 of the regex is always the matched word, so the
     same expression serves for scoring and for highlighting. */
  function rx(t) {
    var e = t.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
    return new RegExp(
      t.length <= 3
        ? '(^|[^a-z0-9])(' + e + ')(?=[^a-z0-9]|$)'
        : '(^|[^a-z0-9])(' + e + '[a-z0-9]*)',
      'g');
  }
  function countIn(hay, re) {
    re.lastIndex = 0;
    var n = 0, m;
    while (n < 5 && (m = re.exec(hay)) !== null) {
      n++;
      if (re.lastIndex <= m.index) re.lastIndex = m.index + 1;
    }
    return n;
  }

  function search(q) {
    var ts = terms(q);
    if (!ts.length || !idx) return [];
    var res = ts.map(rx);
    var out = [];
    for (var i = 0; i < idx.length; i++) {
      var r = idx[i];
      var H = (r.h || '').toLowerCase(), T = (r.t || '').toLowerCase(),
          S = (r.s || '').toLowerCase(), X = (r.x || '').toLowerCase();
      var score = 0, hitCount = 0;
      for (var j = 0; j < ts.length; j++) {
        var re = res[j], had = 0;
        if (countIn(H, re)) { score += 9; had = 1; }
        if (countIn(T, re)) { score += 5; had = 1; }
        if (countIn(S, re)) { score += 3; had = 1; }
        var c = countIn(X, re);
        if (c) { score += Math.min(c, 4); had = 1; }
        hitCount += had;
      }
      if (!score) continue;
      if (hitCount === ts.length && ts.length > 1) score *= 1.8;
      out.push({ r: r, s: score, ts: ts });
    }
    out.sort(function (a, b) { return b.s - a.s; });
    return out.slice(0, 8);
  }

  function esc(s) {
    return String(s).replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');
  }

  /* Collect every match as a character range first, merge the ranges,
     then build the HTML in one pass. Highlighting term by term on a
     string that already holds <mark> tags lets a later term match
     inside a tag and corrupt it. */
  function snippet(txt, ts) {
    var low = txt.toLowerCase(), marks = [];
    ts.forEach(function (t) {
      var re = rx(t); re.lastIndex = 0;
      var m;
      while ((m = re.exec(low)) !== null) {
        var lead = m[1] ? m[1].length : 0;
        marks.push([m.index + lead, m.index + lead + m[2].length]);
        if (re.lastIndex <= m.index) re.lastIndex = m.index + 1;
      }
    });
    marks.sort(function (a, b) { return a[0] - b[0]; });
    var merged = [];
    marks.forEach(function (r) {
      var last = merged[merged.length - 1];
      if (last && r[0] <= last[1]) last[1] = Math.max(last[1], r[1]);
      else merged.push([r[0], r[1]]);
    });

    var at = merged.length ? merged[0][0] : 0;
    var from = Math.max(0, at - 90), to = Math.min(txt.length, from + 230);
    var html = '', pos = from;
    merged.forEach(function (r) {
      if (r[1] <= from || r[0] >= to) return;
      var s = Math.max(r[0], from), e = Math.min(r[1], to);
      if (s < pos) return;
      html += esc(txt.slice(pos, s)) + '<mark>' + esc(txt.slice(s, e)) + '</mark>';
      pos = e;
    });
    html += esc(txt.slice(pos, to));
    if (from > 0) html = '… ' + html;
    if (to < txt.length) html = html + ' …';
    return html;
  }

  /* markup */
  var wrap = document.createElement('div');
  wrap.className = 'askwrap';
  wrap.innerHTML =
    '<span class="ico"><svg viewBox="0 0 16 16"><circle cx="7" cy="7" r="5"/><path d="M11 11l4 4"/></svg></span>' +
    '<input class="askbox" type="search" autocomplete="off" spellcheck="false" ' +
    'placeholder="Ask the manual — e.g. why is the PLC reading negative?" aria-label="Search the manual">' +
    '<span class="kbdhint">/</span>' +
    '<div class="askres" role="listbox"></div>';
  var tog = bar.querySelector('.navtoggle');
  if (tog) bar.insertBefore(wrap, tog); else bar.appendChild(wrap);

  var inp = wrap.querySelector('.askbox');
  var panel = wrap.querySelector('.askres');
  var sel = -1, hits = [];

  function render(q) {
    if (!q.trim()) { panel.classList.remove('on'); panel.innerHTML = ''; return; }
    hits = search(q); sel = -1;
    var h = '';
    if (!hits.length) {
      h = '<div class="none">Nothing in the manual matches <b>' + esc(q) + '</b>.' +
          '<br>Try a term from the instrument itself, such as a menu entry, a terminal name or an alarm letter. ' +
          'Or open <a href="' + root + '/oxytrend/faq.html">Common questions</a>.</div>';
    } else {
      h = '<div class="hd">' + hits.length + (hits.length === 1 ? ' passage' : ' passages') + ' in the manual</div>';
      hits.forEach(function (o) {
        var r = o.r;
        var href = root + '/' + r.p + (r.a ? '#' + r.a : '');
        var crumb = esc(r.t) + (r.s && r.s !== r.t ? ' &middot; ' + esc(r.s) : '');
        h += '<a class="hit" href="' + href + '">' +
             '<div class="crumb">' + crumb + '</div>' +
             '<div class="ttl">' + esc(r.h || r.t) + '</div>' +
             '<div class="snip">' + snippet(r.x || '', o.ts) + '</div></a>';
      });
      h += '<div class="ft">Word search across all ' +
           '31 pages. It finds passages, it does not write answers.</div>';
    }
    panel.innerHTML = h;
    panel.classList.add('on');
  }

  function move(d) {
    var as = panel.querySelectorAll('a.hit');
    if (!as.length) return;
    if (sel >= 0) as[sel].classList.remove('sel');
    sel = (sel + d + as.length) % as.length;
    as[sel].classList.add('sel');
    as[sel].scrollIntoView({ block: 'nearest' });
  }

  inp.addEventListener('focus', function () { load(function () {}); });
  inp.addEventListener('input', function () {
    var q = inp.value;
    load(function () { render(q); });
    if (idx) render(q);
  });
  inp.addEventListener('keydown', function (e) {
    if (e.key === 'ArrowDown') { e.preventDefault(); move(1); }
    else if (e.key === 'ArrowUp') { e.preventDefault(); move(-1); }
    else if (e.key === 'Enter') {
      var as = panel.querySelectorAll('a.hit');
      if (as.length) { e.preventDefault(); (as[sel >= 0 ? sel : 0]).click(); }
    } else if (e.key === 'Escape') { inp.value = ''; panel.classList.remove('on'); inp.blur(); }
  });
  document.addEventListener('click', function (e) {
    if (!wrap.contains(e.target)) panel.classList.remove('on');
  });
  document.addEventListener('keydown', function (e) {
    if (e.key === '/' && !/^(INPUT|TEXTAREA|SELECT)$/.test(document.activeElement.tagName)) {
      e.preventDefault(); inp.focus();
    }
  });
})();

/* Open and reveal a question when the page is reached by its anchor,
   either from the ask box or from a link someone was sent. */
(function () {
  function reveal() {
    var h = location.hash;
    if (!h || h.length < 2) return;
    var el;
    try { el = document.querySelector(h); } catch (e) { return; }
    if (!el) return;
    if (el.tagName === 'DETAILS') {
      el.open = true;
      el.scrollIntoView({ block: 'center' });
      el.classList.add('flash');
      setTimeout(function () { el.classList.remove('flash'); }, 1600);
    }
  }
  window.addEventListener('hashchange', reveal);
  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', reveal);
  } else { reveal(); }
})();
