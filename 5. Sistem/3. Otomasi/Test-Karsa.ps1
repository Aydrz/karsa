param([string]$VaultPath = "")
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
if (-not $VaultPath) { $VaultPath = Split-Path -Parent (Split-Path -Parent $PSScriptRoot) }
$VaultPath = (Resolve-Path -LiteralPath $VaultPath).Path

$required = @(
    'README.md',
    'INSTALL.md',
    'ONBOARDING-PROMPT.md',
    'CREDITS-AND-LICENSES.md',
    'NOTICE',
    'LICENSE',
    '01 - AI START HERE.md',
    '02 - MASTER DIRECTORY.md',
    'AGENTS.md',
    'GEMINI.md',
    'CLAUDE.md',
    '.gitignore',
    '.github/workflows/ci.yml',
    '.agents/global-rules/karsa-core.md',
    '.agents/skills/ForDoc/SKILL.md',
    '.agents/skills/codegraph/SKILL.md',
    '.agents/skills/context-mode/SKILL.md',
    '.agents/skills/user-profile/SKILL.md',
    '.agents/skills/malingwarna/SKILL.md',
    '.agents/skills/learn/SKILL.md',
    '.agents/skills/yama/SKILL.md',
    '4. Memori/01-inti-karsa.md',
    '4. Memori/07-jejak-sesi.md',
    '4. Memori/08-pustaka-skill.md',
    '4. Memori/13-jejak-capaian.md',
    '3. Referensi/kamus-karsa.md',
    '3. Referensi/katalog-skill-video.md',
    '3. Referensi/codegraph.md',
    '3. Referensi/context-mode.md',
    '4. Memori/02-kaidah-memori.md',
    '4. Memori/11-urutan-rujukan.md',
    '5. Sistem/1. Konfigurasi/tatanan-karsa.md',
    '5. Sistem/3. Otomasi/Tidy-Karsa.ps1',
    '5. Sistem/1. Konfigurasi/skill-sources.json',
    '5. Sistem/1. Konfigurasi/skill-presets.json',
    '5. Sistem/3. Otomasi/Bootstrap-Skills.ps1',
    '5. Sistem/3. Otomasi/Install-KarsaSkills.ps1',
    '5. Sistem/3. Otomasi/Update-KarsaSkills.ps1',
    '5. Sistem/3. Otomasi/Register-KarsaAutoUpdate.ps1'
)

$fails = 0
$checks = 0

foreach ($rel in $required) {
    $checks++
    $fp = Join-Path $VaultPath $rel
    if (-not (Test-Path -LiteralPath $fp)) {
        Write-Host "[FAIL] Missing: $rel" -ForegroundColor Red
        $fails++
        continue
    }
    $bytes = [System.IO.File]::ReadAllBytes($fp)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        Write-Host "[FAIL] UTF-8 BOM found: $rel" -ForegroundColor Red
        $fails++
    }
}

# 1. JSON schema & skill-presets <-> skill-sources parity
$sourcesObj = [System.IO.File]::ReadAllText((Join-Path $VaultPath '5. Sistem/1. Konfigurasi/skill-sources.json'), [System.Text.Encoding]::UTF8) | ConvertFrom-Json
$presetsObj = [System.IO.File]::ReadAllText((Join-Path $VaultPath '5. Sistem/1. Konfigurasi/skill-presets.json'), [System.Text.Encoding]::UTF8) | ConvertFrom-Json
$allKnownSkills = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($ls in $sourcesObj.local_only_skills) { $null = $allKnownSkills.Add($ls) }
foreach ($rp in $sourcesObj.repos.PSObject.Properties) {
    foreach ($sk in $rp.Value.skills) { $null = $allKnownSkills.Add($sk) }
}

foreach ($pp in $presetsObj.presets.PSObject.Properties) {
    foreach ($sk in $pp.Value.skills) {
        $checks++
        if (-not $allKnownSkills.Contains($sk)) {
            Write-Host "[FAIL] Preset '$($pp.Name)' references unknown skill not in skill-sources.json: $sk" -ForegroundColor Red
            $fails++
        }
    }
}

# 2. Local built-in skill directory parity & <= 800-line guard
$localSet = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
foreach ($ls in $sourcesObj.local_only_skills) {
    $checks++
    $null = $localSet.Add($ls)
    $smPath = Join-Path $VaultPath ".agents/skills/$ls/SKILL.md"
    if (-not (Test-Path -LiteralPath $smPath)) {
        Write-Host "[FAIL] local_only_skills entry missing physical SKILL.md: $ls" -ForegroundColor Red
        $fails++
    }
}
foreach ($sm in (Get-ChildItem -Path (Join-Path $VaultPath '.agents/skills/*/SKILL.md'))) {
    $checks++
    $lines = (Get-Content -LiteralPath $sm.FullName | Measure-Object -Line).Lines
    if ($lines -gt 800) {
        Write-Host "[FAIL] SKILL.md > 800 lines: $($sm.FullName) ($lines)" -ForegroundColor Red
        $fails++
    }
}

# 3. PowerShell AST syntax validation across all automation scripts
foreach ($psFile in (Get-ChildItem -Path (Join-Path $VaultPath '5. Sistem/3. Otomasi') -Filter '*.ps1' -File)) {
    $checks++
    $tokens = $null
    $parseErrors = $null
    $null = [System.Management.Automation.Language.Parser]::ParseFile($psFile.FullName, [ref]$tokens, [ref]$parseErrors)
    if ($parseErrors -and $parseErrors.Count -gt 0) {
        Write-Host "[FAIL] PowerShell syntax error in $($psFile.Name): $($parseErrors[0].Message)" -ForegroundColor Red
        $fails++
    }
}

# 4. Hygiene: zero em-dash/en-dash & zero hardcoded user-profile paths in core starter files
$emDash = [string][char]0x2014
$enDash = [string][char]0x2013
$coreHygiene = @(
    'README.md', 'INSTALL.md', 'CREDITS-AND-LICENSES.md', 'NOTICE',
    'AGENTS.md', '01 - AI START HERE.md', '.agents/global-rules/karsa-core.md',
    '4. Memori/01-inti-karsa.md', '4. Memori/08-pustaka-skill.md'
)
foreach ($rel in $coreHygiene) {
    $checks++
    $fp = Join-Path $VaultPath $rel
    if (-not (Test-Path -LiteralPath $fp)) { continue }
    $txt = [System.IO.File]::ReadAllText($fp, [System.Text.Encoding]::UTF8)
    if ($txt.Contains($emDash) -or $txt.Contains($enDash)) {
        Write-Host "[FAIL] Em-dash or en-dash found in core file: $rel" -ForegroundColor Red
        $fails++
    }
    if ($txt -match '(?i)C:\\Users\\(?!%USERPROFILE%|<user>)[^\\/\s"]+\\') {
        Write-Host "[FAIL] Hardcoded Windows user path found in public starter file: $rel" -ForegroundColor Red
        $fails++
    }
}

if ($fails -gt 0) {
    Write-Host "[FAIL] Karsa validation failed ($fails error(s) across $checks checks)." -ForegroundColor Red
    exit 1
}
Write-Host "[PASS] Karsa validation passed ($checks checks: files, 0 BOM, JSON, preset parity, PS1 AST, hygiene)." -ForegroundColor Green
exit 0
