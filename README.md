# koreink-website

The files behind koreink.org for [Kore Ink](https://github.com/fifthQuark/koreink), a reading
environment for e-ink: a Linux desktop for e-readers and e-ink tablets.

For now koreink.org is only a file host, with no pages of its own: the install script, the
package repositories and the update files.

## What is here

    install.sh      the install script: adds the Alpine or Debian repository and installs Kore Ink
    CNAME           koreink.org, for GitHub Pages

`install.sh` is a template: it holds `@SITE_URL@`, `@NORMAL_URL@`, `@APK_KEY_NAME@`, `@APK_KEY_SHA256@`,
`@DEB_KEY_SHA256@`, `@ALPINE_RELEASE@` and `@DEB_SUITE@`, which are filled in when the site
is built, because the keys' checksums are known only then. An unfilled copy refuses to run.

Once published, it is used as:

    curl -fsSL https://koreink.org/install.sh | sh

## Building and publishing

koreink.org is built by the **Release** workflow of the koreink repository
(`scripts/release/site.sh`, D90 in its `docs/00-decisions.md`). It copies this repository,
fills in `install.sh`, and adds the files the site serves:

    alpine/v3.24/<arch>/     the Alpine repository (signed APKINDEX.tar.gz and .apk files)
    debian/                  the apt repository (dists/forky/InRelease, pool/main/*.deb)
    <key>.rsa.pub            the RSA key for the Alpine repository and the updates
    koreink.gpg              the apt repository's key
    updates/index.toml       the signed list of updates that Settings > Update Kore Ink reads, beside
    updates/*.zip            Kore Ink's and Kore Ink Reader's update files
    index.html               a plain list of every file, since GitHub Pages lists no folders

koreink.org has two update channels (D97). The normal one is the site's top; the testing one,
built with the workflow's **channel** set to `testing`, is a second copy of the same layout under
`testing/`, with its own `install.sh` (`curl -fsSL https://koreink.org/testing/install.sh | sh`)
that adds the testing repository and the normal one, so the newest of both is installed.

With **publish** ticked, the workflow replaces this repository's `pages` branch with the
built site, keeping the other channel's files (koreink's `scripts/release/pages.sh`), as one commit, so old releases' packages do not pile up in the history; `main`
keeps the sources. To serve it, make this repository public and set Settings > Pages to
deploy from the `pages` branch root, with `koreink.org` as the custom domain. The workflow
needs the `WEBSITE_TOKEN` secret in the koreink repository: a token that can push here.

## License

Licensed under either of

- Apache License, Version 2.0 (`LICENSE-APACHE` or <https://www.apache.org/licenses/LICENSE-2.0>)
- MIT license (`LICENSE-MIT` or <https://opensource.org/licenses/MIT>)

at your option, as Kore Ink is. The license does not cover the name. "Kore Ink" stays with the project;
forks should use another name.
