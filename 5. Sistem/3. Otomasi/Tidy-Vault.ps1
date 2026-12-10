param([string]$VaultPath = "")
$ErrorActionPreference = 'Stop'
if (-not $VaultPath) { $VaultPath = Split-Path -Parent (Split-Path -Parent $PSScriptRoot) }
$VaultPath = (Resolve-Path -LiteralPath $VaultPath).Path
Set-Location $VaultPath
$utf8NoBom = [System.Text.UTF8Encoding]::new($false)

$header = @"
---
title: "Master Directory - Vault Topology"
type: system
status: aktif
area: sistem
created: $((Get-Date).ToString('yyyy-MM-dd'))
updated: $((Get-Date).ToString('yyyy-MM-dd'))
tags: [jenis/system, status/aktif, area/sistem]
source_of_truth: true
review_cycle: weekly
---
# Master Directory & Topology

Peta otomatis seluruh catatan aktif Vault Brain OS.
"@

$body = ""
foreach ($dir in @("1. Proyek", "2. Kerja", "3. Referensi", "4. Memori", "5. Sistem")) {
    if (Test-Path -LiteralPath $dir) {
        $body += "`n## $dir`n"
        $files = Get-ChildItem -LiteralPath $dir -Filter "*.md" -Recurse -File | Sort-Object FullName
        foreach ($file in $files) {
            $rel = $file.FullName.Substring($VaultPath.Length).TrimStart('\', '/').Replace('\', '/')
            $body += "- [[$rel|$($file.BaseName)]]`n"
        }
    }
}
[System.IO.File]::WriteAllText((Join-Path $VaultPath "02 - MASTER DIRECTORY.md"), ($header + "`n" + $body), $utf8NoBom)
Write-Host "[OK] 02 - MASTER DIRECTORY.md digenerate." -ForegroundColor Green
exit 0
