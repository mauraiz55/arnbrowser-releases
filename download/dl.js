// Shared by the download pages. Reads the signed Manager lists served next to
// this file (GitHub Pages), so the links always name the current version.
// Only GitHub Release URLs of this repository are ever linked or opened.
(function () {
  "use strict";
  var RELEASES = "https://github.com/mauraiz55/arnbrowser-releases/releases/download/";
  var PLATFORMS = {
    windows: { list: "manager/stable.json", name: "Windows x64", file: "installer" },
    "linux-x64": { list: "manager/stable-linux64.json", name: "Linux x64", file: "installer" },
    "linux-arm64": { list: "manager/stable-linuxarm64.json", name: "Linux arm64", file: "installer" },
    mac: { list: "manager/stable-macarm64.json", name: "macOS (Apple silicon)", file: "package" }
  };
  var root = document.documentElement.getAttribute("data-root") || "./";

  function safe(entry) {
    return entry && typeof entry.url === "string" && entry.url.indexOf(RELEASES) === 0 ? entry : null;
  }

  function load(key) {
    var p = PLATFORMS[key];
    return fetch(root + p.list, { cache: "no-store" })
      .then(function (r) {
        if (!r.ok) throw new Error("HTTP " + r.status);
        return r.json();
      })
      .then(function (m) {
        return {
          key: key,
          name: p.name,
          version: String(m.version || ""),
          main: safe(m[p.file]),
          program: p.file === "installer" ? safe(m.package) : null
        };
      });
  }

  function mb(n) {
    return typeof n === "number" ? " (" + (n / 1048576).toFixed(1) + " MB)" : "";
  }

  function fileName(url) {
    return decodeURIComponent(url.substring(url.lastIndexOf("/") + 1));
  }

  window.ArnDownload = {
    load: load,
    platforms: PLATFORMS,
    mb: mb,
    fileName: fileName,
    // Short link pages: open the current file for one platform.
    redirect: function (key, fallback) {
      load(key)
        .then(function (d) {
          if (!d.main) throw new Error("no file");
          location.replace(d.main.url);
        })
        .catch(function () {
          location.replace(fallback);
        });
    }
  };
})();
