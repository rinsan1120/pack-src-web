$ErrorActionPreference = "Stop"

$indexPath = Join-Path $PSScriptRoot "index.html"
$readmePath = Join-Path $PSScriptRoot "README.md"

if (-not (Test-Path $indexPath)) {
    throw "index.html not found."
}

$rawHtml = @'
<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>pack-src web \u2014 \u30bd\u30fc\u30b9\u3092\u30ec\u30d3\u30e5\u30fc\u7528\u30c6\u30ad\u30b9\u30c8\u306b\u307e\u3068\u3081\u308b</title>
<style>
  :root { color-scheme: light dark; }
  body { font-family: system-ui, -apple-system, "Segoe UI", sans-serif; margin: 0; }
  main { max-width: 760px; margin: 0 auto; padding: 24px 16px 48px; }
  h1 { font-size: 20px; margin: 0 0 4px; }
  .sub { opacity: .75; font-size: 13px; margin: 0 0 20px; line-height: 1.6; }
  fieldset { border: 1px solid #8884; border-radius: 8px; margin: 0 0 16px; padding: 12px 14px; }
  legend { font-size: 13px; padding: 0 6px; }
  label { display: block; font-size: 13px; margin: 8px 0 2px; }
  input[type="text"], input[type="number"] {
    width: 100%; box-sizing: border-box; padding: 6px 8px; font-size: 14px;
    border: 1px solid #8886; border-radius: 6px; background: transparent; color: inherit;
  }
  .row { display: flex; gap: 12px; }
  .row > div { flex: 1; }
  button {
    font-size: 15px; padding: 10px 18px; border-radius: 8px; cursor: pointer;
    border: 1px solid #8886; background: transparent; color: inherit;
  }
  button.primary { background: #2f6fed; border-color: #2f6fed; color: #fff; }
  button.small { font-size: 12px; padding: 5px 10px; border-radius: 6px; }
  button:disabled { opacity: .45; cursor: default; }
  .actions { display: flex; gap: 12px; align-items: center; margin: 16px 0; flex-wrap: wrap; }
  .cond-footer { display: flex; justify-content: space-between; align-items: center; gap: 8px; margin-top: 8px; flex-wrap: wrap; }
  #status { font-size: 14px; line-height: 1.7; white-space: pre-wrap; }
  #fileTree {
    font-family: ui-monospace, Consolas, monospace; font-size: 12px; line-height: 1.7;
    border: 1px solid #8884; border-radius: 8px; padding: 10px 12px;
    max-height: 320px; overflow: auto; margin-top: 8px;
  }
  #fileTree summary { cursor: pointer; }
  #fileTree .tkids { margin-left: 16px; }
  #fileTree input[type="checkbox"] { margin-right: 6px; }
  #fileTree .excl { opacity: .55; }
  #fileTree .badge {
    border: 1px solid currentColor; border-radius: 4px; font-size: 10px;
    padding: 0 4px; margin-left: 6px;
  }
  .note { font-size: 12px; opacity: .7; line-height: 1.6; margin: 0; }
  #dropOverlay {
    position: fixed; inset: 0; z-index: 10; display: none;
    align-items: center; justify-content: center; pointer-events: none;
    background: rgba(47, 111, 237, .12);
  }
  #dropOverlay .box {
    border: 3px dashed #2f6fed; border-radius: 16px; padding: 40px 56px;
    font-size: 20px; background: Canvas; text-align: center; line-height: 1.6;
  }
