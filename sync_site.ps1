$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$enc = New-Object System.Text.UTF8Encoding($false)
function Esc([string]$s) { return ($s -replace '&','&amp;' -replace '<','&lt;' -replace '>','&gt;' -replace '"','&quot;') }
function Get-Meta([string]$html, [string]$pat, [string]$def) {
  $m = [regex]::Match($html, $pat, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
  if ($m.Success) { return [System.Net.WebUtility]::HtmlDecode($m.Groups[1].Value.Trim()) }
  return $def
}

$files = Get-ChildItem -Path (Join-Path $root 'articles') -Filter '*.html' | Where-Object { $_.Name -ne 'index.html' }
$list = @()
foreach ($f in $files) {
  $h = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8)
  $t = [regex]::Replace((Get-Meta $h '<h1[^>]*>(.*?)</h1>' $f.BaseName), '<[^>]+>', '')
  $d = Get-Meta $h '<meta\s+name="description"\s+content="([^"]*)"' ''
  $ser = Get-Meta $h '<meta\s+name="rh:series"\s+content="([^"]*)"' 'Engineering'
  $tag = Get-Meta $h '<meta\s+name="rh:tag"\s+content="([^"]*)"' 'Engineering Note'
  $dt = Get-Meta $h '<meta\s+name="rh:date"\s+content="([^"]*)"' '2026-12-23'
  $list += [PSCustomObject]@{ File=$f.Name; Url="https://xingducai.github.io/articles/$($f.Name)"; Title=$t; Desc=$d; Series=$ser; Tag=$tag; Date=$dt }
}
$list = @($list | Sort-Object -Property Date, File -Descending)

$homeRows = @('<div class="art-list">')
foreach ($a in ($list | Select-Object -First 6)) {
  $homeRows += ('    <a class="art-item" href="{0}"><div><span class="art-tag">{1} &middot; {2}</span><span class="art-t">{3}</span><span class="art-d">{4}</span></div><span class="art-m">{5} &rarr;</span></a>' -f $a.Url, (Esc $a.Series), (Esc $a.Tag), (Esc $a.Title), (Esc $a.Desc), (Esc $a.Date))
}
$homeRows += '  </div>'
$homeRows += ('  <div style="margin-top:16px;text-align:right"><a class="btn btn-s" href="https://xingducai.github.io/articles/">Browse All {0} Engineering Notes &rarr;</a></div>' -f $list.Count)

$pIdx = Join-Path $root 'index.html'
$rIdx = [System.IO.File]::ReadAllText($pIdx, [System.Text.Encoding]::UTF8)
$rIdx = [regex]::Replace($rIdx, '<!-- ARTICLES:START -->[\s\S]*?<!-- ARTICLES:END -->', ("<!-- ARTICLES:START -->`n  " + ($homeRows -join "`n") + "`n  <!-- ARTICLES:END -->"))
[System.IO.File]::WriteAllText($pIdx, $rIdx, $enc)

