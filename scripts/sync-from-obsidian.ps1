param(
  [string]$VaultRoot = "",
  [string]$SiteDir = "C:\Users\32730\Documents\daily-crypto-news-site"
)

$ErrorActionPreference = "Stop"

function Join-Chars([int[]]$Codes) {
  return -join ($Codes | ForEach-Object { [char]$_ })
}

$vaultFolder = Join-Chars @(0x5E93, 0x5403, 0x5E93, 0x5403)
$daily = Join-Chars @(0x6BCF, 0x65E5)
$news = Join-Chars @(0x65B0, 0x95FB)
$flash = Join-Chars @(0x5FEB, 0x8BAF)
$latest = Join-Chars @(0x6700, 0x65B0)
$archive = Join-Chars @(0x5F52, 0x6863)
$here = Join-Chars @(0x8FD9, 0x91CC, 0x53D1, 0x5E03)
$generated = Join-Chars @(0x751F, 0x6210)
$of = Join-Chars @(0x7684)
$contains = Join-Chars @(0x5305, 0x542B)
$items = Join-Chars @(0x6761, 0x91CD, 0x8981, 0x5FEB, 0x8BAF)
$comments = Join-Chars @(0x6761, 0x6563, 0x6237, 0x77ED, 0x8BC4)
$source = Join-Chars @(0x6570, 0x636E, 0x6765, 0x6E90)

$newsFolder = "$daily" + "Crypto" + "$news"
$flashFolder = "$daily" + "Crypto" + "$flash"

if (-not $VaultRoot) {
  $VaultRoot = Join-Path (Join-Path $HOME "Documents") $vaultFolder
}

$vaultNewsDir = Join-Path $VaultRoot $newsFolder
$vaultFlashDir = Join-Path $vaultNewsDir $flashFolder
$contentDir = Join-Path $SiteDir "content"
$destNewsDir = Join-Path $contentDir $newsFolder

if (-not (Test-Path -LiteralPath $vaultNewsDir)) {
  throw "Vault news directory not found: $vaultNewsDir"
}

if (-not (Test-Path -LiteralPath $vaultFlashDir)) {
  throw "Vault flash directory not found: $vaultFlashDir"
}

New-Item -ItemType Directory -Force -Path $destNewsDir | Out-Null
Copy-Item -LiteralPath $vaultFlashDir -Destination $destNewsDir -Recurse -Force

$latestFile = Get-ChildItem -LiteralPath $vaultFlashDir -Filter "*.md" -File |
  Sort-Object BaseName -Descending |
  Select-Object -First 1

$entries = Get-ChildItem -LiteralPath $vaultFlashDir -Filter "*.md" -File |
  Sort-Object BaseName -Descending |
  Select-Object -First 30

$title = "$daily" + "Crypto" + "$news"
$dailyFlashTitle = "$daily" + "Crypto" + "$flash"

$lines = @(
  "# $title",
  "",
  "$here$generated$daily 10:00 $generated$of Crypto $flash.",
  "",
  "## $latest"
)

if ($latestFile) {
  $lines += ""
  $lines += "- [[$newsFolder/$flashFolder/$($latestFile.BaseName)|$($latestFile.BaseName) $dailyFlashTitle]]"
}

$lines += ""
$lines += "## $archive"
$lines += ""

foreach ($entry in $entries) {
  $lines += "- [[$newsFolder/$flashFolder/$($entry.BaseName)|$($entry.BaseName)]]"
}

$lines += ""
$lines += "## $source"
$lines += ""
$lines += "$contains 10 $items + 10 $comments. ${source}: BlockBeats."

$indexPath = Join-Path $contentDir "index.md"
Set-Content -LiteralPath $indexPath -Value ($lines -join "`n") -Encoding UTF8

Write-Output "Synced $vaultNewsDir -> $destNewsDir"