</style>
</head>
<body>
<main>
  <h1>pack-src web</h1>
  <p class="sub">\u30d5\u30a9\u30eb\u30c0\u3092\u9078\u3076\u304b\u3001\u3053\u306e\u30da\u30fc\u30b8\u3078\u30d5\u30a9\u30eb\u30c0\u3092\u30c9\u30e9\u30c3\u30b0\uff06\u30c9\u30ed\u30c3\u30d7\u3059\u308b\u3068\u3001\u305d\u306e\u4e2d\u306e\u30bd\u30fc\u30b9\u30b3\u30fc\u30c9\u3092\u300c\u30d5\u30a1\u30a4\u30eb\u540d\u898b\u51fa\u3057\u4ed8\u304d\u300d\u306e\u30c6\u30ad\u30b9\u30c8\u306b\u307e\u3068\u3081\u307e\u3059\u3002AI \u306b\u30ed\u30fc\u30ab\u30eb\u306e\u30b3\u30fc\u30c9\u3092\u8aad\u307e\u305b\u308b\u305f\u3081\u306e\u9053\u5177\u3067\u3059\u3002\u51e6\u7406\u306f\u3059\u3079\u3066\u3053\u306e\u30d6\u30e9\u30a6\u30b6\u306e\u4e2d\u3067\u884c\u308f\u308c\u3001\u30d5\u30a1\u30a4\u30eb\u304c\u5916\u90e8\u30b5\u30fc\u30d0\u30fc\u306b\u9001\u3089\u308c\u308b\u3053\u3068\u306f\u3042\u308a\u307e\u305b\u3093\u3002</p>

  <fieldset>
    <legend>\u6761\u4ef6</legend>
    <label for="exts">\u5bfe\u8c61\u306e\u62e1\u5f35\u5b50\uff08\u30ab\u30f3\u30de\u533a\u5207\u308a\uff09</label>
    <input type="text" id="exts">
    <div class="row">
      <div>
        <label for="maxFileKB">1\u30d5\u30a1\u30a4\u30eb\u306e\u4e0a\u9650 (KB)</label>
        <input type="number" id="maxFileKB" value="512" min="1">
      </div>
      <div>
        <label for="maxPartChars">\u5206\u5272\u3059\u308b\u6587\u5b57\u6570\uff08AI\u5411\u3051\u63a8\u5968: 100000\uff09</label>
        <input type="number" id="maxPartChars" value="100000" min="10000" step="10000">
      </div>
    </div>
    <div class="cond-footer">
      <p class="note">.git / build / node_modules \u306a\u3069\u306e\u751f\u6210\u7269\u30d5\u30a9\u30eb\u30c0\u306f\u81ea\u52d5\u3067\u9664\u5916\u3055\u308c\u307e\u3059\u3002\u6761\u4ef6\u306f\u81ea\u52d5\u4fdd\u5b58\u3055\u308c\u307e\u3059\u3002</p>
      <button id="resetOpts" type="button" class="small">\u521d\u671f\u5024\u306b\u623b\u3059</button>
    </div>
  </fieldset>

  <div class="actions">
    <button id="pickDir" class="primary">\u30d5\u30a9\u30eb\u30c0\u3092\u9078\u3076</button>
    <label id="fallbackWrap" style="display:none; margin:0;">
      <span class="note" style="display:block; margin-bottom:4px;">\u3053\u306e\u30d6\u30e9\u30a6\u30b6\u3067\u306f\u3053\u3061\u3089\u304b\u3089\u9078\u3093\u3067\u304f\u3060\u3055\u3044</span>
      <input type="file" id="dirInput" webkitdirectory>
    </label>
    <button id="pack" disabled>\u307e\u3068\u3081\u3066\u30c0\u30a6\u30f3\u30ed\u30fc\u30c9</button>
  </div>

  <div id="status"></div>
  <div id="filePanel" style="display:none;">
    <label for="treeSearch">\u30d5\u30a1\u30a4\u30eb\u4e00\u89a7\uff08\u9664\u5916\u3057\u305f\u3044\u30d5\u30a1\u30a4\u30eb\u3084\u30d5\u30a9\u30eb\u30c0\u306b\u30c1\u30a7\u30c3\u30af\uff09</label>
    <input type="text" id="treeSearch" placeholder="\u30d5\u30a1\u30a4\u30eb\u540d\u3067\u691c\u7d22">
    <div id="fileTree"></div>
    <div class="actions" style="margin:8px 0;">
      <button id="clearExcl" type="button">\u9664\u5916\u767b\u9332\u3092\u3059\u3079\u3066\u89e3\u9664</button>
    </div>
    <p class="note">\u9664\u5916\u767b\u9332\u306f\u3053\u306e\u30d6\u30e9\u30a6\u30b6\u306b\u4fdd\u5b58\u3055\u308c\u3001\u6b21\u56de\u3082\u540c\u3058\u76f8\u5bfe\u30d1\u30b9\u306b\u52b9\u304d\u307e\u3059\u3002\u30d5\u30a9\u30eb\u30c0\u306b\u30c1\u30a7\u30c3\u30af\u3059\u308b\u3068\u914d\u4e0b\u306f\u3059\u3079\u3066\u9664\u5916\u3055\u308c\u3001\u914d\u4e0b\u306e\u30d5\u30a1\u30a4\u30eb\u306f\u30d5\u30a9\u30eb\u30c0\u306e\u30c1\u30a7\u30c3\u30af\u3067\u7ba1\u7406\u3055\u308c\u307e\u3059\u3002</p>
  </div>

  <p class="note" style="margin-top:12px;">\u51fa\u529b\u30d5\u30a1\u30a4\u30eb\u540d\u306f srcpack_\u65e5\u6642_part1.txt \u306e\u5f62\u3067\u3001\u30c0\u30a6\u30f3\u30ed\u30fc\u30c9\u30d5\u30a9\u30eb\u30c0\u306b\u4fdd\u5b58\u3055\u308c\u307e\u3059\u3002\u30d5\u30a1\u30a4\u30eb\u304c\u8907\u6570\u306b\u5206\u5272\u3055\u308c\u305f\u5834\u5408\u306f\u3001\u30d6\u30e9\u30a6\u30b6\u306b\u300c\u8907\u6570\u306e\u30c0\u30a6\u30f3\u30ed\u30fc\u30c9\u300d\u306e\u8a31\u53ef\u3092\u6c42\u3081\u3089\u308c\u308b\u3053\u3068\u304c\u3042\u308a\u307e\u3059\u3002</p>
