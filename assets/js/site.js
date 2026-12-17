/* ADEV instruction manuals - navigation tree and page toolbar.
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
        { title: 'Zero Calibration',     path: 'oxytrend/calibration/zero.html',    ready: false, clip: true },
        { title: 'Span Calibration',     path: 'oxytrend/calibration/span.html',    ready: false, clip: true },
        { title: 'Sensor Life',          path: 'oxytrend/calibration/life.html',    ready: false, clip: false },
        { title: 'Frozen Output in CAL', path: 'oxytrend/calibration/frozen.html',  ready: false, clip: false }
      ]
    },
    {
      title: 'Display', path: 'oxytrend/display/', items: [
        { title: 'Display Mode',      path: 'oxytrend/display/mode.html',     ready: false, clip: false },
        { title: 'O2 Range Display',  path: 'oxytrend/display/range.html',    ready: false, clip: true  },
        { title: 'Temp. Meas. Unit',  path: 'oxytrend/display/temp.html',     ready: false, clip: false },
        { title: 'Adjust Contrast',   path: 'oxytrend/display/contrast.html', ready: false, clip: false }
      ]
    },
    {
      title: 'mA Output', path: 'oxytrend/ma-output/', items: [
        { title: 'mA Output Range',  path: 'oxytrend/ma-output/output-range.html',    ready: true,  clip: true  },
        { title: 'mA Output Error',  path: 'oxytrend/ma-output/output-error.html',    ready: false, clip: false },
        { title: 'Custom Range',     path: 'oxytrend/ma-output/custom-range.html',    ready: false, clip: true  },
        { title: 'Manual Output',    path: 'oxytrend/ma-output/manual-output.html',   ready: false, clip: true  },
        { title: 'Automatic Output', path: 'oxytrend/ma-output/automatic-output.html',ready: false, clip: false }
      ]
    },
    {
      title: 'Settings', path: 'oxytrend/settings/', items: [
        { title: 'Alarms',   path: 'oxytrend/settings/alarms.html',   ready: false, clip: true  },
        { title: 'Language', path: 'oxytrend/settings/language.html', ready: false, clip: false },
        { title: 'Damping',  path: 'oxytrend/settings/damping.html',  ready: false, clip: false },
        { title: 'ModBUS',   path: 'oxytrend/settings/modbus.html',   ready: false, clip: true  }
      ]
    },
    {
      title: 'Service', path: 'oxytrend/service/', items: [
        { title: 'Diagnostic',            path: 'oxytrend/service/diagnostic.html', ready: false, clip: true  },
        { title: 'Sensor Type',           path: 'oxytrend/service/sensor-type.html',ready: false, clip: true  },
        { title: 'Force Output',          path: 'oxytrend/service/force-output.html',ready: false, clip: false },
        { title: 'Load Factory Defaults', path: 'oxytrend/service/defaults.html',   ready: false, clip: false },
        { title: 'HW Info',               path: 'oxytrend/service/hw-info.html',    ready: false, clip: false }
      ]
    }
  ],
  extra: {
    title: 'Reference', items: [
      { title: 'Getting into the menu', path: 'oxytrend/menu-access.html', ready: false, clip: true  },
      { title: 'Sensor cells',          path: 'oxytrend/cells.html',       ready: false, clip: false },
      { title: 'Electrical connections',path: 'oxytrend/wiring.html',      ready: false, clip: false }
    ]
  }
};

(function () {
  var body = document.body;
  var root = body.getAttribute('data-root') || '.';
  var here = body.getAttribute('data-page') || '';
  var url = function (p) { return root + '/' + p; };

  /* ---------- sidebar ---------- */
  var side = document.getElementById('sidebar');
  if (side) {
    var html = '';
    var link = function (it, cls) {
      var on = (it.path === here);
      var tag = it.ready ? '' : ' <span class="soon">soon</span>';
      if (it.ready || on) {
        return '<a class="' + cls + (on ? ' here' : '') + '" href="' + url(it.path) + '">' +
               it.title + (it.ready ? '' : tag) + '</a>';
      }
      return '<a class="' + cls + '" href="' + url(it.path) + '">' + it.title + tag + '</a>';
    };

    html += '<span class="lbl">' + NAV.product + '</span>';
    html += link({ title: 'Overview', path: NAV.home, ready: true }, '');

    NAV.groups.forEach(function (gr) {
      html += '<span class="lbl">' + gr.title + '</span>';
      gr.items.forEach(function (it) { html += link(it, 'sub'); });
    });

    if (NAV.extra) {
      html += '<span class="lbl">' + NAV.extra.title + '</span>';
      NAV.extra.items.forEach(function (it) { html += link(it, 'sub'); });
    }
    side.innerHTML = html;
  }

  /* ---------- mobile sidebar toggle ---------- */
  var tg = document.getElementById('navtoggle');
  if (tg && side) {
    tg.addEventListener('click', function () { side.classList.toggle('open'); });
  }

  /* ---------- page toolbar: copy link + download ---------- */
  var tools = document.getElementById('tools');
  if (tools) {
    var ICON_LINK = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round"><path d="M10 13a5 5 0 0 0 7 0l3-3a5 5 0 0 0-7-7l-1 1"/><path d="M14 11a5 5 0 0 0-7 0l-3 3a5 5 0 0 0 7 7l1-1"/></svg>';
    var ICON_DOWN = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3v12"/><path d="M7 11l5 5 5-5"/><path d="M4 20h16"/></svg>';

    var bCopy = document.createElement('button');
    bCopy.type = 'button';
    bCopy.innerHTML = ICON_LINK + '<span>Copy link</span>';
    bCopy.addEventListener('click', function () {
      var text = location.href.split('#')[0];
      var done = function () {
        bCopy.classList.add('done');
        bCopy.querySelector('span').textContent = 'Link copied';
        setTimeout(function () {
          bCopy.classList.remove('done');
          bCopy.querySelector('span').textContent = 'Copy link';
        }, 2000);
      };
      if (navigator.clipboard && navigator.clipboard.writeText) {
        navigator.clipboard.writeText(text).then(done, fallback);
      } else { fallback(); }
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
    });

    var bDown = document.createElement('button');
    bDown.type = 'button';
    bDown.innerHTML = ICON_DOWN + '<span>Download PDF</span>';
    bDown.addEventListener('click', function () { window.print(); });

    tools.appendChild(bCopy);
    tools.appendChild(bDown);
  }
})();
