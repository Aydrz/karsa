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
    'LICENSE',
    '01 - AI START HERE.md',
    '02 - MASTER DIRECTORY.md',
    'AGENTS.md',
    'GEMINI.md',
    'CLAUDE.md',
    '.gitignore',
    '.agents/global-rules/brain-os-core.md',
    '.agents/skills/ForDoc/SKILL.md',
    '.agents/skills/user-profile/SKILL.md',
    '.agents/skills/malingwarna/SKILL.md',
    '.agents/skills/learn/SKILL.md',
    '.agents/skills/framer-motion-react/SKILL.md',
    '4. Memori/01-brain-synapse.md',
    '4. Memori/07-session-log.md',
    '4. Memori/08-skill-registry.md',
    '4. Memori/13-ai-telemetry-ledger.md',
    '5. Sistem/1. Konfigurasi/skill-sources.json',
    '5. Sistem/3. Otomasi/Bootstrap-Skills.ps1',
    '5. Sistem/3. Otomasi/Install-AntigravitySkills.ps1',
    '5. Sistem/3. Otomasi/Update-VaultAndSkills.ps1'
)

$fails = 0
foreach ($rel in $required) {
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

# Check JSON validity
$null = [System.IO.File]::ReadAllText((Join-Path $VaultPath '5. Sistem/1. Konfigurasi/skill-sources.json'), [System.Text.Encoding]::UTF8) | ConvertFrom-Json

# Check all SKILL.md <= 800 lines
foreach ($sm in (Get-ChildItem -Path (Join-Path $VaultPath '.agents/skills/*/SKILL.md'))) {
    $lines = (Get-Content -LiteralPath $sm.FullName | Measure-Object -Line).Lines
    if ($lines -gt 800) {
        Write-Host "[FAIL] SKILL.md > 800 lines: $($sm.FullName) ($lines)" -ForegroundColor Red
        $fails++
    }
}

if ($fails -gt 0) { exit 1 }
Write-Host "[PASS] Brain OS Starter validation passed ($($required.Count) checks, 0 BOM, JSON valid)." -ForegroundColor Green
exit 0
