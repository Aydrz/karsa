[CmdletBinding()]
param(
    [string]$VaultPath = "",
    [switch]$SkipGlobalMirror,
    [switch]$InstallCompanionTools,
    [switch]$WireMcp,
    [switch]$RegisterAutoUpdate,
    [switch]$FullSetup
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ($FullSetup) {
    $InstallCompanionTools = $true
    $WireMcp = $true
    $RegisterAutoUpdate = $true
}

if (-not $VaultPath) {
    $VaultPath = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
}
$resolvedVault = (Resolve-Path -LiteralPath $VaultPath).Path
$sourcesPath = Join-Path $resolvedVault "5. Sistem\1. Konfigurasi\skill-sources.json"
$skillsRoot = Join-Path $resolvedVault ".agents\skills"
$globalSkillsRoot = Join-Path $env:USERPROFILE ".gemini\config\skills"
$superpowersPluginDir = Join-Path $env:USERPROFILE ".gemini\config\plugins\superpowers\skills"
$scratchRoot = Join-Path $env:TEMP ("karsa-bootstrap-" + [guid]::NewGuid().ToString("N").Substring(0, 8))
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$gitExe = "git"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    $gitCandidate = "C:\Program Files\Git\cmd\git.exe"
    if (Test-Path -LiteralPath $gitCandidate) { $gitExe = $gitCandidate }
    else { Write-Error "git.exe not found. Install Git first: https://git-scm.com/"; exit 1 }
}

