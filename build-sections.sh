#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
ROOT="../.."

emit() {
  local dir="$1" key="$2" eyebrow="$3" title="$4" lede="$5" body="$6"
  mkdir -p "$dir"
  cat > "$dir/index.html" <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${title} — OxyTrend — ADEV</title>
<meta name="description" content="${lede}">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Archivo:wght@500;600;700&family=IBM+Plex+Mono:wght@400;500;600&family=IBM+Plex+Sans:wght@400;500;600&display=swap" rel="stylesheet">
<link rel="stylesheet" href="${ROOT}/assets/css/site.css">
</head>
<body data-root="${ROOT}" data-page="${key}">

<header class="masthead">
  <div class="in">
    <a class="brand" href="${ROOT}/"><span class="mark">ADEV</span><span class="sub">Instruction manuals</span></a>
    <span class="prod">OxyTrend</span>
    <button class="navtoggle" id="navtoggle" type="button">Menu</button>
  </div>
</header>

<div class="shell">
  <nav class="sidebar" id="sidebar"></nav>
  <div class="content">
    <div class="topbar">
      <div class="crumbs"><a href="${ROOT}/">Products</a><i>/</i><a href="${ROOT}/oxytrend/">OxyTrend</a><i>/</i>${title}</div>
      <div class="tools" id="tools"></div>
    </div>

    <div class="inner">
      <div class="hero">
        <div class="eyebrow">${eyebrow}</div>
        <h1>${title}</h1>
        <p>${lede}</p>
      </div>

      <main>
        <section>
          <h2>Menu entries</h2>
          <p class="lede">Exactly the entries you see on the instrument, in the same order.</p>
          <ul class="menu">
${body}
          </ul>
        </section>
      </main>
    </div>
  </div>
</div>

<footer>
  <div class="in">
    <span>ADEV srl — gas analysis instrumentation</span>
    <span>Technical support: <a href="mailto:lorenzo.novati@adev.it">lorenzo.novati@adev.it</a></span>
    <span class="sp">Based on user manual mnOxyTrend rel. 2.4. These pages do not replace the official manual.</span>
  </div>
</footer>

<script src="${ROOT}/assets/js/site.js"></script>
</body>
</html>
EOF
  echo "write  $dir/index.html"
}

row() { # file | name | desc | ready
  local f="$1" n="$2" d="$3" r="$4"
  local tag='<span class="tag">In preparation</span>'
  [ "$r" = "yes" ] && tag='<span class="tag ready">Available</span>'
  printf '            <li><a href="%s"><span class="nm">%s</span><span class="ds">%s</span>%s</a></li>\n' "$f" "$n" "$d" "$tag"
}

B=$(
row zero.html   "Zero Calibration"     "Almost never needed, and harmful if done too early. Read this before touching it." no
row span.html   "Span Calibration"     "The routine one: set the reading against a known span gas." no
row life.html   "Sensor Life"          "How much life the cell has left." no
row frozen.html "Frozen Output in CAL" "Whether the 4-20 mA output stays live while you calibrate." no
)
emit oxytrend/calibration oxytrend/calibration/ "Calibration" "Calibration" "Four entries. In practice you will use Span Calibration regularly, Zero Calibration almost never." "$B"

B=$(
row mode.html     "Display Mode"     "What the measurement page shows." no
row range.html    "O2 Range Display" "ppm, percent, or automatic switching." no
row temp.html     "Temp. Meas. Unit" "Celsius or Fahrenheit." no
row contrast.html "Adjust Contrast"  "For a display gone faint, usually after a temperature swing." no
)
emit oxytrend/display oxytrend/display/ "Display" "Display" "How the reading is presented on screen. None of these settings changes the 4-20 mA output." "$B"

B=$(
row output-range.html     "mA Output Range"  "Pick one of the 19 ranges the output is scaled on." yes
row output-error.html     "mA Output Error"  "What the current does out of range or on a fault. NAMUR NE43 by default." no
row custom-range.html     "Custom Range"     "Define your own start and end of scale." no
row manual-output.html    "Manual Output"    "Force a fixed current to test the loop." no
row automatic-output.html "Automatic Output" "Put the output back on the measurement." no
)
emit oxytrend/ma-output oxytrend/ma-output/ "4-20 mA output" "mA Output" "Everything that decides what current leaves the transmitter. Most field complaints about wrong readings start here, not in the sensor." "$B"

B=$(
row alarms.html   "Alarms"   "Thresholds, and the letters that appear on the measurement page." no
row language.html "Language" "Menu language." no
row damping.html  "Damping"  "Smoothing a noisy reading." no
row modbus.html   "ModBUS"   "Address, speed and parity for RS485." no
)
emit oxytrend/settings oxytrend/settings/ "Settings" "Settings" "Alarms, language, damping and the serial interface." "$B"

B=$(
row diagnostic.html   "Diagnostic"            "Cell current, temperature and output in microamps. Photograph this before calling support." no
row sensor-type.html  "Sensor Type"           "Which cell is fitted. Must match the hardware." no
row force-output.html "Force Output"          "Drive the output to a chosen value." no
row defaults.html     "Load Factory Defaults" "Back to factory configuration." no
row hw-info.html      "HW Info"               "Firmware and hardware revision." no
)
emit oxytrend/service oxytrend/service/ "Service" "Service" "Diagnosis and commissioning. Read Diagnostic first when something looks wrong." "$B"
echo done.
