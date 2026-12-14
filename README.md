# ArnBrowser releases

Download files for ArnBrowser: the Manager and the browser engines for
Windows x64, macOS arm64, Linux x64 and Linux arm64.

There is no source code here. The ArnBrowser Manager finds and installs
updates by itself; every file listed by the Manager is checked against a
signed version list (sha256 and size) before it is used.

## Version lists

The signed version lists the Manager reads are served from this repository by
GitHub Pages (`https://mauraiz55.github.io/arnbrowser-releases/`):
`manager/stable*.json` and `engine/stable-<platform>.json`, each with its
`.sig`. Each list and its signature change together in one commit.
