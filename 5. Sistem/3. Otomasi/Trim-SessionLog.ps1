param(
    [string]$VaultPath = "",
    [int]$KeepLatest = 6
)
$ErrorActionPreference = 'Stop'
if (-not $VaultPath) { $VaultPath = Split-Path -Parent (Split-Path -Parent $PSScriptRoot) }
$VaultPath = (Resolve-Path -LiteralPath $VaultPath).Path
$logPath = Join-Path $VaultPath "4. Memori\07-session-log.md"
$archivePath = Join-Path $VaultPath "6. Arsip\1. Sesi Lama\session-log-archive.md"
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

$raw = [System.IO.File]::ReadAllText($logPath, [System.Text.Encoding]::UTF8)
$matches = [regex]::Matches($raw, '(?m)^##\s+SES-\S+')
if ($matches.Count -le $KeepLatest) {
    Write-Host "Session count ($($matches.Count)) <= $KeepLatest. Tidak perlu dipangkas." -ForegroundColor Green
    exit 0
}
$cutIdx = $matches[$matches.Count - $KeepLatest].Index
$prefix = $raw.Substring(0, $matches[0].Index)
$toArchive = $raw.Substring($matches[0].Index, $cutIdx - $matches[0].Index).Trim()
$toKeep = $raw.Substring($cutIdx).Trim()

[System.IO.File]::WriteAllText($logPath, ($prefix + $toKeep + "`n"), $utf8NoBom)
$archRaw = [System.IO.File]::ReadAllText($archivePath, [System.Text.Encoding]::UTF8).TrimEnd()
[System.IO.File]::WriteAllText($archivePath, ($archRaw + "`n`n" + $toArchive + "`n"), $utf8NoBom)
Write-Host "Trimmed $($matches.Count - $KeepLatest) sesi lama ke arsip." -ForegroundColor Green
exit 0
