param([string]$VaultPath = "")
$ErrorActionPreference = 'Stop'
if (-not $VaultPath) { $VaultPath = Split-Path -Parent (Split-Path -Parent $PSScriptRoot) }
$VaultPath = (Resolve-Path -LiteralPath $VaultPath).Path

$mdFiles = @()
$mdFiles += Get-ChildItem -LiteralPath $VaultPath -Filter "*.md" -File
foreach ($d in @("1. Proyek", "2. Kerja", "3. Referensi", "4. Memori", "5. Sistem")) {
    $dp = Join-Path $VaultPath $d
    if (Test-Path -LiteralPath $dp) {
        $mdFiles += Get-ChildItem -LiteralPath $dp -Filter "*.md" -Recurse -File
    }
}

$allNames = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($f in $mdFiles) {
    $rel = $f.FullName.Substring($VaultPath.Length).TrimStart('\', '/').Replace('\', '/')
    $null = $allNames.Add($rel)
    $null = $allNames.Add(($rel -replace '\.md$', ''))
    $null = $allNames.Add($f.BaseName)
}
# Include archive & root files as valid link targets
foreach ($extra in (Get-ChildItem -LiteralPath (Join-Path $VaultPath "6. Arsip") -Filter "*.md" -Recurse -File -ErrorAction SilentlyContinue)) {
    $rel = $extra.FullName.Substring($VaultPath.Length).TrimStart('\', '/').Replace('\', '/')
    $null = $allNames.Add($rel)
    $null = $allNames.Add(($rel -replace '\.md$', ''))
    $null = $allNames.Add($extra.BaseName)
}

$broken = @()
foreach ($f in $mdFiles) {
    $txt = [System.IO.File]::ReadAllText($f.FullName, [System.Text.Encoding]::UTF8)
    foreach ($m in [regex]::Matches($txt, '\[\[([^\]|#]+)(?:[|#][^\]]*)?\]\]')) {
        $target = $m.Groups[1].Value.Trim()
        if (-not $allNames.Contains($target) -and -not $allNames.Contains("$target.md")) {
            $broken += "$($f.Name) -> [[$target]]"
        }
    }
}

Write-Host "Files scanned: $($mdFiles.Count); broken wikilinks: $($broken.Count)" -ForegroundColor Cyan
if ($broken.Count -gt 0) {
    $broken | ForEach-Object { Write-Host "  [BROKEN] $_" -ForegroundColor Red }
    exit 1
}
exit 0
