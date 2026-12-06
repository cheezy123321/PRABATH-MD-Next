# PRABATH-MD_Next Native Windows Installer / Updater (Zero WSL, Zero Docker, Zero Admin needed!)
# Run in PowerShell:
#   irm https://raw.githubusercontent.com/prabathLK/PRABATH-MD-Next/main/install.ps1 | iex
# Run again anytime to update - your .env, session, and data are preserved.

$ErrorActionPreference = "Stop"
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch {}
$Repo = if ($env:PMD_KIT_REPO) { $env:PMD_KIT_REPO } else { "prabathLK/PRABATH-MD-Next" }
$Dir  = if ($env:PMD_DIR) { $env:PMD_DIR } else { Join-Path $HOME "prabath-md" }
$BinDir = Join-Path $Dir "bin"
$Base = "https://github.com/$Repo/releases/latest/download"

Write-Host ""
Write-Host "=== PRABATH-MD_Next (Go Edition) Windows Installer ===" -ForegroundColor Green
New-Item -ItemType Directory -Force -Path $Dir, $BinDir | Out-Null
Set-Location $Dir

# Stop running instance before updating binary
Get-Process -Name "prabath-md" -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 600

function Download-FileWithProgress {
    param([string]$Url, [string]$OutFile)
    if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
        $prevEAP = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        & curl.exe -fL --retry 2 --connect-timeout 20 -o $OutFile $Url
        $code = $LASTEXITCODE
        $ErrorActionPreference = $prevEAP
        if ($code -eq 0 -and (Test-Path $OutFile)) { return }
        throw "Download failed (curl exit $code)."
    }
    $req = [System.Net.HttpWebRequest]::Create($Url)
    $req.UserAgent = "PRABATH-MD-Installer"
    $resp = $req.GetResponse()
    try {
        $total = $resp.ContentLength
        $inStream = $resp.GetResponseStream()
        $outStream = [System.IO.File]::Create($OutFile)
        try {
            $buf = New-Object byte[] 65536
            $done = 0L
            $sw = [System.Diagnostics.Stopwatch]::StartNew()
            $lastDraw = -500L
            while (($read = $inStream.Read($buf, 0, $buf.Length)) -gt 0) {
                $outStream.Write($buf, 0, $read)
                $done += $read
                if ($sw.ElapsedMilliseconds - $lastDraw -ge 200) {
                    $lastDraw = $sw.ElapsedMilliseconds
                    $doneMB = [math]::Round($done / 1MB, 1)
                    $spd = if ($sw.Elapsed.TotalSeconds -gt 0.1) { [math]::Round(($done / 1MB) / $sw.Elapsed.TotalSeconds, 1) } else { 0 }
                    if ($total -gt 0) {
                        $totMB = [math]::Round($total / 1MB, 1)
                        $pct = [math]::Min(100, [int](($done * 100) / $total))
                        Write-Host ("`r   {0,3}% | {1:N1} / {2:N1} MB | {3:N1} MB/s   " -f $pct, $doneMB, $totMB, $spd) -NoNewline -ForegroundColor Gray
                    } else {
                        Write-Host ("`r   Downloaded: {0:N1} MB | {1:N1} MB/s   " -f $doneMB, $spd) -NoNewline -ForegroundColor Gray
                    }
                }
            }
            Write-Host ""
        } finally {
            $outStream.Close()
            $inStream.Close()
        }
    } finally {
        $resp.Close()
    }
}

Write-Host "-> Downloading prabath-md-windows-amd64.exe..." -ForegroundColor Cyan
$ExeNew = Join-Path $Dir "prabath-md.new.exe"
$Exe    = Join-Path $Dir "prabath-md.exe"
$Sums   = Join-Path $Dir "SHA256SUMS"

Download-FileWithProgress -Url "$Base/prabath-md-windows-amd64.exe" -OutFile $ExeNew
Invoke-WebRequest -UseBasicParsing -Uri "$Base/SHA256SUMS" -OutFile $Sums

$WantLine = (Get-Content $Sums | Where-Object { $_ -match "prabath-md-windows-amd64\.exe$" } | Select-Object -First 1)
if (-not $WantLine) { throw "Checksum entry for prabath-md-windows-amd64.exe not found in SHA256SUMS." }
$Want = ($WantLine -split '\s+')[0].Trim().ToLower()
try {
    $Have = (Get-FileHash -Algorithm SHA256 $ExeNew).Hash.ToLower()
} catch {
    throw "Windows Security / Antivirus blocked reading '$ExeNew'. Allow folder '$Dir' in Windows Security -> Exclusions and run the installer again. Details: $($_.Exception.Message)"
}
if ($Want -ne $Have) {
    Remove-Item -Force $ExeNew -ErrorAction SilentlyContinue
    throw "SHA-256 checksum mismatch! Please run the installer again."
}
Move-Item -Force $ExeNew $Exe
$SizeMB = [math]::Round((Get-Item $Exe).Length / 1MB, 1)
Write-Host "-> Verified SHA-256 OK! ($SizeMB MB)" -ForegroundColor Green

