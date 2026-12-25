[CmdletBinding()]
param(
    [string]$VaultPath = "",
    [string[]]$Targets = @("antigravity"),
    [string]$Preset = "all",
    [switch]$SafeSync,
    [switch]$Force,
    [switch]$InstallCompanionTools,
    [switch]$Json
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
$PresetsPath      = Join-Path $VaultPath "5. Sistem\1. Konfigurasi\skill-presets.json"
$GlobalRulesDir   = Join-Path $env:USERPROFILE ".gemini\config\rules"
$SuperpowersDir   = Join-Path $env:USERPROFILE ".gemini\config\plugins\superpowers\skills"

if (-not (Test-Path -LiteralPath $VaultSkills)) {
    Write-Error "Folder skill Vault tidak ditemukan: $VaultSkills"
    exit 1
}

# Resolve target runtime skill directories (canonical multi-runtime map)
$RuntimeMap = @{
    "antigravity" = (Join-Path $env:USERPROFILE ".gemini\config\skills")
    "claude"      = (Join-Path $env:USERPROFILE ".claude\skills")
    "codex"       = (Join-Path $env:USERPROFILE ".codex\skills")
    "cursor"      = (Join-Path $env:USERPROFILE ".cursor\skills")
    "agents"      = (Join-Path $env:USERPROFILE ".agents\skills")
}

$resolvedTargets = @()
foreach ($rawT in $Targets) {
    foreach ($t in ($rawT -split ",")) {
        $key = $t.Trim().ToLowerInvariant()
        if (-not $key) { continue }
        if ($RuntimeMap.ContainsKey($key)) {
            $resolvedTargets += [PSCustomObject]@{ Name = $key; Path = $RuntimeMap[$key] }
        } else {
            $resolvedTargets += [PSCustomObject]@{ Name = $key; Path = $t.Trim() }
        }
    }
}
if ($resolvedTargets.Count -eq 0) {
    $resolvedTargets = @([PSCustomObject]@{ Name = "antigravity"; Path = $RuntimeMap["antigravity"] })
}

# Resolve optional named preset allow-list
$presetSet = $null
if ($Preset -and $Preset.ToLowerInvariant() -ne "all") {
    if (-not (Test-Path -LiteralPath $PresetsPath)) {
        Write-Error "File preset tidak ditemukan: $PresetsPath"
        exit 1
    }
    $presetsDoc = [System.IO.File]::ReadAllText($PresetsPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
    $pKey = $Preset.Trim().ToLowerInvariant()
    if (-not ($presetsDoc.presets.PSObject.Properties.Name -contains $pKey)) {
        Write-Error "Preset '$Preset' tidak terdaftar di skill-presets.json."
        exit 1
    }
    $presetSet = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($s in $presetsDoc.presets.$pKey.skills) { [void]$presetSet.Add($s) }
}

function Test-CanonicalSkillDir {
    param([string]$DirPath)
    # Canonical marker: SKILL.md (legacy fallback: skill.md). Never treat README.md or CLAUDE.md as skill markers.
    return (Test-Path -LiteralPath (Join-Path $DirPath "SKILL.md")) -or (Test-Path -LiteralPath (Join-Path $DirPath "skill.md"))
}

if (-not $Json) {
    Write-Host "====================================================" -ForegroundColor Cyan
    Write-Host " KARSA - INSTALL GLOBAL RULES & SKILLS" -ForegroundColor Cyan
    Write-Host "====================================================" -ForegroundColor Cyan
}

# 1. Sync modular Global Rules (when antigravity is included)
$deployedRules = 0
if ($resolvedTargets | Where-Object { $_.Name -eq "antigravity" }) {
    if (-not (Test-Path -LiteralPath $GlobalRulesDir)) { New-Item -ItemType Directory -Path $GlobalRulesDir -Force | Out-Null }
    if (Test-Path -LiteralPath $VaultGlobalRules) {
        foreach ($rf in (Get-ChildItem -LiteralPath $VaultGlobalRules -Filter "*.md" -File)) {
            $content = [System.IO.File]::ReadAllText($rf.FullName, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
            [System.IO.File]::WriteAllText((Join-Path $GlobalRulesDir $rf.Name), $content, $utf8NoBom)
            $deployedRules++
        }
    }
}

# 2. Mirror Vault skills safely to each target runtime with ownership stamps & conflict protection
$mirroredTotal = 0
$skippedSakha = @()
$conflicts = @()
$todayIso = (Get-Date).ToString("yyyy-MM-dd")

foreach ($rt in $resolvedTargets) {
    if (-not (Test-Path -LiteralPath $rt.Path)) { New-Item -ItemType Directory -Path $rt.Path -Force | Out-Null }
    foreach ($sd in (Get-ChildItem -LiteralPath $VaultSkills -Directory)) {
        if (-not (Test-CanonicalSkillDir -DirPath $sd.FullName)) { continue }
        if ($null -ne $presetSet -and -not $presetSet.Contains($sd.Name)) { continue }
        if ($rt.Name -eq "antigravity" -and (Test-Path -LiteralPath (Join-Path $SuperpowersDir "$($sd.Name)\SKILL.md"))) { continue }

        $dest = Join-Path $rt.Path $sd.Name
        $sakhaStamp = Join-Path $dest ".sakha-managed.json"
        $karsaStamp = Join-Path $dest ".karsa-managed.json"

        # Never clobber a user's Sakha-transformed companion skill folder
        if (Test-Path -LiteralPath $sakhaStamp) {
            $skippedSakha += [PSCustomObject]@{ target = $rt.Name; skill = $sd.Name; path = $dest; reason = "sakha-managed" }
            continue
        }

        # SafeSync / non-Antigravity conflict guard: refuse overwriting unmanaged existing folders unless -Force
        $needConflictGuard = $SafeSync -or ($rt.Name -ne "antigravity")
        if ($needConflictGuard -and -not $Force -and (Test-Path -LiteralPath $dest) -and -not (Test-Path -LiteralPath $karsaStamp)) {
            $conflicts += [PSCustomObject]@{ target = $rt.Name; skill = $sd.Name; path = $dest; reason = "exists and is not Karsa-managed (pass -Force to adopt)" }
            continue
        }

        if (-not (Test-Path -LiteralPath $dest)) { New-Item -ItemType Directory -Path $dest -Force | Out-Null }
        foreach ($f in (Get-ChildItem -LiteralPath $sd.FullName -Recurse -File | Where-Object { $_.Name -notin @('desktop.ini', '.DS_Store', 'Thumbs.db') })) {
            $rel = $f.FullName.Substring($sd.FullName.Length).TrimStart('\', '/')
            $tf = Join-Path $dest $rel
            $tp = Split-Path -Parent $tf
            if (-not (Test-Path -LiteralPath $tp)) { New-Item -ItemType Directory -Path $tp -Force | Out-Null }
            Copy-Item -LiteralPath $f.FullName -Destination $tf -Force
        }
        $stampObj = @{
            managed_by = "karsa"
            skill      = $sd.Name
            source     = ".agents/skills/$($sd.Name)"
            updated_at = $todayIso
        } | ConvertTo-Json -Depth 3
        [System.IO.File]::WriteAllText($karsaStamp, ($stampObj + "`n"), $utf8NoBom)
        $mirroredTotal++
    }
}

# 3. Workspace .agents/skills.json
$wsSkillsJson = @{ entries = @(@{ path = ".agents/skills" }) } | ConvertTo-Json -Depth 5
[System.IO.File]::WriteAllText((Join-Path $VaultPath ".agents\skills.json"), ($wsSkillsJson + "`n"), $utf8NoBom)

# 4. Optional companion CLI auto-install (codegraph MIT & context-mode ELv2)
$companionStatus = [ordered]@{ codegraph = "absent"; context_mode = "absent" }
$cgCmd = Get-Command codegraph -ErrorAction SilentlyContinue
$cgLocal = Join-Path $env:LOCALAPPDATA "codegraph\current\bin\codegraph.cmd"
if ($cgCmd -or (Test-Path -LiteralPath $cgLocal)) {
    $companionStatus.codegraph = "installed"
} elseif ($InstallCompanionTools) {
    try {
        $cgInstaller = Invoke-RestMethod -Uri "https://raw.githubusercontent.com/colbymchenry/codegraph/main/install.ps1"
        Invoke-Expression $cgInstaller
        $companionStatus.codegraph = "installed"
    } catch {
        $companionStatus.codegraph = "install_failed"
    }
}

$cmCmd = Get-Command context-mode -ErrorAction SilentlyContinue
if ($cmCmd) {
    $companionStatus.context_mode = "installed"
} elseif ($InstallCompanionTools) {
    $nodeCmd = Get-Command node -ErrorAction SilentlyContinue
    $nodeOk = $false
    if ($nodeCmd) {
        try {
            $nv = (& $nodeCmd.Source -v 2>$null).Trim()
            if ($nv -match '^v(\d+)\.(\d+)\.(\d+)') {
                if ([int]$Matches[1] -gt 24 -or ([int]$Matches[1] -eq 24 -and [int]$Matches[2] -ge 15)) { $nodeOk = $true }
            }
        } catch {}
    }
    if ($nodeOk) {
        $npmCmd = Get-Command npm -ErrorAction SilentlyContinue
        if ($npmCmd) {
            $prevErr = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
            try { & $npmCmd.Source i -g context-mode 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevErr }
            if ($LASTEXITCODE -eq 0) { $companionStatus.context_mode = "installed" } else { $companionStatus.context_mode = "install_failed" }
        }
    } else {
        $companionStatus.context_mode = "skipped_node_below_24_15"
    }
}

$ok = ($conflicts.Count -eq 0)
if ($Json) {
    $outObj = [PSCustomObject]@{
        ok             = $ok
        code           = $(if ($ok) { "OK" } else { "TARGET_CONFLICT" })
        preset         = $Preset
        targets        = @($resolvedTargets | ForEach-Object { $_.Name })
        deployed_rules = $deployedRules
        mirrored_count = $mirroredTotal
        skipped_sakha  = $skippedSakha
        conflicts      = $conflicts
        companion_cli  = $companionStatus
    }
    Write-Output ($outObj | ConvertTo-Json -Depth 6)
} else {
    if ($skippedSakha.Count -gt 0) {
        Write-Host "[INFO] $($skippedSakha.Count) folder Sakha-managed dilindungi tanpa ditimpa." -ForegroundColor Yellow
    }
    if ($conflicts.Count -gt 0) {
        Write-Host "[WARN] TARGET_CONFLICT: $($conflicts.Count) folder non-Karsa dilewati (jalankan dengan -Force bila ingin mengadopsi):" -ForegroundColor Yellow
        foreach ($c in $conflicts) { Write-Host "  - $($c.path) ($($c.reason))" -ForegroundColor Yellow }
    }
    Write-Host "[SUCCESS] $deployedRules Global Rules & $mirroredTotal Skills disinkronkan (Preset=$Preset, UTF-8 No-BOM)." -ForegroundColor Green
}

if (-not $ok) { exit 2 }
exit 0