</main>

<div id="dropOverlay"><div class="box">\u30d5\u30a9\u30eb\u30c0\u3092\u96e2\u3059\u3068\u8aad\u307f\u53d6\u308a\u307e\u3059<br><span style="font-size:13px; opacity:.7;">\u30d5\u30a1\u30a4\u30eb\u5358\u4f53\u306e\u30c9\u30ed\u30c3\u30d7\u3082\u53d7\u3051\u4ed8\u3051\u307e\u3059</span></div></div>

<script>
"use strict";
// === CORE LOGIC START ===
const DEFAULT_EXTS = ["kt","java","xml","gradle","kts","cs","swift","h","m","mm","c","cpp","py","js","ts","tsx","jsx","json","html","css","md","sh","bat","ps1","toml","yaml","yml","properties","shader","hlsl","cginc","glsl","vert","frag","asmdef","uxml","uss","hpp","cc","cmake","txt","dart","cjs","mjs","csproj","plist","pbxproj","xcconfig","xcscheme","xcsettings","xcworkspacedata","storyboard","xib","entitlements","cmd","command","proto","patch","xaml","geojson","pro","csv","psm1","vbs","inf","gitignore","gitattributes"];
const DEFAULT_MAX_FILE_KB = 512;
const DEFAULT_MAX_PART_CHARS = 100000;
const EXCLUDE_DIRS = new Set([".git",".gradle",".idea",".vs","build","bin","obj","node_modules","Library","Temp","Logs","Pods","DerivedData",".cxx","captures"]);
const KNOWN_NAMES = new Set(["cmakelists.txt"]);

function extOf(name) {
  const i = name.lastIndexOf(".");
  return i < 0 ? "" : name.slice(i + 1).toLowerCase();
}

function pathExcluded(relPath) {
  const segs = relPath.split("/");
  for (let i = 0; i < segs.length - 1; i++) {
    if (EXCLUDE_DIRS.has(segs[i])) return true;
  }
  return false;
}

