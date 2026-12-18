# Serves the site on http://127.0.0.1:8788 for local checking, and for
# tools\build-pdf.ps1, which prints the pages through it.
#
#   powershell -ExecutionPolicy Bypass -File tools\serve.ps1
#
# Stops with Ctrl+C, or on its own after the number of minutes given.
param([int]$Port = 8788, [int]$Minutes = 30)

$root = Split-Path -Parent $PSScriptRoot
$types = @{
  '.html'='text/html; charset=utf-8'; '.css'='text/css; charset=utf-8'
  '.js'='application/javascript; charset=utf-8'; '.json'='application/json; charset=utf-8'
  '.png'='image/png'; '.jpg'='image/jpeg'; '.jpeg'='image/jpeg'; '.gif'='image/gif'
  '.svg'='image/svg+xml'; '.pdf'='application/pdf'; '.txt'='text/plain; charset=utf-8'
  '.ico'='image/x-icon'; '.woff2'='font/woff2'
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://127.0.0.1:$Port/")
$listener.Start()
Write-Output "serving $root on http://127.0.0.1:$Port/  (stops after $Minutes min)"
$until = (Get-Date).AddMinutes($Minutes)

try {
  while ($listener.IsListening -and (Get-Date) -lt $until) {
    $ctx = $listener.GetContext()
    $rel = [uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
    if ($rel -eq '') { $rel = 'index.html' }
    $path = Join-Path $root ($rel -replace '/', '\')
    if (Test-Path $path -PathType Container) { $path = Join-Path $path 'index.html' }
    # match what Cloudflare Pages does: /foo also serves foo.html
    if (-not (Test-Path $path) -and (Test-Path "$path.html")) { $path = "$path.html" }

    if (Test-Path $path -PathType Leaf) {
      $bytes = [System.IO.File]::ReadAllBytes($path)
      $ext = [System.IO.Path]::GetExtension($path).ToLower()
      $ctx.Response.ContentType = if ($types.ContainsKey($ext)) { $types[$ext] } else { 'application/octet-stream' }
      $ctx.Response.StatusCode = 200
    } else {
      $nf = Join-Path $root '404.html'
      $bytes = if (Test-Path $nf) { [System.IO.File]::ReadAllBytes($nf) } else { [Text.Encoding]::UTF8.GetBytes('not found') }
      $ctx.Response.ContentType = 'text/html; charset=utf-8'
      $ctx.Response.StatusCode = 404
    }
    $ctx.Response.ContentLength64 = $bytes.Length
    $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    $ctx.Response.OutputStream.Close()
  }
} finally { $listener.Stop(); $listener.Close(); Write-Output 'stopped' }
