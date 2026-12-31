$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
Write-Host ''
Write-Host '=====================================' -ForegroundColor Cyan
Write-Host ' NutriWatch AI - Local Lab Launcher ' -ForegroundColor Cyan
Write-Host '=====================================' -ForegroundColor Cyan
Write-Host 'Software-only demo. Do not use with real children or student records.'
Write-Host ''

function Get-CompatiblePython {
    $candidates = @()
    if (Get-Command py -ErrorAction SilentlyContinue) {
        foreach ($version in @('3.12', '3.13', '3.11')) {
            $candidates += ,@('py', "-$version")
        }
    }
    foreach ($command in @('python', 'python3')) {
        if (Get-Command $command -ErrorAction SilentlyContinue) {
            $candidates += ,@($command)
        }
    }
    foreach ($candidate in $candidates) {
        $exe = $candidate[0]
        $args = @()
        if ($candidate.Count -gt 1) { $args = @($candidate[1]) }
        try {
            $result = (& $exe @args -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>$null | Select-Object -Last 1)
            if ($result -match '^3\.(11|12|13)$') {
                return @{ Executable = $exe; Arguments = $args; Version = $result }
            }
        } catch {}
    }
    return $null
}

$python = Get-CompatiblePython
if (-not $python) {
    Write-Host 'Python 3.11, 3.12 or 3.13 not found. Python 3.15 is not supported by this project yet.' -ForegroundColor Yellow
    Write-Host 'Python 3.12 is recommended.'
    $choice = Read-Host 'Install Python 3.12 using Windows Package Manager (winget)? (Y/N)'
    if ($choice -match '^[Yy]$') {
        if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
            Write-Host 'winget not found. Download Python 3.12 from https://www.python.org/downloads/windows/' -ForegroundColor Red
            exit 1
        }
        & winget install --exact --id Python.Python.3.12 --source winget --accept-package-agreements --accept-source-agreements
        if ($LASTEXITCODE -ne 0) { throw 'Python installation failed. See winget output above.' }
        Write-Host ''
        Write-Host 'Installation requested. Close this window and double-click START-NUTRIWATCH.cmd again.' -ForegroundColor Green
        exit 0
    }
    Write-Host 'Install Python 3.12 manually: https://www.python.org/downloads/windows/'
    exit 1
}

Write-Host ("Using Python " + $python.Version) -ForegroundColor Green
$venvExe = Join-Path (Get-Location).Path '.venv\Scripts\python.exe'
if (Test-Path $venvExe) {
    $version = & $venvExe -c 'import sys; print("%d.%d" % sys.version_info[:2])' 2>$null
    if ($version -notmatch '^3\.(11|12|13)$') {
        Write-Host 'Old virtual environment uses an incompatible Python. Removing it.' -ForegroundColor Yellow
        Remove-Item -Recurse -Force '.venv'
    }
}
if (-not (Test-Path $venvExe)) {
    Write-Host 'Creating local virtual environment...'
    & $python.Executable @($python.Arguments) -m venv .venv
    if ($LASTEXITCODE -ne 0) { throw 'Virtual environment creation failed.' }
}
Write-Host 'Installing / checking dependencies...'
& $venvExe -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) { throw 'Dependency installation failed.' }

Write-Host ''
Write-Host 'Opening NutriWatch at http://127.0.0.1:8000' -ForegroundColor Green
Write-Host 'Keep this window open while using the application. Ctrl+C stops the server.'
Start-Process 'http://127.0.0.1:8000'
& $venvExe -m uvicorn app:app --host 127.0.0.1 --port 8000
if ($LASTEXITCODE -ne 0) { throw 'Server failed to start (port 8000 may already be in use).' }