function isManuallyExcluded(relPath, excludedPaths) {
  if (!excludedPaths || excludedPaths.size === 0) return false;
  if (excludedPaths.has(relPath)) return true;
  const segs = relPath.split("/");
  let cur = "";
  for (let i = 0; i < segs.length - 1; i++) {
    cur = cur ? cur + "/" + segs[i] : segs[i];
    if (excludedPaths.has(cur)) return true;
  }
  return false;
}

function filterEntries(entries, opts) {
  const extSet = new Set(opts.exts.map(e => e.trim().replace(/^\./, "").toLowerCase()).filter(Boolean));
  const maxBytes = opts.maxFileKB * 1024;
  const kept = [];
  const listed = [];
  const skipped = { ext: 0, size: 0, excluded: 0, manual: 0 };
  for (const e of entries) {
    if (pathExcluded(e.path)) { skipped.excluded++; continue; }
    const base = e.path.split("/").pop();
    if (!extSet.has(extOf(e.path)) && !KNOWN_NAMES.has(base.toLowerCase())) { skipped.ext++; continue; }
    if (e.size > maxBytes) { skipped.size++; continue; }
    if (/^srcpack_.*\.txt$/.test(base)) { skipped.ext++; continue; }
    listed.push(e);
    if (isManuallyExcluded(e.path, opts.excludedPaths)) { skipped.manual++; continue; }
    kept.push(e);
  }
  const byPath = (a, b) => (a.path < b.path ? -1 : a.path > b.path ? 1 : 0);
  kept.sort(byPath);
  listed.sort(byPath);
  return { kept, listed, skipped };
}

function buildTree(entries) {
  const root = { name: "", path: "", dir: true, children: [], entry: null };
  const dirMap = new Map([["", root]]);
  const ensureDir = path => {
    if (dirMap.has(path)) return dirMap.get(path);
    const parent = ensureDir(path.split("/").slice(0, -1).join("/"));
    const node = { name: path.split("/").pop(), path, dir: true, children: [], entry: null };
    parent.children.push(node);
    dirMap.set(path, node);
    return node;
  };
  for (const e of entries) {
    const segs = e.path.split("/");
    const parent = ensureDir(segs.slice(0, -1).join("/"));
    parent.children.push({ name: segs[segs.length - 1], path: e.path, dir: false, children: [], entry: e });
  }
  const sortRec = node => {
    node.children.sort((a, b) => (a.dir === b.dir ? (a.name < b.name ? -1 : a.name > b.name ? 1 : 0) : a.dir ? -1 : 1));
    node.children.forEach(sortRec);
  };
  sortRec(root);
  return root;
}

function partHeader(rootName, partNo, totalParts, generated, partPaths) {
  const toc = partPaths.map(p => "#   - " + p).join("\n");
  return "# srcpack: " + rootName + " (part " + partNo + "/" + totalParts + ")\n" +
         "# generated: " + generated + "\n" +
         "# root: " + rootName + "\n" +
         "# files (" + partPaths.length + "):\n" +
         toc + "\n\n";
}

function buildParts(rootName, files, opts, generated, stamp) {
  const rawParts = [];
  let curBlocks = [];
  let curPaths = [];
  let curChars = 0;
  let totalChars = 0;

  for (const f of files) {
    const block = "=== " + f.path + " ===\n" + f.text + "\n\n";
    if (curBlocks.length > 0 && curChars + block.length + 500 > opts.maxPartChars) {
      rawParts.push({ blocks: curBlocks, paths: curPaths });
      curBlocks = [];
      curPaths = [];
      curChars = 0;
    }
    curBlocks.push(block);
    curPaths.push(f.path);
    curChars += block.length;
    totalChars += block.length;
  }
  if (curBlocks.length > 0) {
    rawParts.push({ blocks: curBlocks, paths: curPaths });
  }

  const totalParts = rawParts.length;
  const parts = rawParts.map((rp, idx) => {
    const partNo = idx + 1;
    const header = partHeader(rootName, partNo, totalParts, generated, rp.paths);
    return {
      name: "srcpack_" + stamp + "_part" + partNo + ".txt",
      text: header + rp.blocks.join("")
    };
  });
  return { parts, totalChars };
}

