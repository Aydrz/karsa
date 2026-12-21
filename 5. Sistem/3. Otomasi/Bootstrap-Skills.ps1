[CmdletBinding()]
param(
    [string]$VaultPath = "",
    [switch]$SkipGlobalMirror
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if (-not $VaultPath) {
    $VaultPath = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
}
$resolvedVault = (Resolve-Path -LiteralPath $VaultPath).Path
$sourcesPath = Join-Path $resolvedVault "5. Sistem\1. Konfigurasi\skill-sources.json"
$skillsRoot = Join-Path $resolvedVault ".agents\skills"
$globalSkillsRoot = Join-Path $env:USERPROFILE ".gemini\config\skills"
$superpowersPluginDir = Join-Path $env:USERPROFILE ".gemini\config\plugins\superpowers\skills"
$scratchRoot = Join-Path $env:TEMP "karsa-bootstrap"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$gitExe = "git"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    $gitCandidate = "C:\Program Files\Git\cmd\git.exe"
    if (Test-Path -LiteralPath $gitCandidate) { $gitExe = $gitCandidate }
    else { Write-Error "git.exe tidak ditemukan. Install Git terlebih dahulu: https://git-scm.com/"; exit 1 }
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
    if (-not (Test-Path -LiteralPath $srcSkillMd)) { return @{ Ok = $false; Reason = "SKILL.md tidak ditemukan" } }
    $lineCount = (Get-Content -LiteralPath $srcSkillMd | Measure-Object -Line).Lines
    if ($lineCount -gt 800) { return @{ Ok = $false; Reason = "SKILL.md > 800 baris ($lineCount)" } }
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
        if ($item.Extension -in @('.md', '.txt', '.json', '.ps1', '.py', '.ts', '.tsx', '.js', '.mjs')) {
            $raw = [System.IO.File]::ReadAllText($item.FullName, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
            [System.IO.File]::WriteAllText($targetFile, $raw, $utf8NoBom)
        } else {
            Copy-Item -LiteralPath $item.FullName -Destination $targetFile -Force
        }
    }
    return @{ Ok = $true; Lines = $lineCount }
}

$registry = [System.IO.File]::ReadAllText($sourcesPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
if (-not (Test-Path -LiteralPath $scratchRoot)) { New-Item -ItemType Directory -Path $scratchRoot -Force | Out-Null }
if (-not $SkipGlobalMirror -and -not (Test-Path -LiteralPath $globalSkillsRoot)) {
    New-Item -ItemType Directory -Path $globalSkillsRoot -Force | Out-Null
}

Write-Host "====================================================" -ForegroundColor Cyan
Write-Host " KARSA - BOOTSTRAP 49 UPSTREAM SKILLS + AUTO-SYNC REFERENCES" -ForegroundColor Cyan
Write-Host " Vault : $resolvedVault" -ForegroundColor Gray
Write-Host "====================================================" -ForegroundColor Cyan

$installed = 0
$skipped = 0
$failed = [System.Collections.Generic.List[string]]::new()

# Mirror local skills to global first
if (-not $SkipGlobalMirror) {
    foreach ($lsk in $registry.local_only_skills) {
        $lsrc = Join-Path $skillsRoot $lsk
        if (Test-Path -LiteralPath (Join-Path $lsrc "SKILL.md")) {
            $null = Copy-CleanSkillTree -SrcDir $lsrc -DestDir (Join-Path $globalSkillsRoot $lsk)
        }
    }
}

$prevLfs = $env:GIT_LFS_SKIP_SMUDGE
$env:GIT_LFS_SKIP_SMUDGE = '1'
try {
    foreach ($prop in $registry.repos.PSObject.Properties) {
        $slug = $prop.Name
        $entry = $prop.Value
        $tempDir = Join-Path $scratchRoot ($slug -replace '[^A-Za-z0-9_-]', '_')
        Remove-DirSafe -PathToRemove $tempDir

        if ($entry.update_mode -eq "sync_reference") {
            Write-Host "`n[REF]   $slug -> $($entry.reference_target)..." -ForegroundColor Cyan
        } else {
            Write-Host "`n[FETCH] $slug ($($entry.skills.Count) skill)..." -ForegroundColor Yellow
        }
        $prevErr = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        & $gitExe -c filter.lfs.smudge= -c filter.lfs.process= -c filter.lfs.required=false -c core.longpaths=true clone --quiet --depth 1 --single-branch $entry.url $tempDir 2>&1 | Out-Null
        $cloneCode = $LASTEXITCODE
        $ErrorActionPreference = $prevErr

        if ($cloneCode -ne 0) {
            $failed.Add($slug)
            Write-Host "  [ERR] Gagal clone $slug" -ForegroundColor Red
            continue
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
                Write-Host "  [SKIP] $sk (folder SKILL.md tidak ditemukan di struktur upstream)" -ForegroundColor DarkYellow
                continue
            }
            $res = Copy-CleanSkillTree -SrcDir $srcDir -DestDir (Join-Path $skillsRoot $sk) -ExcludePaths $repoExcludes
            if ($res.Ok) {
                $installed++
                Write-Host "  [OK]   $sk ($($res.Lines) baris)" -ForegroundColor Green
                if (-not $SkipGlobalMirror) {
                    $inPlugin = Test-Path -LiteralPath (Join-Path $superpowersPluginDir "$sk\SKILL.md")
                    if (-not $inPlugin) {
                        $null = Copy-CleanSkillTree -SrcDir $srcDir -DestDir (Join-Path $globalSkillsRoot $sk) -ExcludePaths $repoExcludes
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
    Remove-DirSafe -PathToRemove $scratchRoot
}

Write-Host "`n====================================================" -ForegroundColor Cyan
Write-Host " BOOTSTRAP SELESAI: $installed dipasang | $skipped dilewati | $($failed.Count) gagal" -ForegroundColor Green
Write-Host " Kredit penuh 21 repositori upstream ada di CREDITS-AND-LICENSES.md" -ForegroundColor Gray
Write-Host "====================================================" -ForegroundColor Cyan
if ($failed.Count -gt 0) { exit 1 }
exit 0
