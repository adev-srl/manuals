#!/usr/bin/env bash
# Generates the page skeleton for the OxyTrend manual.
# Re-running it only creates files that do not exist yet, so edited pages are never overwritten.
# Usage:  bash build-pages.sh            (create missing pages)
#         bash build-pages.sh --force    (recreate every placeholder - destroys hand edits)

set -euo pipefail
cd "$(dirname "$0")"
FORCE="${1:-}"

HEAD_TPL() {
  local root="$1" title="$2" desc="$3" page="$4"
  cat <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${title} — OxyTrend — ADEV</title>
<meta name="description" content="${desc}">
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Archivo:wght@500;600;700&family=IBM+Plex+Mono:wght@400;500;600&family=IBM+Plex+Sans:wght@400;500;600&display=swap" rel="stylesheet">
<link rel="stylesheet" href="${root}/assets/css/site.css">
</head>
<body data-root="${root}" data-page="${page}">

<header class="masthead">
  <div class="in">
    <a class="brand" href="${root}/"><span class="mark">ADEV</span><span class="sub">Instruction manuals</span></a>
    <span class="prod">OxyTrend</span>
    <button class="navtoggle" id="navtoggle" type="button">Menu</button>
  </div>
</header>

<div class="shell">
  <nav class="sidebar" id="sidebar"></nav>
  <div class="content">
EOF
}

FOOT_TPL() {
  local root="$1"
  cat <<EOF
  </div>
</div>

<footer>
  <div class="in">
    <span>ADEV srl — gas analysis instrumentation</span>
    <span>Technical support: <a href="mailto:lorenzo.novati@adev.it">lorenzo.novati@adev.it</a></span>
    <span class="sp">Based on user manual mnOxyTrend rel. 2.4. These pages do not replace the official manual.</span>
  </div>
</footer>

<script src="${root}/assets/js/site.js"></script>
</body>
</html>
EOF
}

# placeholder page: out | root | page-key | section title | section path | eyebrow | title | lede | clip?
make_stub() {
  local out="$1" root="$2" page="$3" sect="$4" sectpath="$5" eyebrow="$6" title="$7" lede="$8" clip="$9"
  if [ -f "$out" ] && [ "$FORCE" != "--force" ]; then echo "keep   $out"; return; fi
  mkdir -p "$(dirname "$out")"
  {
    HEAD_TPL "$root" "$title" "$lede" "$page"
    cat <<EOF
    <div class="topbar">
      <div class="crumbs"><a href="${root}/">Products</a><i>/</i><a href="${root}/oxytrend/">OxyTrend</a><i>/</i><a href="${root}/${sectpath}">${sect}</a><i>/</i>${title}</div>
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
          <div class="note info">
            <div class="tag">In preparation</div>
            <h4>This page is not written yet</h4>
            <p>The procedure is covered in the official user manual. This page will carry the step-by-step version$( [ "$clip" = "yes" ] && printf ', with a short animation of the instrument,' ) as soon as it is ready.</p>
            <p>For the moment, please refer to user manual mnOxyTrend rel. 2.4, or contact technical support.</p>
          </div>
          <p><a href="${root}/${sectpath}">Back to ${sect}</a></p>
        </section>
      </main>
    </div>
EOF
    FOOT_TPL "$root"
  } > "$out"
  echo "write  $out"
}

# ---------------- Calibration ----------------
make_stub oxytrend/calibration/zero.html   ../.. oxytrend/calibration/zero.html   Calibration oxytrend/calibration/ "Calibration" "Zero Calibration" "When a zero calibration is justified, how to prepare for it, and how to carry it out without making the reading worse." yes
make_stub oxytrend/calibration/span.html   ../.. oxytrend/calibration/span.html   Calibration oxytrend/calibration/ "Calibration" "Span Calibration" "Setting the reading against a known span gas, and what to do when the instrument refuses the calibration." yes
make_stub oxytrend/calibration/life.html   ../.. oxytrend/calibration/life.html   Calibration oxytrend/calibration/ "Calibration" "Sensor Life" "Reading the remaining life of the electrochemical cell and deciding when to order a replacement." no
make_stub oxytrend/calibration/frozen.html ../.. oxytrend/calibration/frozen.html Calibration oxytrend/calibration/ "Calibration" "Frozen Output in CAL" "Whether the 4-20 mA output stays live or holds its last value while you are inside the calibration menu." no

