# ADEV — instruction manuals

Customer-facing instruction pages for ADEV gas analysis instrumentation.
Plain static HTML, no build step, published with GitHub Pages.

## Structure

```
index.html                  ADEV landing page, one card per product
oxytrend/
  index.html                OxyTrend manual home, one card per procedure
  ma-output-range.html      Procedure page
assets/
  css/site.css              Shared stylesheet for every page
  media/*.gif               Animations, one per procedure
.nojekyll                   Serve files as-is, no Jekyll processing
```

## Adding a procedure page

1. Copy `oxytrend/ma-output-range.html` and edit the content.
2. Drop the animation in `assets/media/`.
3. Add a card to `oxytrend/index.html` and change its tag from
   `<span class="tag soon">In preparation</span>` to
   `<span class="tag ready">Available</span>`.

No class names need to be invented: the stylesheet already provides
`.card`, `ol.steps`, `.note` (`crit` / `warn` / `info` / `ok`), `kbd`,
`.path`, `figure.clip` and tables.

## Adding a product

Create a folder next to `oxytrend/`, copy its `index.html` as a starting
point, and add a card to the root `index.html`.

## Publishing

Repository Settings → Pages → Build and deployment → Deploy from a branch →
`main` / `(root)`.

## Sources

Content is drawn from the official documentation (user manual
mnOxyTrend rel. 2.4 and the OxyTrend data sheet). These pages summarise
the manuals and do not replace them.
