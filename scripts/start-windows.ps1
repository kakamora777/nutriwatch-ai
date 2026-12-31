$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
Write-Host ''
Write-Host '=====================================' -ForegroundColor Cyan
Write-Host ' NutriWatch AI - Local Lab Launcher ' -ForegroundColor Cyan
Write-Host '=====================================' -ForegroundColor Cyan
Write-Host 'Demo only. No real student records or images of children.'
Write-Host ''

function Get-CompatiblePython {
    $candidates = New-Object System.Collections.ArrayList

    if (Get-Command py -ErrorAction SilentlyContinue) {
        foreach ($v in @('3.12', '3.13', '3.11')) {
            [void]$candidates.Add(@('py', "-$v"))
        }
    }

    # Winget can install Python without immediately putting it on PATH.
    foreach ($v in @('312', '313', '311')) {
        foreach ($root in @($env:LOCALAPPDATA, $env:ProgramFiles, [Environment]::GetEnvironmentVariable('ProgramFiles(x86)'))) {
            if ($root) {
                $path = Join-Path $root ("Programs\Python\Python$v\python.exe")
                [void]$candidates.Add(@($path))
                $alt = Join-Path $root ("Python$v\python.exe")
                [void]$candidates.Add(@($alt))
            }
        }
    }

    # Python installers may register their installation paths here.
    foreach ($hive in @('HKCU:', 'HKLM:')) {
        foreach ($v in @('3.12', '3.13', '3.11')) {
            foreach ($key in @(
                "$hive\Software\Python\PythonCore\$v\InstallPath",
                "$hive\Software\WOW6432Node\Python\PythonCore\$v\InstallPath"
            )) {
                try {
                    if (Test-Path $key) {
                        $dir = (Get-Item $key).GetValue('')
                        if ($dir) { [void]$candidates.Add(@((Join-Path $dir 'python.exe'))) }
                    }
                } catch {}
            }
        }
    }

    foreach ($name in @('python', 'python3')) {
        if (Get-Command $name -ErrorAction SilentlyContinue) {
            [void]$candidates.Add(@($name))
        }
    }

    foreach ($entry in $candidates) {
        $command = [string]$entry[0]
        $extra = @()
        if ($entry.Count -gt 1) { $extra = @([string]$entry[1]) }
        try {
            if (($command -match '[\\/]') -and -not (Test-Path $command)) { continue }
            $reported = & $command @extra -c 'import sys; print("{}.{}".format(sys.version_info.major,sys.version_info.minor))' 2>$null
            $reported = [string]($reported | Select-Object -Last 1)
            if ($LASTEXITCODE -eq 0 -and $reported -match '^3\.(11|12|13)$') {
                return @{ Executable = $command; Arguments = $extra; Version = $reported }
            }
        } catch {}
    }
    return $null
}

$python = Get-CompatiblePython
if (-not $python) {
    Write-Host 'No accessible Python 3.11, 3.12 or 3.13 installation found.' -ForegroundColor Yellow
    Write-Host 'Python 3.15 cannot be used for this project yet.'
    Write-Host 'Python 3.12 is recommended.'
    $choice = Read-Host 'Try installing Python 3.12 with winget? (Y/N)'
    if ($choice -match '^[Yy]$') {
        if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
            Write-Host 'winget is unavailable.' -ForegroundColor Yellow
        } else {
            & winget install --exact --id Python.Python.3.12 --source winget --accept-package-agreements --accept-source-agreements
            Write-Host 'Checking available Python installations again...'
            $python = Get-CompatiblePython
        }
    }
}
if (-not $python) {
    Write-Host ''
    Write-Host 'Could not find an accessible Python 3.12 installation.' -ForegroundColor Red
    Write-Host 'Try restarting Windows Terminal. If it still fails, see the Windows setup guide in docs.'
    Write-Host 'Official installer: https://www.python.org/downloads/windows/'
    exit 1
}

Write-Host ("Using Python " + $python.Version + " at " + $python.Executable) -ForegroundColor Green
$venvExe = Join-Path (Get-Location).Path '.venv\Scripts\python.exe'
if (Test-Path $venvExe) {
    $existingVersion = & $venvExe -c 'import sys; print("{}.{}".format(sys.version_info.major,sys.version_info.minor))' 2>$null
    if ($LASTEXITCODE -ne 0 -or $existingVersion -notmatch '^3\.(11|12|13)$') {
        Write-Host 'Removing incompatible virtual environment.' -ForegroundColor Yellow
        Remove-Item -Recurse -Force '.venv'
    }
}
if (-not (Test-Path $venvExe)) {
    Write-Host 'Creating project environment...'
    & $python.Executable @($python.Arguments) -m venv .venv
    if ($LASTEXITCODE -ne 0) { throw 'Could not create virtual environment.' }
}
Write-Host 'Installing / checking dependencies...'
& $venvExe -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) { throw 'Dependency installation failed. See pip output above.' }

Write-Host 'Starting local server at http://127.0.0.1:8000' -ForegroundColor Green
Write-Host 'Keep this window open. Press Ctrl+C to stop.'
Start-Process 'http://127.0.0.1:8000'
& $venvExe -m uvicorn app:app --host 127.0.0.1 --port 8000
if ($LASTEXITCODE -ne 0) { throw 'Server failed to start. Check whether port 8000 is already occupied.' }
