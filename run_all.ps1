# Builds the three source products, then the analytical product, with dbt-core from the virtual environment.
# Extra arguments go to dbt build, for example: .\run_all.ps1 --full-refresh
# $env:DBT_DEPS = "1" before the run reinstalls the packages (after a change in packages/umicore_utils_mock)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

# Use the dbt-core of the virtual environment, never a dbt found elsewhere on the PATH (dbt Fusion does not run DuckDB).
$venv = $null
foreach ($candidate in @($env:VIRTUAL_ENV, ".venv", "..\.venv")) {
    if ($candidate -and (Test-Path -LiteralPath $candidate -PathType Container)) { $venv = (Resolve-Path -LiteralPath $candidate).Path; break }
}
if (-not $venv) { Write-Error "No virtual environment found (.venv here or one folder up). See README.md, Setup." }
$bin = if (Test-Path (Join-Path $venv "Scripts")) { Join-Path $venv "Scripts" } else { Join-Path $venv "bin" }
$dbt = Join-Path $bin "dbt.exe"
if (-not (Test-Path $dbt)) { $dbt = Join-Path $bin "dbt" }
$python = Join-Path $bin "python.exe"
if (-not (Test-Path $python)) { $python = Join-Path $bin "python" }
if (-not (Test-Path $dbt)) { Write-Error "dbt is not installed in $venv. Run: python -m pip install -r requirements.txt" }
Write-Host "Using $((& $dbt --version | Select-Object -First 1)) from $bin"

& $python tools\sync_landing_times.py
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# Start from the initialised databases in data\initial (history included) where a database is missing.
foreach ($initial in Get-ChildItem -Path "data\initial" -Filter *.duckdb -ErrorAction SilentlyContinue) {
    $target = Join-Path "data" $initial.Name
    if (-not (Test-Path $target)) {
        Copy-Item $initial.FullName $target
        Write-Host "Copied $($initial.Name) from data\initial"
    }
}
$projects = @("PYR.SDP.SMER", "PYR.SDP.SWRK", "PYR.SDP.SGRN", "PYR.ADP.DGIZ")
foreach ($project in $projects) {
    Write-Host "=== $project ==="
    Push-Location $project
    try {
        # dbt deps only when the packages are missing or packages.yml changed; force it with $env:DBT_DEPS = "1"
        $needDeps = ($env:DBT_DEPS -eq "1") -or -not (Test-Path dbt_packages) -or
            ((Get-Item packages.yml).LastWriteTime -gt (Get-Item dbt_packages).LastWriteTime)
        if ((Test-Path dbt_packages) -and (Get-ChildItem dbt_packages -Directory |
                Where-Object { -not (Test-Path (Join-Path $_.FullName "dbt_project.yml")) })) {
            $needDeps = $true                                  # an interrupted install
        }
        $declared = (Select-String -Path packages.yml -Pattern '^\s*-\s*(local|package|git):').Count
        $installed = if (Test-Path dbt_packages) { (Get-ChildItem dbt_packages -Directory).Count } else { 0 }
        if ($installed -lt $declared) { $needDeps = $true }   # a package is missing
        if ($needDeps) {
            if (Test-Path dbt_packages) { Remove-Item -Recurse -Force dbt_packages }
            & $dbt deps
            if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        }
        # First build of a source product (no database yet): load the previous extract first (rank 2),
        # then the latest, so the snapshots start with the history of both extracts.
        $db = Join-Path ".." ("data\" + $project.ToLower().Replace(".", "_") + ".duckdb")
        $firstBuild = ($project -like "PYR.SDP.*") -and -not (Test-Path $db)
        & $dbt seed
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        if ($firstBuild) {
            Write-Host "First build of $project`: loading the previous extract first"
            & $dbt build --vars "{rank: 2}" @args
            if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
        }
        & $dbt build @args
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
    finally {
        Pop-Location
    }
}
