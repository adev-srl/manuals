# Rebuilding things

Run these from the repository root, in this order, whenever pages change.

| What | Command | When |
|---|---|---|
| Search index | `perl tools\build-search-index.pl` | Any page text changed |
| Animations | `powershell -ExecutionPolicy Bypass -File tools\gifgen.ps1 -Scene tools\scenes\<name>.txt -Out assets\media\oxytrend-<name>.gif` | A scene file changed |
| Page PDFs | start `tools\serve.ps1`, then `powershell -ExecutionPolicy Bypass -File tools\build-pdf.ps1` | Any page changed |
| Canonical + og:image | `perl tools\set-canonical.pl` | A page was added |

Then `git add -A`, commit and push. Cloudflare Pages rebuilds on its own,
usually within a minute, though a push carrying all the PDFs takes longer.

## Two traps in this toolchain

**`gifgen.ps1` must stay pure ASCII.** Windows PowerShell 5.1 reads a `.ps1`
without a BOM as ANSI, so a UTF-8 character in the source arrives mangled.
The degree sign and the list arrows are written as `°`, `▲` and
`▼` for exactly this reason. Check with:

    powershell -Command "if ((Get-Content tools\gifgen.ps1 -Raw) -match '[^\x00-\x7F]') { 'NON-ASCII FOUND' } else { 'clean' }"

**A wrong address no longer answers 200.** `404.html` exists, so Cloudflare
stops falling back to the home page. Do not delete it: without it, every
mistyped link silently looks like the home page and no check based on HTTP
status codes can find a broken link.