$seriesList = @($list | Select-Object -ExpandProperty Series -Unique)
$btns = '<button type="button" class="btn btn-p" data-ser="all">All (' + $list.Count + ')</button>'
foreach ($s in $seriesList) { $btns += '<button type="button" class="btn btn-s" data-ser="' + (Esc $s) + '">' + (Esc $s) + '</button>' }
$allRows = @()
foreach ($a in $list) {
  $allRows += ('    <a class="art-item" data-ser="{0}" href="{1}"><div><span class="art-tag">{0} &middot; {2}</span><span class="art-t">{3}</span><span class="art-d">{4}</span></div><span class="art-m">{5} &rarr;</span></a>' -f (Esc $a.Series), $a.Url, (Esc $a.Tag), (Esc $a.Title), (Esc $a.Desc), (Esc $a.Date))
}
$hub = '<!DOCTYPE html><html lang="en"><head><meta charset="UTF-8"/><meta name="viewport" content="width=device-width,initial-scale=1.0"/><title>Engineering Notes &mdash; Xingdu Cai</title><meta name="description" content="Technical deep-dives on ReportHub Finance, ReportHub Print, XQuant Suite, local-first Office.js, math typesetting, and canvas scanning."/><link rel="canonical" href="https://xingducai.github.io/articles/"/><link rel="stylesheet" href="../assets/site.css"/></head><body>' +
  '<header><div class="wrap"><div class="nav"><a class="brand" href="https://xingducai.github.io/"><span class="brand-sq">XC</span><span>XINGDU CAI</span></a><div class="nav-r"><a href="https://xingducai.github.io/#products">Products</a><a href="https://xingducai.github.io/articles/">Articles</a><a href="https://xingducai.github.io/reporthub-finance/support.html">Support</a><a class="nav-cta" href="https://xingducai.github.io/reporthub-print/">Open RH Print &rarr;</a></div></div></div></header>' +
  '<section class="hero-band"><div class="wrap"><div class="kicker">Technical Archive &middot; ' + $list.Count + ' Articles</div><h1>Engineering Notes &amp; Product Architecture Series</h1><p class="lead">Deep-dives across ReportHub Finance, ReportHub Print, XQuant quantitative systems, deterministic data parsing, and local-first software engineering.</p></div></section>' +
  '<main class="wrap" style="padding:32px 24px 56px"><div style="display:flex;flex-wrap:wrap;gap:8px;margin-bottom:20px" id="ser-bar">' + $btns + '</div><div class="art-list" id="art-all">' + ($allRows -join "`n") + '</div></main>' +
  '<footer><div class="wrap"><div class="ft"><span>&copy; 2026 Xingdu Cai &middot; Independent Software Publisher</span><div><a href="https://xingducai.github.io/reporthub-finance/privacy.html">Privacy</a><a href="https://xingducai.github.io/reporthub-finance/support.html">Support</a><a href="mailto:g19866997794@gmail.com">Contact</a></div></div></div></footer>' +
  '<script>(function(){var b=document.querySelectorAll("#ser-bar button"),it=document.querySelectorAll("#art-all .art-item");for(var i=0;i<b.length;i++){b[i].addEventListener("click",function(){var s=this.getAttribute("data-ser");for(var k=0;k<b.length;k++){b[k].className=b[k]===this?"btn btn-p":"btn btn-s";}for(var j=0;j<it.length;j++){it[j].style.display=(s==="all"||it[j].getAttribute("data-ser")===s)?"flex":"none";}});}})();</script></body></html>'
[System.IO.File]::WriteAllText((Join-Path $root 'articles\index.html'), $hub, $enc)

$smRows = @('<?xml version="1.0" encoding="UTF-8"?>', '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">', '  <url><loc>https://xingducai.github.io/</loc><lastmod>2026-12-26</lastmod><priority>1.0</priority></url>', '  <url><loc>https://xingducai.github.io/articles/</loc><lastmod>2026-12-26</lastmod><priority>0.9</priority></url>')
foreach ($a in $list) { $smRows += "  <url><loc>$($a.Url)</loc><lastmod>$($a.Date)</lastmod><priority>0.9</priority></url>" }
foreach ($u in @('https://xingducai.github.io/reporthub-print/','https://xingducai.github.io/reporthub-finance/','https://xingducai.github.io/reporthub-finance/taskpane.html','https://xingducai.github.io/reporthub-finance/support.html','https://xingducai.github.io/reporthub-finance/privacy.html','https://xingducai.github.io/XQuant-NT8-Workstation/')) { $smRows += "  <url><loc>$u</loc><lastmod>2026-12-26</lastmod><priority>0.8</priority></url>" }
$smRows += '</urlset>'
[System.IO.File]::WriteAllText((Join-Path $root 'sitemap.xml'), ($smRows -join "`n") + "`n", $enc)

$pLlms = Join-Path $root 'llms.txt'
$rLlms = [System.IO.File]::ReadAllText($pLlms, [System.Text.Encoding]::UTF8)
$iArt = $rLlms.IndexOf('## Engineering Articles', [System.StringComparison]::Ordinal)
if ($iArt -ge 0) {
  $llRows = @('## Engineering Articles')
  foreach ($a in $list) { $llRows += "- [$($a.Title)]($($a.Url)) [$($a.Series)]" }
  [System.IO.File]::WriteAllText($pLlms, $rLlms.Substring(0, $iArt) + ($llRows -join "`n") + "`n", $enc)
}
Write-Host ("SYNC_DONE: $($list.Count) article(s) indexed.")