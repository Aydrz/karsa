[CmdletBinding()]
param(
    [string]$VaultPath = "",
    [switch]$CheckOnly,
    [switch]$ForceSync,
    [string]$SkillFilter = "",
    [switch]$SkipCompanionCli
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
$scratchRoot = Join-Path $env:TEMP "karsa-skill-updates"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)

$gitExe = "git"
if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    $gitCandidate = "C:\Program Files\Git\cmd\git.exe"
    if (Test-Path -LiteralPath $gitCandidate) { $gitExe = $gitCandidate }
    else { Write-Error "git.exe tidak ditemukan."; exit 1 }
}

function Remove-DirSafe {
    param([string]$PathToRemove)
    if (-not (Test-Path -LiteralPath $PathToRemove)) { return }
    try { Remove-Item -LiteralPath $PathToRemove -Recurse -Force -ErrorAction Stop }
    catch {
        $longPath = if ($PathToRemove -notlike '\\?\*') { "\\?\$PathToRemove" } else { $PathToRemove }
        cmd.exe /c "rmdir /s /q `"$longPath`"" 2>&1 | Out-Null
    }
}

function Invoke-GitSafe {
    param([string[]]$GitArgs)
    $prevPref = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $prevLfs = $env:GIT_LFS_SKIP_SMUDGE; $env:GIT_LFS_SKIP_SMUDGE = '1'
    $prevPrompt = $env:GIT_TERMINAL_PROMPT; $env:GIT_TERMINAL_PROMPT = '0'
    try {
        $out = & $gitExe @GitArgs 2>&1
        return @{ Code = $LASTEXITCODE; Output = (($out | Out-String).Trim()) }
    } finally {
        if ($null -eq $prevPrompt) { Remove-Item Env:GIT_TERMINAL_PROMPT -ErrorAction SilentlyContinue } else { $env:GIT_TERMINAL_PROMPT = $prevPrompt }
        if ($null -eq $prevLfs) { Remove-Item Env:GIT_LFS_SKIP_SMUDGE -ErrorAction SilentlyContinue } else { $env:GIT_LFS_SKIP_SMUDGE = $prevLfs }
        $ErrorActionPreference = $prevPref
    }
}

$registry = [System.IO.File]::ReadAllText($sourcesPath, [System.Text.Encoding]::UTF8) | ConvertFrom-Json
$nowIso = (Get-Date).ToString("yyyy-MM-dd HH:mm")
$todayIso = (Get-Date).ToString("yyyy-MM-dd")

$checked = 0; $upToDate = 0; $updated = 0; $failed = 0
foreach ($prop in $registry.repos.PSObject.Properties) {
    $slug = $prop.Name; $entry = $prop.Value
    if ($SkillFilter) {
        $refTargetMatch = ($entry.PSObject.Properties.Name -contains 'reference_target') -and ($entry.reference_target -like "*$SkillFilter*")
        if ($slug -notlike "*$SkillFilter*" -and -not ($entry.skills -like "*$SkillFilter*") -and -not $refTargetMatch) { continue }
    }
    $checked++
    $ls = Invoke-GitSafe -GitArgs @('ls-remote', $entry.url, $entry.branch)
    if ($ls.Code -ne 0 -or -not $ls.Output) {
        $failed++; Write-Host " [WARN] $slug : gagal cek remote" -ForegroundColor Red; continue
    }
    $remoteSha = (($ls.Output.Split("`n")[0].Trim()) -split "\s+")[0].Trim()
    $entry.last_checked = $nowIso
    if (-not $ForceSync -and $entry.last_sha -eq $remoteSha) {
        $upToDate++; Write-Host " [OK]   $slug (up-to-date)" -ForegroundColor Green; continue
    }
    Write-Host " [NEW]  $slug -> $($remoteSha.Substring(0, [Math]::Min(10, $remoteSha.Length))) ($($entry.update_mode))" -ForegroundColor Yellow
    if ($CheckOnly) { continue }
    if ($entry.update_mode -eq "check_commit") {
        $entry.last_sha = $remoteSha
        $updated++
        continue
    }
    if ($entry.update_mode -eq "sync_reference") {
        $refSourceRel = if ($entry.PSObject.Properties.Name -contains 'reference_source' -and $entry.reference_source) { $entry.reference_source } else { "README.md" }
        $refTargetRel = if ($entry.PSObject.Properties.Name -contains 'reference_target' -and $entry.reference_target) { $entry.reference_target } else { "" }
        $destFile = if ($refTargetRel) { Join-Path $resolvedVault ($refTargetRel -replace '/', '\') } else { "" }
        $rawFetched = $false
        if ($destFile -and (Test-Path -LiteralPath $destFile)) {
            $shortRemote = $remoteSha.Substring(0, [Math]::Min(10, $remoteSha.Length))
            $rawUrl = "https://raw.githubusercontent.com/$slug/$remoteSha/$($refSourceRel -replace '\\', '/')"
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
                    $headerPart = $headerPart -replace '(?m)^(-\s+\*\*Latest Upstream Commit:\*\*\s+)[^\r\n]+', "`${1}``$shortRemote`` (auto-synced $nowIso)"
                    $combined = $headerPart + "`n`n" + $upstreamClean.Trim() + "`n"
                    [System.IO.File]::WriteAllText($destFile, $combined, $utf8NoBom)
                    Write-Host "   -> Fast-synced reference note: $refTargetRel @ $shortRemote" -ForegroundColor Green
                    $entry.last_sha = $remoteSha
                    $entry.last_updated = $todayIso
                    $updated++
                    $rawFetched = $true
                }
            } catch {
                Write-Host "   -> Raw fetch fallback to git clone for ${slug}: $_" -ForegroundColor DarkYellow
            }
        }
        if ($rawFetched) { continue }
    }
    if (-not (Test-Path -LiteralPath $scratchRoot)) { New-Item -ItemType Directory -Path $scratchRoot -Force | Out-Null }
    $tmp = Join-Path $scratchRoot ($slug -replace '[^A-Za-z0-9_-]', '_')
    Remove-DirSafe -PathToRemove $tmp
    $cl = Invoke-GitSafe -GitArgs @('-c', 'filter.lfs.smudge=', '-c', 'filter.lfs.process=', '-c', 'filter.lfs.required=false', '-c', 'core.longpaths=true', 'clone', '--quiet', '--depth', '1', '--single-branch', $entry.url, $tmp)
    if ($cl.Code -eq 0) {
        if ($entry.update_mode -eq "sync_reference") {
            $refSourceRel = if ($entry.PSObject.Properties.Name -contains 'reference_source' -and $entry.reference_source) { $entry.reference_source } else { "README.md" }
            $refTargetRel = if ($entry.PSObject.Properties.Name -contains 'reference_target' -and $entry.reference_target) { $entry.reference_target } else { "" }
            $srcFile = Join-Path $tmp ($refSourceRel -replace '/', '\')
            $destFile = if ($refTargetRel) { Join-Path $resolvedVault ($refTargetRel -replace '/', '\') } else { "" }
            if ($destFile -and (Test-Path -LiteralPath $srcFile) -and (Test-Path -LiteralPath $destFile)) {
                $shortRemote = $remoteSha.Substring(0, [Math]::Min(10, $remoteSha.Length))
                $upstreamRaw = [System.IO.File]::ReadAllText($srcFile, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
                $upstreamClean = $upstreamRaw.Replace([string][char]0x2014, ' - ').Replace([string][char]0x2013, '-')
                $upstreamClean = $upstreamClean.Replace('[[', '[').Replace(']]', ']')
                $existingRaw = [System.IO.File]::ReadAllText($destFile, [System.Text.Encoding]::UTF8).TrimStart([char]0xFEFF)
                $marker = '<!-- KARSA-AUTO-SYNC-START -->'
                $markerIdx = $existingRaw.IndexOf($marker)
                if ($markerIdx -ge 0) {
                    $headerPart = $existingRaw.Substring(0, $markerIdx + $marker.Length)
                    $headerPart = $headerPart -replace '(?m)^updated:\s*[^\r\n]+', "updated: $todayIso"
                    $headerPart = $headerPart -replace '(?m)^(-\s+\*\*Latest Upstream Commit:\*\*\s+)[^\r\n]+', "`${1}``$shortRemote`` (auto-synced $nowIso)"
                    $combined = $headerPart + "`n`n" + $upstreamClean.Trim() + "`n"
                    [System.IO.File]::WriteAllText($destFile, $combined, $utf8NoBom)
                    Write-Host "   -> Synced reference note: $refTargetRel @ $shortRemote" -ForegroundColor Green
                }
            }
        } else {
            $repoMap = if ($entry.PSObject.Properties.Name -contains 'path_map') { $entry.path_map } else { $null }
            $repoExcludes = if ($entry.PSObject.Properties.Name -contains 'exclude_paths') { @($entry.exclude_paths) } else { @() }
            foreach ($sk in $entry.skills) {
                $src = $null
                if ($null -ne $repoMap -and $repoMap.PSObject.Properties.Name -contains $sk) {
                    $cand = Join-Path $tmp ($repoMap.$sk -replace '/', '\')
                    if (Test-Path -LiteralPath (Join-Path $cand "SKILL.md")) { $src = $cand }
                }
                if (-not $src) {
                    foreach ($c in @((Join-Path $tmp "skills\$sk"), (Join-Path $tmp ".agents\skills\$sk"), (Join-Path $tmp $sk), $tmp)) {
                        if (Test-Path -LiteralPath (Join-Path $c "SKILL.md")) { $src = $c; break }
                    }
                }
                if ($src) {
                    $dst = Join-Path $skillsRoot $sk
                    if (-not (Test-Path -LiteralPath $dst)) { New-Item -ItemType Directory -Path $dst -Force | Out-Null }
                    foreach ($f in (Get-ChildItem -LiteralPath $src -Recurse -File | Where-Object { $_.FullName -notmatch '\\(\.git|cases|examples|evals)\\' -and $_.Name -notin @('.DS_Store', 'Thumbs.db', 'desktop.ini') })) {
                        $rel = $f.FullName.Substring((Get-Item -LiteralPath $src).FullName.TrimEnd('\', '/').Length).TrimStart('\', '/')
                        $relNorm = $rel -replace '\\', '/'
                        $skip = $false
                        foreach ($ex in $repoExcludes) {
                            $exNorm = ($ex -replace '\\', '/').Trim('/')
                            if ($relNorm -eq $exNorm -or $relNorm.StartsWith("$exNorm/")) { $skip = $true; break }
                        }
                        if ($skip) { continue }
                        $tf = Join-Path $dst $rel
                        $tp = Split-Path -Parent $tf
                        if (-not (Test-Path -LiteralPath $tp)) { New-Item -ItemType Directory -Path $tp -Force | Out-Null }
                        Copy-Item -LiteralPath $f.FullName -Destination $tf -Force
                    }
                    # Mirror updated skill into global ~/.gemini/config/skills unless owned by superpowers or Sakha
                    $gDst = Join-Path $globalSkillsRoot $sk
                    if ((Test-Path -LiteralPath $globalSkillsRoot) -and -not (Test-Path -LiteralPath (Join-Path $superpowersPluginDir "$sk\SKILL.md")) -and -not (Test-Path -LiteralPath (Join-Path $gDst ".sakha-managed.json"))) {
                        if (-not (Test-Path -LiteralPath $gDst)) { New-Item -ItemType Directory -Path $gDst -Force | Out-Null }
                        foreach ($f in (Get-ChildItem -LiteralPath $dst -Recurse -File | Where-Object { $_.Name -notin @('.DS_Store', 'Thumbs.db', 'desktop.ini') })) {
                            $rel = $f.FullName.Substring((Get-Item -LiteralPath $dst).FullName.TrimEnd('\', '/').Length).TrimStart('\', '/')
                            $gtf = Join-Path $gDst $rel
                            $gtp = Split-Path -Parent $gtf
                            if (-not (Test-Path -LiteralPath $gtp)) { New-Item -ItemType Directory -Path $gtp -Force | Out-Null }
                            Copy-Item -LiteralPath $f.FullName -Destination $gtf -Force
                        }
                    }
                }
            }
        }
        $entry.last_sha = $remoteSha
        $entry.last_updated = $todayIso
        $updated++
    } else {
        $failed++
    }
    Remove-DirSafe -PathToRemove $tmp
}
Remove-DirSafe -PathToRemove $scratchRoot
$registry.updated = $todayIso
[System.IO.File]::WriteAllText($sourcesPath, (($registry | ConvertTo-Json -Depth 8) + "`n"), $utf8NoBom)

# Auto-upgrade installed companion CLIs (codegraph & context-mode)
if (-not $CheckOnly -and -not $SkipCompanionCli) {
    $cgCmd = Get-Command codegraph -ErrorAction SilentlyContinue
    $cgExe = if ($cgCmd) { $cgCmd.Source } elseif (Test-Path -LiteralPath (Join-Path $env:LOCALAPPDATA "codegraph\current\bin\codegraph.cmd")) { Join-Path $env:LOCALAPPDATA "codegraph\current\bin\codegraph.cmd" } else { $null }
    if ($cgExe) {
        $prevErr = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        try { & $cgExe upgrade 2>&1 | Out-Null } finally { $ErrorActionPreference = $prevErr }
        if ($LASTEXITCODE -eq 0) { Write-Host " [OK]   codegraph CLI checked/upgraded." -ForegroundColor Green }
    }
    $cmCmd = Get-Command context-mode -ErrorAction SilentlyContinue
    $cmExe = if ($cmCmd) { $cmCmd.Source } else {
        $uPathEntries = @([Environment]::GetEnvironmentVariable('Path', 'User') -split ';' | Where-Object { $_ -and $_.Trim() -ne '' })
        $foundCm = $null
        foreach ($pe in $uPathEntries) {
            $cand = Join-Path $pe.Trim() "context-mode.cmd"
            if (Test-Path -LiteralPath $cand) { $foundCm = $cand; break }
        }
        $foundCm
    }
    if ($cmExe) {
        $cmDir = Split-Path -Parent $cmExe
        $npmInDir = Join-Path $cmDir "npm.cmd"
        $prevPath = $env:PATH; $env:PATH = "$cmDir;$env:PATH"
        $prevErr = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
        try {
            if (Test-Path -LiteralPath $npmInDir) {
                & $npmInDir install -g context-mode@latest --no-audit --no-fund 2>&1 | Out-Null
            } else {
                & $cmExe upgrade --yes --quiet 2>&1 | Out-Null
            }
        } finally { $env:PATH = $prevPath; $ErrorActionPreference = $prevErr }
        if ($LASTEXITCODE -eq 0) { Write-Host " [OK]   context-mode CLI checked/upgraded." -ForegroundColor Green }
    }
}

Write-Host "`nRingkasan: Dicek=$checked | Terbaru=$upToDate | Diperbarui=$updated | Gagal=$failed" -ForegroundColor Cyan
if ($failed -gt 0) { exit 1 }
exit 0
