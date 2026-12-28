# koreink-website

A small static website for [Kore Ink](https://github.com/fifthQuark/koreink),
a reading environment for e-ink: a Linux desktop for e-readers and e-ink tablets.

Kore Ink's version 1 is complete and merged, tagged `v1-canary` until it has run on a
real device. The pictures on the site are still concept mockups of the shell, drawn
from the design documents in the main repository; replace them with real screenshots
(`scripts/shot.sh`) when they exist.

## Structure

    index.html      the page
    install.html    how to install, with the script and by hand
    install.sh      the install script: adds the Alpine or Debian repository and installs Kore Ink
    styles.css      styles
    assets/         SVG mockups: library, reader, settings, inkmap
    CNAME           koreink.org, for GitHub Pages

No JavaScript. Plain HTML and CSS, and one POSIX shell script.

`install.sh`, `install.html` and `index.html` are templates: they hold `@SITE_URL@`,
`@APK_KEY_NAME@`, `@APK_KEY_SHA256@`, `@DEB_KEY_SHA256@`, `@ALPINE_RELEASE@` and
`@DEB_SUITE@`, which are filled in when the site is built, because the keys' checksums
are known only then. An unfilled `install.sh` refuses to run.

## Building and publishing

koreink.org is built by the **Release** workflow of the koreink repository
(`scripts/release/site.sh`, D90 in its `docs/00-decisions.md`). It copies this
repository, fills in the templates, and adds what the site serves beside the pages:

    alpine/v3.24/<arch>/     the Alpine repository (signed APKINDEX.tar.gz and .apk files)
    debian/                  the apt repository (dists/forky/InRelease, pool/main/*.deb)
    <key>.rsa.pub            the RSA key for the Alpine repository and the updates
    koreink.gpg              the apt repository's key
    updates/index.toml       the signed list of updates that Settings > About reads, beside
    updates/*.zip            Kore Ink's and Kore Ink Reader's update files

With **publish** ticked, the workflow replaces this repository's `pages` branch with the
built site, as one commit, so old releases' packages do not pile up in the history; `main`
keeps the sources. To serve it, make this repository public and set Settings > Pages to
deploy from the `pages` branch root, with `koreink.org` as the custom domain. The workflow
needs the `WEBSITE_TOKEN` secret in the koreink repository: a token that can push here.
