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

    var bDown = document.createElement('button');
    bDown.type = 'button';
    bDown.innerHTML = ICON_DOWN + '<span>Download PDF</span>';
    bDown.addEventListener('click', function () { window.print(); });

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
