param(
  [string]$CommitMessage = ""
)

$ErrorActionPreference = "Stop"

$siteDir = "C:\Users\32730\Documents\daily-crypto-news-site"
$nodeDir = "C:\Users\32730\.cache\codex-runtimes\codex-primary-runtime\dependencies\node\bin"
$node = Join-Path $nodeDir "node.exe"
$npmCli = "C:\Users\32730\Documents\.codex-npm11\node_modules\npm\bin\npm-cli.js"

Push-Location $siteDir
try {
  & ".\scripts\sync-from-obsidian.ps1"

  if ((Test-Path -LiteralPath $node) -and (Test-Path -LiteralPath $npmCli)) {
    $env:PATH = "$nodeDir;$env:PATH"
    & $node $npmCli exec -- quartz plugin install --from-config --concurrency=2
    & $node $npmCli run build
  } else {
    npm run build
  }

  git add .github .node-version README.md package.json package-lock.json quartz.config.yaml quartz.lock.json content scripts

  git diff --cached --quiet
  if ($LASTEXITCODE -eq 0) {
    Write-Output "No publishing changes to commit."
    exit 0
  }

  if (-not $CommitMessage) {
    $CommitMessage = "Update daily crypto news"
  }

  git commit -m $CommitMessage
  git push
} finally {
  Pop-Location
}
