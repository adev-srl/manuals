# Builds one PDF per page into assets\pdf, so the Download button hands over
# a real file instead of opening the browser print dialog.
#
# Needs the local preview server running on 127.0.0.1:8788, because the pages
# are printed through it: over file:// the fonts and the search index do not
# load the same way.
#
#   powershell -File tools\build-pdf.ps1
param([string]$Base = 'http://127.0.0.1:8788', [switch]$Quiet)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$pdfDir = Join-Path $root 'assets\pdf'
if (-not (Test-Path $pdfDir)) { New-Item -ItemType Directory -Path $pdfDir | Out-Null }

$chrome = @(
  'C:\Program Files\Google\Chrome\Application\chrome.exe',
  'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe',
  'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
  'C:\Program Files\Microsoft\Edge\Application\msedge.exe'
) | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $chrome) { throw 'No Chrome or Edge found to print with.' }

# every page except the 404 and the redirect stubs
$pages = Get-ChildItem -Path $root -Filter *.html -Recurse |
  Where-Object { $_.FullName -notmatch '\\(\.git|assets|tools)\\' -and $_.Name -ne '404.html' } |
  Where-Object { (Get-Content $_.FullName -Raw) -notmatch 'http-equiv="refresh"' } |
  Sort-Object FullName

$total = 0
foreach ($p in $pages) {
  $rel = $p.FullName.Substring($root.Length + 1).Replace('\', '/')
  $slug = $rel -replace '\.html$', '' -replace '(^|/)index$', '' -replace '/', '-'
  if ([string]::IsNullOrEmpty($slug)) { $slug = 'index' }
  $out = Join-Path $pdfDir "$slug.pdf"

  # Chrome reports progress on stderr. In Windows PowerShell 5.1 a redirected
  # native stderr becomes an ErrorRecord and, with ErrorActionPreference Stop,
  # a terminating error even on success, so it is left alone and the result is
  # judged by whether the file appeared.
  $ErrorActionPreference = "Continue"
  & $chrome --headless=new --disable-gpu --no-sandbox --no-pdf-header-footer `
            --run-all-compositor-stages-before-draw --virtual-time-budget=12000 `
            --print-to-pdf="$out" "$Base/$rel" | Out-Null
  $ErrorActionPreference = "Stop"

  if (Test-Path $out) {
    $kb = [int]((Get-Item $out).Length / 1KB); $total += (Get-Item $out).Length
    if (-not $Quiet) { "{0,-42} {1,5} KB" -f "$slug.pdf", $kb }
  } else {
    Write-Warning "FALLITO: $rel"
  }
}
"";"{0} PDF, {1} KB in totale" -f $pages.Count, [int]($total / 1KB)