function Remove-DirSafe {
    param([string]$PathToRemove)
    if (-not (Test-Path -LiteralPath $PathToRemove)) { return }
    try {
        Remove-Item -LiteralPath $PathToRemove -Recurse -Force -ErrorAction Stop
    } catch {
        $longPath = if ($PathToRemove -notlike '\\?\*') { "\\?\$PathToRemove" } else { $PathToRemove }
        cmd.exe /c "rmdir /s /q `"$longPath`"" 2>&1 | Out-Null
    }
}

function Find-SkillSourceDir {
    param([string]$RepoDir, [string]$SkillName, $PathMap = $null)
    if ($null -ne $PathMap -and $PathMap.PSObject.Properties.Name -contains $SkillName) {
        $mappedRel = $PathMap.$SkillName -replace '/', '\'
        $mappedPath = Join-Path $RepoDir $mappedRel
        if (Test-Path -LiteralPath (Join-Path $mappedPath "SKILL.md")) { return $mappedPath }
    }
    foreach ($c in @(
        (Join-Path $RepoDir "skills\$SkillName"),
        (Join-Path $RepoDir ".agents\skills\$SkillName"),
        (Join-Path $RepoDir ".claude\skills\$SkillName"),
        (Join-Path $RepoDir $SkillName)
    )) {
        if (Test-Path -LiteralPath (Join-Path $c "SKILL.md")) { return $c }
    }
    $nested = Get-ChildItem -LiteralPath $RepoDir -Filter "SKILL.md" -Recurse -File -ErrorAction SilentlyContinue |
        Where-Object { $_.FullName -notmatch '\\\.git\\' -and $_.Directory.Name -eq $SkillName } |
        Select-Object -First 1
    if ($nested) { return $nested.Directory.FullName }
    if (Test-Path -LiteralPath (Join-Path $RepoDir "SKILL.md")) { return $RepoDir }
    return $null
}

function Copy-CleanSkillTree {
    param([string]$SrcDir, [string]$DestDir, [string[]]$ExcludePaths = @())
    $resolvedSrc = (Get-Item -LiteralPath $SrcDir).FullName.TrimEnd('\', '/')
    $srcSkillMd = Join-Path $resolvedSrc "SKILL.md"
    if (-not (Test-Path -LiteralPath $srcSkillMd)) { return @{ Ok = $false; Reason = "SKILL.md not found" } }
    $lineCount = (Get-Content -LiteralPath $srcSkillMd | Measure-Object -Line).Lines
    if ($lineCount -gt 800) { return @{ Ok = $false; Reason = "SKILL.md > 800 lines ($lineCount)" } }
    if (-not (Test-Path -LiteralPath $DestDir)) { New-Item -ItemType Directory -Path $DestDir -Force | Out-Null }

    $skipDirs = '\\(\.git|cases|examples|evals|node_modules|__pycache__)\\'
    $items = Get-ChildItem -LiteralPath $resolvedSrc -Recurse -File | Where-Object {
        $_.FullName -notmatch $skipDirs -and $_.Name -notin @('.DS_Store', 'Thumbs.db', 'desktop.ini')
    }
    foreach ($item in $items) {
        $rel = $item.FullName.Substring($resolvedSrc.Length).TrimStart('\', '/')
        $relNorm = $rel -replace '\\', '/'
        $skip = $false
        foreach ($ex in $ExcludePaths) {
            $exNorm = ($ex -replace '\\', '/').Trim('/')
            if ($relNorm -eq $exNorm -or $relNorm.StartsWith("$exNorm/")) { $skip = $true; break }
        }
        if ($skip) { continue }
        $targetFile = Join-Path $DestDir $rel
        $targetParent = Split-Path -Parent $targetFile
        if (-not (Test-Path -LiteralPath $targetParent)) { New-Item -ItemType Directory -Path $targetParent -Force | Out-Null }
        if ($item.Extension -in @('.md', '.txt', '.json', '.ps1', '.py', '.ts', '.tsx', '.js', '.mjs', '.yml', '.yaml')) {
            $raw = [System.IO.File]::ReadAllText($item.FullName, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
            [System.IO.File]::WriteAllText($targetFile, $raw, $utf8NoBom)
        } else {
            Copy-Item -LiteralPath $item.FullName -Destination $targetFile -Force
        }
    }
    return @{ Ok = $true; Lines = $lineCount }
}

$registry = [System.IO.File]::ReadAllText($sourcesPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
$repoCount = @($registry.repos.PSObject.Properties).Count
$upstreamCount = 0
$refCount = 0
foreach ($rp in $registry.repos.PSObject.Properties) {
    if ($rp.Value.update_mode -eq "sync_reference") { $refCount++ }
    $upstreamCount += @($rp.Value.skills).Count
}

if (-not (Test-Path -LiteralPath $scratchRoot)) { New-Item -ItemType Directory -Path $scratchRoot -Force | Out-Null }
if (-not $SkipGlobalMirror -and -not (Test-Path -LiteralPath $globalSkillsRoot)) {
    New-Item -ItemType Directory -Path $globalSkillsRoot -Force | Out-Null
}

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " KARSA - BOOTSTRAP $upstreamCount UPSTREAM SKILLS + $refCount REFERENCES" -ForegroundColor Cyan
Write-Host " Vault : $resolvedVault" -ForegroundColor Gray
Write-Host " Mode  : $(if ($FullSetup) { 'FullSetup (Skills + CLI + MCP + Task)' } else { 'Safe Default (Skills & References only; zero OS mutations)' })" -ForegroundColor Gray
Write-Host "====================================================" -ForegroundColor Cyan

$installed = 0
$refsSynced = 0
$skipped = 0
$failed = [System.Collections.Generic.List[string]]::new()
$todayIso = (Get-Date).ToString("yyyy-MM-dd")
$nowIso = (Get-Date).ToString("yyyy-MM-dd HH:mm")

# Mirror built-in local skills to global first (unless -SkipGlobalMirror)
if (-not $SkipGlobalMirror) {
    foreach ($lsk in $registry.local_only_skills) {
        $lsrc = Join-Path $skillsRoot $lsk
        $gDest = Join-Path $globalSkillsRoot $lsk
        if ((Test-Path -LiteralPath (Join-Path $lsrc "SKILL.md")) -and -not (Test-Path -LiteralPath (Join-Path $gDest ".sakha-managed.json"))) {
            $null = Copy-CleanSkillTree -SrcDir $lsrc -DestDir $gDest
        }
    }
}

$prevLfs = $env:GIT_LFS_SKIP_SMUDGE
$prevPrompt = $env:GIT_TERMINAL_PROMPT
$env:GIT_LFS_SKIP_SMUDGE = '1'
$env:GIT_TERMINAL_PROMPT = '0'
try {
    foreach ($prop in $registry.repos.PSObject.Properties) {
        $slug = $prop.Name
        $entry = $prop.Value
        $tempDir = Join-Path $scratchRoot ($slug -replace '[^A-Za-z0-9_-]', '_')
        Remove-DirSafe -PathToRemove $tempDir

        if ($entry.update_mode -eq "sync_reference") {
            Write-Host "`n[REF]   $slug -> $($entry.reference_target)..." -ForegroundColor Cyan
            $refSourceRel = if ($entry.PSObject.Properties.Name -contains 'reference_source' -and $entry.reference_source) { $entry.reference_source } else { "README.md" }
            $refTargetRel = if ($entry.PSObject.Properties.Name -contains 'reference_target' -and $entry.reference_target) { $entry.reference_target } else { "" }
            $destFile = if ($refTargetRel) { Join-Path $resolvedVault ($refTargetRel -replace '/', '\') } else { "" }
            $fastSynced = $false
            if ($destFile -and (Test-Path -LiteralPath $destFile)) {
                $rawUrl = "https://raw.githubusercontent.com/$slug/HEAD/$($refSourceRel -replace '\\', '/')"
                try {
                    $resp = Invoke-WebRequest -Uri $rawUrl -UseBasicParsing -TimeoutSec 25
                    $upstreamRaw = ([string]$resp.Content).TrimStart([char]0xFEFF)
                    $upstreamClean = $upstreamRaw.Replace([string][char]0x2014, ' - ').Replace([string][char]0x2013, '-').Replace('[[', '[').Replace(']]', ']')
                    $existingRaw = [System.IO.File]::ReadAllText($destFile, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
                    $marker = '<!-- KARSA-AUTO-SYNC-START -->'
                    $markerIdx = $existingRaw.IndexOf($marker)
                    if ($markerIdx -ge 0) {
                        $headerPart = $existingRaw.Substring(0, $markerIdx + $marker.Length)
                        $headerPart = $headerPart -replace '(?m)^updated:\s*[^\r\n]+', "updated: $todayIso"
                        $combined = $headerPart + "`n`n" + $upstreamClean.Trim() + "`n"
                        [System.IO.File]::WriteAllText($destFile, $combined, $utf8NoBom)
                        $refsSynced++
                        $entry.last_checked = $nowIso
                        $entry.last_updated = $todayIso
                        Write-Host "  [OK]   Reference fast-synced: $refTargetRel" -ForegroundColor Green
                        $fastSynced = $true
                    }
                } catch {}
            }
            if ($fastSynced) { continue }
        } else {
            Write-Host "`n[FETCH] $slug ($($entry.skills.Count) skill)..." -ForegroundColor Yellow
        }

        $prevErr = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        & $gitExe -c filter.lfs.smudge= -c filter.lfs.process= -c filter.lfs.required=false -c core.longpaths=true clone --quiet --depth 1 --single-branch $entry.url $tempDir 2>&1 | Out-Null
        $cloneCode = $LASTEXITCODE
        $ErrorActionPreference = $prevErr

        if ($cloneCode -ne 0) {
            $failed.Add($slug)
            Write-Host "  [ERR]  Failed to clone $slug" -ForegroundColor Red
            continue
        }

        $prevErr = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        $clonedSha = (& $gitExe -C $tempDir rev-parse HEAD 2>$null | Out-String).Trim()
        $ErrorActionPreference = $prevErr
        if ($clonedSha) {
            $entry.last_sha = $clonedSha
            $entry.last_checked = $nowIso
            $entry.last_updated = $todayIso
        }

        if ($entry.update_mode -eq "sync_reference") {
            $refSourceRel = if ($entry.PSObject.Properties.Name -contains 'reference_source' -and $entry.reference_source) { $entry.reference_source } else { "README.md" }
            $refTargetRel = if ($entry.PSObject.Properties.Name -contains 'reference_target' -and $entry.reference_target) { $entry.reference_target } else { "" }
            $srcFile = Join-Path $tempDir ($refSourceRel -replace '/', '\')
            $destFile = if ($refTargetRel) { Join-Path $resolvedVault ($refTargetRel -replace '/', '\') } else { "" }
            if ($destFile -and (Test-Path -LiteralPath $srcFile) -and (Test-Path -LiteralPath $destFile)) {
                $upstreamRaw = [System.IO.File]::ReadAllText($srcFile, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
                $upstreamClean = $upstreamRaw.Replace([string][char]0x2014, ' - ').Replace([string][char]0x2013, '-').Replace('[[', '[').Replace(']]', ']')
                $existingRaw = [System.IO.File]::ReadAllText($destFile, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
                $marker = '<!-- KARSA-AUTO-SYNC-START -->'
                $markerIdx = $existingRaw.IndexOf($marker)
                if ($markerIdx -ge 0) {
                    $headerPart = $existingRaw.Substring(0, $markerIdx + $marker.Length)
                    $combined = $headerPart + "`n`n" + $upstreamClean.Trim() + "`n"
                    [System.IO.File]::WriteAllText($destFile, $combined, $utf8NoBom)
                    $refsSynced++
                    Write-Host "  [OK]   Reference synced: $refTargetRel" -ForegroundColor Green
                }
            }
            Remove-DirSafe -PathToRemove $tempDir
            continue
        }

        $repoMap = if ($entry.PSObject.Properties.Name -contains 'path_map') { $entry.path_map } else { $null }
        $repoExcludes = if ($entry.PSObject.Properties.Name -contains 'exclude_paths') { @($entry.exclude_paths) } else { @() }
        foreach ($sk in $entry.skills) {
            $srcDir = Find-SkillSourceDir -RepoDir $tempDir -SkillName $sk -PathMap $repoMap
            if (-not $srcDir) {
                $skipped++
                Write-Host "  [SKIP] $sk (SKILL.md folder not found in upstream layout)" -ForegroundColor DarkYellow
                continue
            }
            $res = Copy-CleanSkillTree -SrcDir $srcDir -DestDir (Join-Path $skillsRoot $sk) -ExcludePaths $repoExcludes
            if ($res.Ok) {
                $installed++
                Write-Host "  [OK]   $sk ($($res.Lines) lines)" -ForegroundColor Green
                if (-not $SkipGlobalMirror) {
                    $inPlugin = Test-Path -LiteralPath (Join-Path $superpowersPluginDir "$sk\SKILL.md")
                    $gDest = Join-Path $globalSkillsRoot $sk
                    if (-not $inPlugin -and -not (Test-Path -LiteralPath (Join-Path $gDest ".sakha-managed.json"))) {
                        $null = Copy-CleanSkillTree -SrcDir $srcDir -DestDir $gDest -ExcludePaths $repoExcludes
                    }
                }
            } else {
                $skipped++
                Write-Host "  [SKIP] $sk : $($res.Reason)" -ForegroundColor DarkYellow
            }
        }
        Remove-DirSafe -PathToRemove $tempDir
    }
} finally {
    if ($null -eq $prevLfs) { Remove-Item Env:GIT_LFS_SKIP_SMUDGE -ErrorAction SilentlyContinue } else { $env:GIT_LFS_SKIP_SMUDGE = $prevLfs }
    if ($null -eq $prevPrompt) { Remove-Item Env:GIT_TERMINAL_PROMPT -ErrorAction SilentlyContinue } else { $env:GIT_TERMINAL_PROMPT = $prevPrompt }
    Remove-DirSafe -PathToRemove $scratchRoot
}

$registry.updated = $todayIso
[System.IO.File]::WriteAllText($sourcesPath, (($registry | ConvertTo-Json -Depth 8) + "`n"), $utf8NoBom)

# Opt-in Step A: Install Companion CLIs (only when -InstallCompanionTools or -FullSetup is explicitly passed)
if ($InstallCompanionTools) {
    Write-Host "`n--- [Opt-In: Companion CLI Install: codegraph (MIT) & context-mode (ELv2)] ---" -ForegroundColor Cyan
    $cgCmd = Get-Command codegraph -ErrorAction SilentlyContinue
    $cgLocal = Join-Path $env:LOCALAPPDATA "codegraph\current\bin\codegraph.cmd"
    if (-not $cgCmd -and -not (Test-Path -LiteralPath $cgLocal)) {
        try {
            Write-Host " [CLI] Installing codegraph standalone bundle (colbymchenry/codegraph, MIT)..." -ForegroundColor Yellow
            $cgScript = Invoke-RestMethod -Uri "https://raw.githubusercontent.com/colbymchenry/codegraph/main/install.ps1"
            Invoke-Expression $cgScript
            Write-Host " [OK]  codegraph CLI installed." -ForegroundColor Green
        } catch {
            Write-Host " [WARN] codegraph CLI install skipped: $_" -ForegroundColor DarkYellow
        }
    } else {
        Write-Host " [OK]  codegraph CLI already installed." -ForegroundColor Green
    }

    $cmCmd = Get-Command context-mode -ErrorAction SilentlyContinue
    if (-not $cmCmd) {
        $nodeCmd = Get-Command node -ErrorAction SilentlyContinue
        $nodeOk = $false; $nodeRaw = "none"
        if ($nodeCmd) {
            try {
                $nodeRaw = (& $nodeCmd.Source -v 2>$null).Trim()
                if ($nodeRaw -match '^v(\d+)\.(\d+)\.(\d+)') {
                    $maj = [int]$Matches[1]; $min = [int]$Matches[2]
                    if ($maj -gt 24 -or ($maj -eq 24 -and $min -ge 15)) { $nodeOk = $true }
                }
            } catch {}
        }
        if ($nodeOk) {
            $npmCmd = Get-Command npm -ErrorAction SilentlyContinue
            if ($npmCmd) {
                Write-Host " [CLI] Installing context-mode local OSS plugin (mksglu/context-mode, ELv2)..." -ForegroundColor Yellow
                $prevErr = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
                try { & $npmCmd.Source i -g context-mode } finally { $ErrorActionPreference = $prevErr }
                if ($LASTEXITCODE -eq 0) {
                    Write-Host " [OK]  context-mode installed." -ForegroundColor Green
                } else {
                    Write-Host " [WARN] context-mode npm install returned exit $LASTEXITCODE (non-fatal)." -ForegroundColor DarkYellow
                }
            }
        } else {
            Write-Host " [INFO] context-mode v2 requires Node >= 24.15.0 (detected: $nodeRaw). Fallback sandbox discipline remains active via skill context-mode." -ForegroundColor Gray
        }
    } else {
        Write-Host " [OK]  context-mode CLI already installed." -ForegroundColor Green
    }
}

# Opt-in Step B: Wire MCP Server Entries cleanly into ~/.gemini/config/mcp_config.json (only when -WireMcp or -FullSetup)
if ($WireMcp) {
    $mcpConfigPath = Join-Path $env:USERPROFILE ".gemini\config\mcp_config.json"
    $mcpParent = Split-Path -Parent $mcpConfigPath
    if (Test-Path -LiteralPath $mcpParent) {
        $mcpObj = if (Test-Path -LiteralPath $mcpConfigPath) {
            [System.IO.File]::ReadAllText($mcpConfigPath, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF) | ConvertFrom-Json
        } else {
            [PSCustomObject]@{ mcpServers = [PSCustomObject]@{} }
        }
        if (-not ($mcpObj.PSObject.Properties.Name -contains 'mcpServers') -or $null -eq $mcpObj.mcpServers) {
            $mcpObj | Add-Member -NotePropertyName 'mcpServers' -NotePropertyValue ([PSCustomObject]@{}) -Force
        }
        $mcpChanged = $false

        $cgBin = Join-Path $env:LOCALAPPDATA "codegraph\current\bin\codegraph.cmd"
        $cgCmdObj = Get-Command codegraph -ErrorAction SilentlyContinue
        $cgResolved = if (Test-Path -LiteralPath $cgBin) { $cgBin } elseif ($cgCmdObj) { $cgCmdObj.Source } else { $null }
        if ($cgResolved -and -not ($mcpObj.mcpServers.PSObject.Properties.Name -contains 'codegraph')) {
            $mcpObj.mcpServers | Add-Member -NotePropertyName 'codegraph' -NotePropertyValue ([PSCustomObject]@{
                command = $cgResolved
                args    = @('serve', '--mcp')
            }) -Force
            $mcpChanged = $true
            Write-Host " [MCP] Added 'codegraph' to $mcpConfigPath" -ForegroundColor Green
        }

        $nodeCmdObj = Get-Command node -ErrorAction SilentlyContinue
        $npmCmdObj = Get-Command npm -ErrorAction SilentlyContinue
        if ($nodeCmdObj -and $npmCmdObj -and -not ($mcpObj.mcpServers.PSObject.Properties.Name -contains 'context-mode')) {
            try {
                $npmPfx = (& $npmCmdObj.Source prefix -g 2>$null).Trim()
                $cmServerJs = Join-Path $npmPfx "node_modules\context-mode\server.mjs"
                if (Test-Path -LiteralPath $cmServerJs) {
                    $mcpObj.mcpServers | Add-Member -NotePropertyName 'context-mode' -NotePropertyValue ([PSCustomObject]@{
                        command = $nodeCmdObj.Source
                        args    = @($cmServerJs, '--agent', 'gemini')
                    }) -Force
                    $mcpChanged = $true
                    Write-Host " [MCP] Added 'context-mode' to $mcpConfigPath" -ForegroundColor Green
                }
            } catch {}
        }

        if ($mcpChanged) {
            [System.IO.File]::WriteAllText($mcpConfigPath, (($mcpObj | ConvertTo-Json -Depth 8) + "`n"), $utf8NoBom)
        }
    }
}

# Opt-in Step C: Register Windows Task Scheduler weekly auto-updater (only when -RegisterAutoUpdate or -FullSetup)
if ($RegisterAutoUpdate) {
    $regTaskScript = Join-Path $PSScriptRoot "Register-KarsaAutoUpdate.ps1"
    if (Test-Path -LiteralPath $regTaskScript) {
        try {
            & $regTaskScript -VaultPath $resolvedVault
        } catch {
            Write-Host " [WARN] Auto-update Task Scheduler registration skipped: $_" -ForegroundColor DarkYellow
        }
    }
}

Write-Host "`n====================================================" -ForegroundColor Cyan
Write-Host " BOOTSTRAP COMPLETE: $installed skills | $refsSynced refs | $skipped skipped | $($failed.Count) failed" -ForegroundColor $(if ($failed.Count -eq 0 -and $skipped -eq 0) { 'Green' } else { 'Yellow' })
Write-Host " Full upstream credits for $repoCount repositories: CREDITS-AND-LICENSES.md" -ForegroundColor Gray
if (-not ($InstallCompanionTools -or $WireMcp -or $RegisterAutoUpdate)) {
    Write-Host " Optional: re-run with -FullSetup (or -InstallCompanionTools -WireMcp -RegisterAutoUpdate) to also install CLIs, wire MCP, and schedule weekly updates." -ForegroundColor Gray
}
Write-Host "====================================================" -ForegroundColor Cyan
if ($failed.Count -gt 0 -or $skipped -gt 0) { exit 1 }
exit 0