function approxTokens(chars) { return Math.round(chars / 3.5); }
// === CORE LOGIC END ===

const $ = id => document.getElementById(id);

const OPTS_KEY = "packsrc.options.v1";
function loadOptions() {
  try {
    const raw = localStorage.getItem(OPTS_KEY);
    if (raw) {
      const saved = JSON.parse(raw);
      $("exts").value = typeof saved.exts === "string" ? saved.exts : DEFAULT_EXTS.join(",");
      $("maxFileKB").value = Number.isFinite(saved.maxFileKB) ? saved.maxFileKB : DEFAULT_MAX_FILE_KB;
      $("maxPartChars").value = Number.isFinite(saved.maxPartChars) ? saved.maxPartChars : DEFAULT_MAX_PART_CHARS;
      return;
    }
  } catch (e) {}
  $("exts").value = DEFAULT_EXTS.join(",");
  $("maxFileKB").value = DEFAULT_MAX_FILE_KB;
  $("maxPartChars").value = DEFAULT_MAX_PART_CHARS;
}

function saveOptions() {
  try {
    localStorage.setItem(OPTS_KEY, JSON.stringify({
      exts: $("exts").value,
      maxFileKB: Math.max(1, parseInt($("maxFileKB").value, 10) || DEFAULT_MAX_FILE_KB),
      maxPartChars: Math.max(10000, parseInt($("maxPartChars").value, 10) || DEFAULT_MAX_PART_CHARS),
    }));
  } catch (e) {}
}

loadOptions();

let selection = null;

function currentOpts() {
  return {
    exts: $("exts").value.split(","),
    maxFileKB: Math.max(1, parseInt($("maxFileKB").value, 10) || DEFAULT_MAX_FILE_KB),
    maxPartChars: Math.max(10000, parseInt($("maxPartChars").value, 10) || DEFAULT_MAX_PART_CHARS),
  };
}

const EXCL_KEY = "packsrc.excludedPaths.v1";
let registered = (() => {
  try {
    const raw = localStorage.getItem(EXCL_KEY);
    return new Set(raw ? JSON.parse(raw) : []);
  } catch (e) { return new Set(); }
})();
function saveRegistered() {
  try { localStorage.setItem(EXCL_KEY, JSON.stringify(Array.from(registered))); } catch (e) {}
}
const openFolders = new Set();

function fmtSize(n) {
  if (n < 1024) return n + " B";
  if (n < 1024 * 1024) return Math.round(n / 1024) + " KB";
  return (n / (1024 * 1024)).toFixed(1) + " MB";
}

function showSelection() {
  if (!selection) return;
  const opts = currentOpts();
  opts.excludedPaths = registered;
  const { kept, listed, skipped } = filterEntries(selection.entries, opts);
  selection.kept = kept;
  selection.listed = listed;
  const totalBytes = kept.reduce((s, e) => s + e.size, 0);
  $("status").textContent =
    "\u30d5\u30a9\u30eb\u30c0: " + selection.rootName + "\n" +
    "\u5bfe\u8c61\u30d5\u30a1\u30a4\u30eb: " + kept.length + " \u4ef6\uff08\u5408\u8a08 " + totalBytes.toLocaleString() + " \u30d0\u30a4\u30c8\uff09\n" +
    "\u5bfe\u8c61\u5916: \u62e1\u5f35\u5b50 " + skipped.ext + " \u4ef6 / \u4e0a\u9650\u8d85\u3048 " + skipped.size + " \u4ef6 / \u9664\u5916\u30d5\u30a9\u30eb\u30c0 " + skipped.excluded + " \u4ef6 / \u624b\u52d5\u9664\u5916 " + skipped.manual + " \u4ef6";
  $("filePanel").style.display = listed.length ? "block" : "none";
  renderTree();
  $("pack").disabled = kept.length === 0;
}

function setSelection(sel) {
  selection = sel;
  $("treeSearch").value = "";
  showSelection();
}

