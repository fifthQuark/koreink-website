# koreink-website

A small static website for [Kore Ink](https://github.com/fifthQuark/koreink),
a reading environment for e-ink: a Linux desktop for e-readers and e-ink tablets.

Kore Ink's version 1 is complete and merged, tagged `v1-canary` until it has run on a
real device. The pictures on the site are still concept mockups of the shell, drawn
from the design documents in the main repository; replace them with real screenshots
(`scripts/shot.sh`) when they exist.

## Structure

    index.html      the page
    styles.css      styles
    assets/         SVG mockups: library, reader, settings, inkmap

No build step, no JavaScript. Plain HTML and CSS.

## Publishing

Enable GitHub Pages on this repository (Settings, Pages, deploy from the `main`
branch root) and the site goes live at the repository's Pages URL. The repository
must be public for Pages on the free plan.
