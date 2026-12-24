# koreink-website

A small static website for [Kore Ink](https://github.com/fifthQuark/koreink),
a reading environment for e-ink: a Linux desktop for e-readers and e-ink tablets.

Kore Ink is at milestone M0, so nothing runs on a device yet. The pictures on the
site are concept mockups of the planned shell, drawn from the design documents in
the main repository. Replace them with real screenshots (`scripts/shot.sh`) as the
shell lands.

## Structure

    index.html      the page
    styles.css      styles
    assets/         SVG mockups: library, reader, settings, inkmap

No build step, no JavaScript. Plain HTML and CSS.

## Publishing

Enable GitHub Pages on this repository (Settings, Pages, deploy from the `main`
branch root) and the site goes live at the repository's Pages URL. The repository
must be public for Pages on the free plan.