function renderTree() {
  const box = $("fileTree");
  box.textContent = "";
  if (!selection || !selection.listed) return;
  const q = $("treeSearch").value.trim().toLowerCase();
  if (q) {
    const hits = selection.listed.filter(e => e.path.split("/").pop().toLowerCase().includes(q));
    if (!hits.length) {
      box.textContent = "\u4e00\u81f4\u3059\u308b\u30d5\u30a1\u30a4\u30eb\u304c\u3042\u308a\u307e\u305b\u3093\u3002";
      return;
    }
    for (const e of hits) box.appendChild(fileRow(e, true));
    return;
  }
  const tree = buildTree(selection.listed);
  for (const child of tree.children) box.appendChild(treeNode(child));
}

function countFiles(node) {
  if (!node.dir) return 1;
  return node.children.reduce((s, c) => s + countFiles(c), 0);
}

function makeCheckbox(checked, disabled, onChange) {
  const cb = document.createElement("input");
  cb.type = "checkbox";
  cb.checked = checked;
  cb.disabled = !!disabled;
  cb.addEventListener("click", e => e.stopPropagation());
  cb.addEventListener("change", () => onChange(cb.checked));
  return cb;
}

function badge() {
  const b = document.createElement("span");
  b.className = "badge";
  b.textContent = "\u9664\u5916";
  return b;
}

function toggleRegistered(path, on) {
  if (on) registered.add(path); else registered.delete(path);
  saveRegistered();
  showSelection();
}

function fileRow(entry, showPath) {
  const row = document.createElement("div");
  row.className = "trow";
  const excl = isManuallyExcluded(entry.path, registered);
  const viaFolder = excl && !registered.has(entry.path);
  row.appendChild(makeCheckbox(excl, viaFolder, on => toggleRegistered(entry.path, on)));
  const name = document.createElement("span");
  name.textContent = (showPath ? entry.path : entry.path.split("/").pop()) + " \uff08" + fmtSize(entry.size) + "\uff09";
  row.appendChild(name);
  if (excl) { row.classList.add("excl"); row.appendChild(badge()); }
  return row;
}

function treeNode(node) {
  if (!node.dir) return fileRow(node.entry, false);
  const det = document.createElement("details");
  det.open = openFolders.has(node.path);
  det.addEventListener("toggle", () => {
    if (det.open) openFolders.add(node.path); else openFolders.delete(node.path);
  });
  const sum = document.createElement("summary");
  const excl = registered.has(node.path);
  sum.appendChild(makeCheckbox(excl, false, on => toggleRegistered(node.path, on)));
  const label = document.createElement("span");
  label.textContent = node.name + "/ \uff08" + countFiles(node) + " \u4ef6\uff09";
  sum.appendChild(label);
  if (excl) { sum.classList.add("excl"); sum.appendChild(badge()); }
  det.appendChild(sum);
  const kids = document.createElement("div");
  kids.className = "tkids";
  for (const child of node.children) kids.appendChild(treeNode(child));
  det.appendChild(kids);
  return det;
}

$("treeSearch").addEventListener("input", renderTree);
$("clearExcl").addEventListener("click", () => {
  registered.clear();
  saveRegistered();
  showSelection();
});

$("resetOpts").addEventListener("click", () => {
  try { localStorage.removeItem(OPTS_KEY); } catch (e) {}
  loadOptions();
  showSelection();
});

async function walkHandle(dirHandle, prefix, out) {
  for await (const entry of dirHandle.values()) {
    const p = prefix ? prefix + "/" + entry.name : entry.name;
    if (entry.kind === "directory") {
      if (EXCLUDE_DIRS.has(entry.name)) continue;
      await walkHandle(entry, p, out);
    } else if (entry.kind === "file") {
      const file = await entry.getFile();
      out.push({ path: p, size: file.size, file });
    }
  }
}