# Ensure ffmpeg is available (for voice notes, stickers & TikTok H.264)
$HasFFmpeg = (Get-Command ffmpeg -ErrorAction SilentlyContinue) -or (Test-Path (Join-Path $BinDir "ffmpeg.exe"))
if (-not $HasFFmpeg) {
    Write-Host "-> Installing ffmpeg (needed for voice notes, stickers & videos)..." -ForegroundColor Cyan
    if (Get-Command winget -ErrorAction SilentlyContinue) {
        try {
            winget install -e --id Gyan.FFmpeg --accept-source-agreements --accept-package-agreements --silent | Out-Null
            # Refresh current session PATH so newly installed ffmpeg is visible immediately without rebooting
            $mPath = [Environment]::GetEnvironmentVariable("Path", "Machine")
            $uPath = [Environment]::GetEnvironmentVariable("Path", "User")
            $env:Path = ($mPath, $uPath | Where-Object { $_ }) -join ";"
        } catch {
            Write-Host "   (Optional: install ffmpeg manually if winget skipped it)" -ForegroundColor Yellow
        }
    }
}

# Create .env on first install
$EnvFile = Join-Path $Dir ".env"
if (-not (Test-Path $EnvFile)) {
    Write-Host ""
    Write-Host "-> First-time setup" -ForegroundColor Cyan
    $Num = (Read-Host "Your WhatsApp number with country code (e.g. 94771234567)") -replace '[^0-9]', ''
    $Db  = (Read-Host "DATABASE_URL (MongoDB/PostgreSQL/MySQL, press Enter for local SQLite)")
    $Lines = @("BOT_NUMBER=$Num")
    if ($Db.Trim()) { $Lines += "DATABASE_URL=$($Db.Trim())" }
    $Lines += "TZ=Asia/Colombo"
    $Lines += "PORT=8080"
    # Write UTF-8 WITHOUT BOM so .env parses cleanly on every PowerShell 5.1 / 7+ PC
    [System.IO.File]::WriteAllText($EnvFile, ($Lines -join "`r`n") + "`r`n", (New-Object System.Text.UTF8Encoding($false)))
}

# Read configured PORT for browser launch
$Port = "8080"
if (Test-Path $EnvFile) {
    $pm = Get-Content $EnvFile | Where-Object { $_ -match '^PORT=\d+' } | Select-Object -First 1
    if ($pm) { $Port = ($pm -split '=')[1].Trim() }
}

# Create auto-restarting launcher (.bat) so users can double-click anytime
$Launcher = Join-Path $Dir "Start-PRABATH-MD.bat"
$BatBody = @"
@echo off
chcp 65001 >nul
title PRABATH-MD_Next (Go Edition)
cd /d "%~dp0"
set "PATH=%~dp0bin;%PATH%"
:loop
echo Starting PRABATH-MD_Next...
prabath-md.exe
echo.
echo Bot stopped/restarted. Restarting in 3 seconds (Ctrl+C to exit)...
timeout /t 3 /nobreak >nul
goto loop
"@
Set-Content -Path $Launcher -Value $BatBody -Encoding ASCII

# Create Desktop shortcut
try {
    $Desktop = [Environment]::GetFolderPath("Desktop")
    $ShortcutPath = Join-Path $Desktop "PRABATH-MD Bot.lnk"
    $Wsh = New-Object -ComObject WScript.Shell
    $Sc  = $Wsh.CreateShortcut($ShortcutPath)
    $Sc.TargetPath = $Launcher
    $Sc.WorkingDirectory = $Dir
    $Sc.Description = "Start PRABATH-MD_Next WhatsApp Bot"
    $Sc.Save()
    Write-Host "-> Desktop shortcut created: PRABATH-MD Bot" -ForegroundColor Green
} catch {}

Write-Host ""
Write-Host "Starting PRABATH-MD_Next in a new window..." -ForegroundColor Green
Start-Process -FilePath $Launcher -WorkingDirectory $Dir
Start-Sleep -Seconds 2
Start-Process "http://localhost:$Port"

Write-Host ""
Write-Host "Done! Open http://localhost:$Port to link WhatsApp (QR / Pairing Code)." -ForegroundColor Green
Write-Host "Next time, simply double-click 'PRABATH-MD Bot' on your Desktop!" -ForegroundColor Cyan