# ---------------- Display ----------------
make_stub oxytrend/display/mode.html     ../.. oxytrend/display/mode.html     Display oxytrend/display/ "Display" "Display Mode" "Choosing what the measurement page shows." no
make_stub oxytrend/display/range.html    ../.. oxytrend/display/range.html    Display oxytrend/display/ "Display" "O2 Range Display" "Showing the reading in ppm, in percent, or letting the instrument switch automatically." yes
make_stub oxytrend/display/temp.html     ../.. oxytrend/display/temp.html     Display oxytrend/display/ "Display" "Temp. Meas. Unit" "Switching the temperature indication between Celsius and Fahrenheit." no
make_stub oxytrend/display/contrast.html ../.. oxytrend/display/contrast.html Display oxytrend/display/ "Display" "Adjust Contrast" "Correcting a display that has become hard to read, often after a large temperature change." no

# ---------------- mA Output ----------------
make_stub oxytrend/ma-output/output-error.html     ../.. oxytrend/ma-output/output-error.html     "mA Output" oxytrend/ma-output/ "4-20 mA output" "mA Output Error" "What the output current does when the reading leaves the range or the instrument faults, and why NAMUR NE43 is the factory setting." no
make_stub oxytrend/ma-output/custom-range.html     ../.. oxytrend/ma-output/custom-range.html     "mA Output" oxytrend/ma-output/ "4-20 mA output" "Custom Range" "Defining your own start and end of scale, and activating it afterwards." yes
make_stub oxytrend/ma-output/manual-output.html    ../.. oxytrend/ma-output/manual-output.html    "mA Output" oxytrend/ma-output/ "4-20 mA output" "Manual Output" "Forcing a fixed current to check the loop and the receiving system, and how to get back out of it." yes
make_stub oxytrend/ma-output/automatic-output.html ../.. oxytrend/ma-output/automatic-output.html "mA Output" oxytrend/ma-output/ "4-20 mA output" "Automatic Output" "Returning the output to following the measurement. The single most common cause of an output that does not match the reading." no

# ---------------- Settings ----------------
make_stub oxytrend/settings/alarms.html   ../.. oxytrend/settings/alarms.html   Settings oxytrend/settings/ "Settings" "Alarms" "Setting the alarm thresholds and reading the alarm letters shown on the measurement page." yes
make_stub oxytrend/settings/language.html ../.. oxytrend/settings/language.html Settings oxytrend/settings/ "Settings" "Language" "Changing the menu language." no
make_stub oxytrend/settings/damping.html  ../.. oxytrend/settings/damping.html  Settings oxytrend/settings/ "Settings" "Damping" "Smoothing a noisy reading without hiding a real change in the process." no
make_stub oxytrend/settings/modbus.html   ../.. oxytrend/settings/modbus.html   Settings oxytrend/settings/ "Settings" "ModBUS" "Serial address, speed and parity for RS485 ModBus RTU." yes

# ---------------- Service ----------------
make_stub oxytrend/service/diagnostic.html   ../.. oxytrend/service/diagnostic.html   Service oxytrend/service/ "Service" "Diagnostic" "The page to photograph before calling support: cell current, temperature and output in microamps." yes
make_stub oxytrend/service/sensor-type.html  ../.. oxytrend/service/sensor-type.html  Service oxytrend/service/ "Service" "Sensor Type" "Telling the instrument which cell is fitted. Get this wrong and every reading is wrong." yes
make_stub oxytrend/service/force-output.html ../.. oxytrend/service/force-output.html Service oxytrend/service/ "Service" "Force Output" "Driving the analogue output to a chosen value for loop checking." no
make_stub oxytrend/service/defaults.html     ../.. oxytrend/service/defaults.html     Service oxytrend/service/ "Service" "Load Factory Defaults" "Returning the instrument to its factory configuration, and what you lose by doing it." no
make_stub oxytrend/service/hw-info.html      ../.. oxytrend/service/hw-info.html      Service oxytrend/service/ "Service" "HW Info" "Firmware and hardware revision, the first thing support will ask for." no

# ---------------- Reference (not menu items) ----------------
make_stub oxytrend/menu-access.html ".." oxytrend/menu-access.html Reference "oxytrend/" "Getting started" "Getting into the menu" "The DOWN - LEFT - RIGHT entry sequence, the optical keys, and how to move around without opening the housing." yes
make_stub oxytrend/cells.html       ".." oxytrend/cells.html       Reference "oxytrend/" "Reference" "Sensor cells" "Which cell suits which application, the minimum range each one supports, and expected life." no
make_stub oxytrend/wiring.html      ".." oxytrend/wiring.html      Reference "oxytrend/" "Reference" "Electrical connections" "The three wiring modes, terminal assignments and the maximum load resistance." no

echo "done."
