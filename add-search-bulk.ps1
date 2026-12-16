$ErrorActionPreference = "Stop"

$indexPath = Join-Path $PSScriptRoot "index.html"
if (-not (Test-Path $indexPath)) {
    throw "index.html not found."
}

$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$html = [System.IO.File]::ReadAllText($indexPath, $utf8NoBom)

# 1. CSS 追加
$targetCss = ".cond-footer {"
$addCss = ".search-bulk { display: none; gap: 8px; align-items: center; margin: 8px 0 4px; flex-wrap: wrap; }`r`n  .cond-footer {"
if (-not $html.Contains($targetCss)) { throw "Target CSS not found." }
$html = $html.Replace($targetCss, $addCss)

# 2. 検索バー直下に一括操作ボタンを追加
$targetSearchInput = '<input type="text" id="treeSearch" placeholder="ファイル名で検索">'
$replaceSearchInput = @'
<input type="text" id="treeSearch" placeholder="ファイル名やパスで検索（* 使用可。例: REPORT*.md）">
    <div id="searchBulkBar" class="search-bulk">
      <button id="bulkExclOn" type="button" class="small">検索結果をすべて除外</button>
      <button id="bulkExclOff" type="button" class="small">検索結果の除外を解除</button>
      <span id="searchHitCount" class="note"></span>
    </div>
'@ -replace "`r?`n", "`r`n"
if (-not $html.Contains($targetSearchInput)) { throw "Target search input not found." }
$html = $html.Replace($targetSearchInput, $replaceSearchInput)

# 3. ワイルドカード検索マッチャーを追加
$targetApprox = "function approxTokens(chars) { return Math.round(chars / 3.5); }"
$replaceApprox = @'
function approxTokens(chars) { return Math.round(chars / 3.5); }

function buildSearchMatcher(rawQuery) {
  const q = rawQuery.trim().toLowerCase();
  if (!q) return null;
  if (q.includes("*") || q.includes("?")) {
    const escaped = q.replace(/[.+^${}()|[\]\\]/g, "\\$&")
                     .replace(/\*/g, ".*")
                     .replace(/\?/g, ".");
    const re = new RegExp("^" + escaped + "$");
    return relPath => {
      const p = relPath.toLowerCase();
      const base = p.split("/").pop();
      return re.test(base) || re.test(p);
    };
  }
  return relPath => {
    const p = relPath.toLowerCase();
    const base = p.split("/").pop();
    return base.includes(q) || p.includes(q);
  };
}
'@ -replace "`r?`n", "`r`n"
if (-not $html.Contains($targetApprox)) { throw "Target approxTokens not found." }
$html = $html.Replace($targetApprox, $replaceApprox)

# 4. currentSearchHits 変数の追加
$targetSel = "let selection = null;"
$replaceSel = "let selection = null;`r`nlet currentSearchHits = [];"
if (-not $html.Contains($targetSel)) { throw "Target selection var not found." }
$html = $html.Replace($targetSel, $replaceSel)

# 5. renderTree の差し替え（ワイルドカード＋件数表示＋バー制御）
$targetRenderTree = @'
function renderTree() {
  const box = $("fileTree");
  box.textContent = "";
  if (!selection || !selection.listed) return;
  const q = $("treeSearch").value.trim().toLowerCase();
  if (q) {
    const hits = selection.listed.filter(e => e.path.split("/").pop().toLowerCase().includes(q));
    if (!hits.length) {
      box.textContent = "一致するファイルがありません。";
      return;
    }
    for (const e of hits) box.appendChild(fileRow(e, true));
    return;
  }
  const tree = buildTree(selection.listed);
  for (const child of tree.children) box.appendChild(treeNode(child));
}
'@ -replace "`r?`n", "`r`n"

$replaceRenderTree = @'
function renderTree() {
  const box = $("fileTree");
  const bulkBar = $("searchBulkBar");
  box.textContent = "";
  currentSearchHits = [];
  if (!selection || !selection.listed) {
    bulkBar.style.display = "none";
    return;
  }
  const matcher = buildSearchMatcher($("treeSearch").value);
  if (matcher) {
    const hits = selection.listed.filter(e => matcher(e.path));
    currentSearchHits = hits;
    bulkBar.style.display = "flex";
    $("searchHitCount").textContent = hits.length + " 件ヒット";
    $("bulkExclOn").disabled = hits.length === 0;
    $("bulkExclOff").disabled = hits.length === 0;
    if (!hits.length) {
      box.textContent = "一致するファイルがありません。";
      return;
    }
    for (const e of hits) box.appendChild(fileRow(e, true));
    return;
  }
  bulkBar.style.display = "none";
  const tree = buildTree(selection.listed);
  for (const child of tree.children) box.appendChild(treeNode(child));
}
'@ -replace "`r?`n", "`r`n"

if (-not $html.Contains($targetRenderTree)) { throw "Target renderTree not found." }
$html = $html.Replace($targetRenderTree, $replaceRenderTree)

# 6. 一括チェック関数とイベント登録の追加
$targetToggle = @'
function toggleRegistered(path, on) {
  if (on) registered.add(path); else registered.delete(path);
  saveRegistered();
  showSelection();
}
'@ -replace "`r?`n", "`r`n"

$replaceToggle = @'
function toggleRegistered(path, on) {
  if (on) registered.add(path); else registered.delete(path);
  saveRegistered();
  showSelection();
}

function bulkToggleSearchHits(on) {
  if (!currentSearchHits.length) return;
  for (const e of currentSearchHits) {
    const excl = isManuallyExcluded(e.path, registered);
    const viaFolder = excl && !registered.has(e.path);
    if (viaFolder) continue;
    if (on) registered.add(e.path);
    else registered.delete(e.path);
  }
  saveRegistered();
  showSelection();
}
'@ -replace "`r?`n", "`r`n"

if (-not $html.Contains($targetToggle)) { throw "Target toggleRegistered not found." }
$html = $html.Replace($targetToggle, $replaceToggle)

$targetListener = '$("treeSearch").addEventListener("input", renderTree);'
$replaceListener = @'
$("treeSearch").addEventListener("input", renderTree);
$("bulkExclOn").addEventListener("click", () => bulkToggleSearchHits(true));
$("bulkExclOff").addEventListener("click", () => bulkToggleSearchHits(false));
'@ -replace "`r?`n", "`r`n"

if (-not $html.Contains($targetListener)) { throw "Target listener not found." }
$html = $html.Replace($targetListener, $replaceListener)

[System.IO.File]::WriteAllText($indexPath, $html, $utf8NoBom)
Write-Host "Patched index.html successfully."