param(
    [Parameter(Mandatory=$true)][string]$SourcePath,
    [Parameter(Mandatory=$true)][string]$MirrorPath
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path -LiteralPath $SourcePath)) { Write-Error "SourcePath tidak ditemukan: $SourcePath"; exit 1 }
if (-not (Test-Path -LiteralPath $MirrorPath)) { New-Item -ItemType Directory -Path $MirrorPath -Force | Out-Null }

& robocopy $SourcePath $MirrorPath /MIR /XD .git node_modules __pycache__ /XF desktop.ini .DS_Store Thumbs.db .env /R:2 /W:2 /NFL /NDL
if ($LASTEXITCODE -ge 8) { Write-Error "Robocopy gagal dengan kode $LASTEXITCODE"; exit 1 }
Write-Host "[OK] Dual-Sync selesai: $SourcePath -> $MirrorPath" -ForegroundColor Green
exit 0