if (window.showDirectoryPicker) {
  $("pickDir").addEventListener("click", async () => {
    try {
      const dir = await window.showDirectoryPicker();
      const entries = [];
      $("status").textContent = "\u8aad\u307f\u53d6\u308a\u4e2d\u2026";
      await walkHandle(dir, "", entries);
      setSelection({ rootName: dir.name, entries });
    } catch (e) {
      if (e && e.name !== "AbortError") {
        $("status").textContent = "\u8aad\u307f\u53d6\u308a\u306b\u5931\u6557\u3057\u307e\u3057\u305f: " + e.message;
      }
    }
  });
} else {
  $("pickDir").style.display = "none";
  $("fallbackWrap").style.display = "block";
  $("dirInput").addEventListener("change", ev => {
    const files = Array.from(ev.target.files || []);
    if (!files.length) return;
    const rootName = (files[0].webkitRelativePath || "").split("/")[0] || "root";
    const entries = files.map(f => ({
      path: (f.webkitRelativePath || f.name).split("/").slice(1).join("/") || f.name,
      size: f.size,
      file: f,
    }));
    setSelection({ rootName, entries });
  });
}

function entryFile(entry) {
  return new Promise((resolve, reject) => entry.file(resolve, reject));
}

function readAllChildren(dirEntry) {
  return new Promise((resolve, reject) => {
    const reader = dirEntry.createReader();
    const all = [];
    const step = () => reader.readEntries(batch => {
      if (!batch.length) { resolve(all); return; }
      all.push(...batch);
      step();
    }, reject);
    step();
  });
}

async function walkEntry(entry, prefix, out) {
  const p = prefix ? prefix + "/" + entry.name : entry.name;
  if (entry.isDirectory) {
    await walkDroppedChildren(entry, p, out);
  } else if (entry.isFile) {
    const file = await entryFile(entry);
    out.push({ path: p, size: file.size, file });
  }
}

async function walkDroppedChildren(dirEntry, prefix, out) {
  for (const child of await readAllChildren(dirEntry)) {
    if (child.isDirectory && EXCLUDE_DIRS.has(child.name)) continue;
    await walkEntry(child, prefix, out);
  }
}

async function acceptDrop(dataTransfer) {
  const items = Array.from(dataTransfer.items || []).filter(i => i.kind === "file");
  if (!items.length) return;
  $("status").textContent = "\u8aad\u307f\u53d6\u308a\u4e2d\u2026";
  try {
    const roots = [];
    for (const item of items) {
      const entry = item.webkitGetAsEntry ? item.webkitGetAsEntry() : null;
      if (entry) { roots.push(entry); continue; }
      const file = item.getAsFile();
      if (file) roots.push({ plainFile: file });
    }
    if (!roots.length) return;
    const entries = [];
    let rootName;
    if (roots.length === 1 && roots[0].isDirectory) {
      rootName = roots[0].name;
      await walkDroppedChildren(roots[0], "", entries);
    } else {
      rootName = "dropped";
      for (const root of roots) {
        if (root.plainFile) {
          entries.push({ path: root.plainFile.name, size: root.plainFile.size, file: root.plainFile });
        } else {
          await walkEntry(root, "", entries);
        }
      }
    }
    if (!entries.length) {
      $("status").textContent = "\u30c9\u30ed\u30c3\u30d7\u3055\u308c\u305f\u3082\u306e\u306b\u30d5\u30a1\u30a4\u30eb\u304c\u542b\u307e\u308c\u3066\u3044\u307e\u305b\u3093\u3067\u3057\u305f\u3002";
      return;
    }
    setSelection({ rootName, entries });
  } catch (e) {
    $("status").textContent = "\u8aad\u307f\u53d6\u308a\u306b\u5931\u6557\u3057\u307e\u3057\u305f: " + e.message;
  }
}

