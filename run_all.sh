#!/usr/bin/env bash
# Builds the three source products, then the analytical product, with dbt-core from the virtual environment.
# Extra arguments go to dbt build, for example: ./run_all.sh --full-refresh
# DBT_DEPS=1 ./run_all.sh reinstalls the packages (after a change in packages/umicore_utils_mock)
set -euo pipefail
cd "$(dirname "$0")"

# Use the dbt-core of the virtual environment, never a dbt found elsewhere on the PATH (dbt Fusion does not run DuckDB).
VENV=""
for candidate in "${VIRTUAL_ENV:-}" ".venv" "../.venv"; do
    if [ -n "$candidate" ] && [ -d "$candidate" ]; then VENV="$(cd "$candidate" && pwd)"; break; fi
done
if [ -z "$VENV" ]; then
    echo "No virtual environment found (.venv here or one folder up). See README.md, Setup." >&2
    exit 1
fi
if [ -x "$VENV/Scripts/dbt.exe" ] || [ -x "$VENV/Scripts/dbt" ]; then BIN="$VENV/Scripts"; else BIN="$VENV/bin"; fi
DBT="$BIN/dbt"
PYTHON="$BIN/python"
if [ ! -x "$DBT" ] && [ ! -x "$DBT.exe" ]; then
    echo "dbt is not installed in $VENV. Run: python -m pip install -r requirements.txt" >&2
    exit 1
fi
echo "Using $("$DBT" --version 2>&1 | sed -n 1p) from $BIN"

"$PYTHON" tools/sync_landing_times.py

# Start from the initialised databases in data/initial (history included) where a database is missing.
for initial in data/initial/*.duckdb; do
    [ -f "$initial" ] || continue
    target="data/$(basename "$initial")"
    if [ ! -f "$target" ]; then
        cp "$initial" "$target"
        echo "Copied $(basename "$initial") from data/initial"
    fi
done
for project in PYR.SDP.SMER PYR.SDP.SWRK PYR.SDP.SGRN PYR.ADP.DGIZ; do
    echo "=== $project ==="
    (
        cd "$project"
        # dbt deps only when the packages are missing or packages.yml changed; force it with DBT_DEPS=1
        incomplete=0
        installed=0
        for pkg in dbt_packages/*/; do
            if [ -d "$pkg" ]; then installed=$((installed + 1)); fi
            if [ -d "$pkg" ] && [ ! -f "$pkg/dbt_project.yml" ]; then incomplete=1; fi      # an interrupted install
        done
        declared=$(grep -cE '^\s*-\s*(local|package|git):' packages.yml || true)
        if [ "$installed" -lt "$declared" ]; then incomplete=1; fi                          # a package is missing
        if [ "${DBT_DEPS:-0}" = "1" ] || [ ! -d dbt_packages ] || [ packages.yml -nt dbt_packages ] || [ "$incomplete" = "1" ]; then
            if ! rm -rf dbt_packages 2>/dev/null; then
                echo "dbt_packages in $project is in use by another program: close VS Code, notebooks and other terminals" >&2
                echo "(Resource Monitor > CPU > Associated Handles, search dbt_packages, shows which one), then run again." >&2
                exit 1
            fi
            "$DBT" deps
        fi
        # First build of a source product (no database yet): load the previous extract first (rank 2),
        # then the latest, so the snapshots start with the history of both extracts.
        db="../data/$(echo "$project" | tr 'A-Z.' 'a-z_').duckdb"
        first_build=0
        if [[ "$project" == PYR.SDP.* ]] && [ ! -f "$db" ]; then first_build=1; fi
        "$DBT" seed
        if [ "$first_build" = "1" ]; then
            echo "First build of $project: loading the previous extract first"
            "$DBT" build --vars '{rank: 2}' "$@"
        fi
        "$DBT" build "$@"
    )
done
