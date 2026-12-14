# ArnBrowser releases

Download files for ArnBrowser: the Manager and the browser engines for
Windows x64, macOS arm64, Linux x64 and Linux arm64.

There is no source code here. The ArnBrowser Manager finds and installs
updates by itself; every file listed by the Manager is checked against a
signed version list (sha256 and size) before it is used.

## Download the Manager

Download page (always the newest version):
**https://mauraiz55.github.io/arnbrowser-releases/**

Short links that always open the newest file, so they never need changing:

| Computer | Link |
|---|---|
| Windows x64 (installer) | https://mauraiz55.github.io/arnbrowser-releases/download/windows/ |
| Linux x64 (.deb) | https://mauraiz55.github.io/arnbrowser-releases/download/linux-x64/ |
| Linux arm64 (.deb) | https://mauraiz55.github.io/arnbrowser-releases/download/linux-arm64/ |
| macOS, Apple silicon | run the command below in Terminal |

macOS (installs into Applications and starts it, without the Gatekeeper
"not opened" warning):

```bash
curl -fsSL https://mauraiz55.github.io/arnbrowser-releases/install/macos.sh | bash
```

On Linux install the .deb with `sudo apt install ./<file>.deb`. After the
first install the Manager updates itself and downloads the browser engine by
itself. Every file is also listed under
[Releases](https://github.com/mauraiz55/arnbrowser-releases/releases).

## Version lists

The signed version lists the Manager reads are served from this repository by
GitHub Pages (`https://mauraiz55.github.io/arnbrowser-releases/`):
`manager/stable*.json` and `engine/stable-<platform>.json`, each with its
`.sig`. Each list and its signature change together in one commit.
