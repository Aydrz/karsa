param(
    [string]$VaultPath = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not $VaultPath) {
    $VaultPath = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
}
$VaultPath = (Resolve-Path -LiteralPath $VaultPath).Path
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$VaultSkills      = Join-Path $VaultPath ".agents\skills"
$VaultGlobalRules = Join-Path $VaultPath ".agents\global-rules"
$GlobalRulesDir   = Join-Path $env:USERPROFILE ".gemini\config\rules"
$GlobalSkillsDir  = Join-Path $env:USERPROFILE ".gemini\config\skills"

if (-not (Test-Path -LiteralPath $VaultSkills)) {
    Write-Error "Folder skill Vault tidak ditemukan: $VaultSkills"
    exit 1
}

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " BRAIN OS STARTER - INSTALL GLOBAL RULES & SKILLS" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan

# 1. Sync modular Global Rules
if (-not (Test-Path -LiteralPath $GlobalRulesDir)) { New-Item -ItemType Directory -Path $GlobalRulesDir -Force | Out-Null }
$deployedRules = 0
if (Test-Path -LiteralPath $VaultGlobalRules) {
    foreach ($rf in (Get-ChildItem -LiteralPath $VaultGlobalRules -Filter "*.md" -File)) {
        $content = [System.IO.File]::ReadAllText($rf.FullName, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
        [System.IO.File]::WriteAllText((Join-Path $GlobalRulesDir $rf.Name), $content, $utf8NoBom)
        $deployedRules++
    }
}

# 2. Mirror Vault local skills to Global ~/.gemini/config/skills
if (-not (Test-Path -LiteralPath $GlobalSkillsDir)) { New-Item -ItemType Directory -Path $GlobalSkillsDir -Force | Out-Null }
$superpowersDir = Join-Path $env:USERPROFILE ".gemini\config\plugins\superpowers\skills"
$mirroredSkills = 0
foreach ($sd in (Get-ChildItem -LiteralPath $VaultSkills -Directory)) {
    if (-not (Test-Path -LiteralPath (Join-Path $sd.FullName "SKILL.md"))) { continue }
    if (Test-Path -LiteralPath (Join-Path $superpowersDir "$($sd.Name)\SKILL.md")) { continue }
    $dest = Join-Path $GlobalSkillsDir $sd.Name
    if (-not (Test-Path -LiteralPath $dest)) { New-Item -ItemType Directory -Path $dest -Force | Out-Null }
    foreach ($f in (Get-ChildItem -LiteralPath $sd.FullName -Recurse -File | Where-Object { $_.Name -notin @('desktop.ini', '.DS_Store', 'Thumbs.db') })) {
        $rel = $f.FullName.Substring($sd.FullName.Length).TrimStart('\', '/')
        $tf = Join-Path $dest $rel
        $tp = Split-Path -Parent $tf
        if (-not (Test-Path -LiteralPath $tp)) { New-Item -ItemType Directory -Path $tp -Force | Out-Null }
        Copy-Item -LiteralPath $f.FullName -Destination $tf -Force
    }
    $mirroredSkills++
}

# 3. Workspace .agents/skills.json
$wsSkillsJson = @{ entries = @(@{ path = ".agents/skills" }) } | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText((Join-Path $VaultPath ".agents\skills.json"), ($wsSkillsJson + "`n"), $utf8NoBom)

Write-Host "[SUCCESS] $deployedRules Global Rules & $mirroredSkills Skills disinkronkan (UTF-8 No-BOM)." -ForegroundColor Green
exit 0