let dragDepth = 0;
function setDropOverlay(on) {
  $("dropOverlay").style.display = on ? "flex" : "none";
}
window.addEventListener("dragenter", e => {
  e.preventDefault();
  if (e.dataTransfer && Array.from(e.dataTransfer.types || []).includes("Files")) {
    dragDepth++;
    setDropOverlay(true);
  }
});
window.addEventListener("dragover", e => e.preventDefault());
window.addEventListener("dragleave", e => {
  e.preventDefault();
  dragDepth = Math.max(0, dragDepth - 1);
  if (dragDepth === 0) setDropOverlay(false);
});
window.addEventListener("drop", e => {
  e.preventDefault();
  dragDepth = 0;
  setDropOverlay(false);
  acceptDrop(e.dataTransfer);
});

$("exts").addEventListener("change", () => { saveOptions(); showSelection(); });
$("maxFileKB").addEventListener("change", () => { saveOptions(); showSelection(); });
$("maxPartChars").addEventListener("change", () => { saveOptions(); showSelection(); });

$("pack").addEventListener("click", async () => {
  if (!selection || !selection.kept) return;
  saveOptions();
  const opts = currentOpts();
  $("pack").disabled = true;
  $("status").textContent = "\u8aad\u307f\u8fbc\u307f\u4e2d\u2026";
  const files = [];
  const unreadable = [];
  for (const e of selection.kept) {
    try {
      const text = await e.file.text();
      if (text.includes("\0")) { unreadable.push(e.path + "\uff08\u30d0\u30a4\u30ca\u30ea\u3068\u5224\u65ad\uff09"); continue; }
      files.push({ path: e.path, text });
    } catch (err) {
      unreadable.push(e.path + "\uff08" + err.message + "\uff09");
    }
  }
  const now = new Date();
  const pad = n => String(n).padStart(2, "0");
  const stamp = now.getFullYear() + pad(now.getMonth() + 1) + pad(now.getDate()) + "-" + pad(now.getHours()) + pad(now.getMinutes());
  const generated = now.getFullYear() + "-" + pad(now.getMonth() + 1) + "-" + pad(now.getDate()) + " " + pad(now.getHours()) + ":" + pad(now.getMinutes());
  const { parts, totalChars } = buildParts(selection.rootName, files, opts, generated, stamp);
  parts.forEach((part, i) => {
    setTimeout(() => {
      const blob = new Blob([part.text], { type: "text/plain;charset=utf-8" });
      const a = document.createElement("a");
      a.href = URL.createObjectURL(blob);
      a.download = part.name;
      a.click();
      setTimeout(() => URL.revokeObjectURL(a.href), 5000);
    }, i * 500);
  });
  $("status").textContent =
    "\u5bfe\u8c61\u30d5\u30a1\u30a4\u30eb: " + files.length + " \u4ef6 / \u5408\u8a08 " + totalChars.toLocaleString() + " \u6587\u5b57\uff08\u6982\u7b97 " + approxTokens(totalChars).toLocaleString() + " \u30c8\u30fc\u30af\u30f3\uff09\n" +
    "\u66f8\u304d\u51fa\u3057: " + parts.map(p => p.name).join(", ") +
    (unreadable.length ? "\n\u8aad\u307f\u98db\u3070\u3057: " + unreadable.join(", ") : "");
  $("pack").disabled = false;
});
</script>
</body>
</html>
'@

$html = [System.Text.RegularExpressions.Regex]::Unescape($rawHtml)
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$htmlCrlf = $html -replace "`r?`n", "`r`n"
[System.IO.File]::WriteAllText($indexPath, $htmlCrlf, $utf8NoBom)
Write-Host "Updated index.html successfully."

if (Test-Path $readmePath) {
    $readme = [System.IO.File]::ReadAllText($readmePath, $utf8NoBom)
    $oldStr = [System.Text.RegularExpressions.Regex]::Unescape("\u5408\u8a08150\u4e07\u6587\u5b57\u3092\u8d85\u3048\u305f\u3089")
    $newStr = [System.Text.RegularExpressions.Regex]::Unescape("\u5408\u8a0810\u4e07\u6587\u5b57\u3092\u8d85\u3048\u305f\u3089")
    $readme = $readme.Replace($oldStr, $newStr)
    [System.IO.File]::WriteAllText($readmePath, $readme, $utf8NoBom)
    Write-Host "Updated README.md successfully."
}