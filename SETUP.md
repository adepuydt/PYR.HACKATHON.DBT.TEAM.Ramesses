# Setup from scratch

Everything runs on your laptop: dbt with DuckDB, no Databricks connection and no database server. Count on
15 minutes for the setup and a few minutes for the first build.

## 1. What you need

| Tool | Version | Check |
| --- | --- | --- |
| Git | any recent | `git --version` |
| Python | 3.11 or 3.12; **not 3.14**, which dbt 1.10 doesn't support | `python --version`, or `py --list` on Windows |
| A terminal | Git Bash or PowerShell on Windows, any shell on macOS / Linux | |
| VS Code (optional) | with the Python and Jupyter extensions, for the notebook | |

You do **not** need dbt installed on your machine: it comes in a virtual environment in step 3. If you have
**dbt Fusion** installed (the new dbt engine, errors starting with `dbt1001`), leave it: the build scripts never
use it, because Fusion cannot run DuckDB.

## 2. Get the repository

```bash
git clone <url of this repository> PYR.HACKATHON.DBT
cd PYR.HACKATHON.DBT
```

## 3. Create the virtual environment

From the repository folder:

```bash
python -m venv .venv
```

If `python --version` shows 3.13 or newer, create the environment with an older Python instead. On Windows:
`py -3.11 -m venv .venv` (or `-3.12`); `py --list` shows the versions you have. If you have none, install
Python 3.12 from python.org first.

Install the packages with the Python of the virtual environment, so they cannot end up anywhere else:

| Terminal | Command |
| --- | --- |
| Git Bash (Windows) | `.venv/Scripts/python -m pip install -r requirements.txt` |
| PowerShell or cmd (Windows) | `.venv\Scripts\python -m pip install -r requirements.txt` |
| macOS / Linux | `.venv/bin/python -m pip install -r requirements.txt` |

Behind a company proxy pip may fail with an SSL or certificate error. Install `pip-system-certs` first
(`... -m pip install pip-system-certs`), then run the install again.

Check that you have dbt-core with the DuckDB plugin (Git Bash shown; use the path of your terminal):

```bash
.venv/Scripts/dbt --version
```

It should show `Core: 1.10.x` and, under plugins, `duckdb`.

## 4. Build

The build scripts build the three source products first, then the analytical product. Each project gets its
own database in `data/`.

| Terminal | Command |
| --- | --- |
| Git Bash, macOS / Linux | `bash run_all.sh` |
| PowerShell | `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` (once per window), then `.\run_all.ps1` |

What the script does: restore the modification times of the landing files (git does not keep them), copy
the starting databases from `data/initial/` to `data/` where a database is missing, then per project
`dbt deps`, `dbt seed`, `dbt build`. It always uses the dbt of `.venv`, whatever else is on your PATH.

The starting databases already hold the products as they are in production, history included: your first
build continues from there, the way a deployment continues from yesterday's run. They open only with the DuckDB
version in `requirements.txt` or a newer one.

The first build ends green. Some warnings are expected. When it is done, `data/` holds four `.duckdb` files.
Never commit them (they are in `.gitignore`); `data/initial/` stays as it is.

## 5. Look at the data

**Notebook:** open `tools/query.ipynb` in VS Code and pick the `.venv` Python as kernel (or run
`.venv/Scripts/jupyter notebook` if you installed `notebook`). It has example queries for every product.

**Command line:**

```bash
.venv/Scripts/python tools/query.py                      # every table, then a few examples
.venv/Scripts/python tools/query.py "select * from gold.fct_pyramid_progress"
```

Close the notebook connection (its last cell) or `query.py` before you build again: DuckDB allows one process
at a time on a database that is being written.

## 6. Work on one project

Activate the virtual environment, so `dbt` is the one from `.venv`:

| Terminal | Command |
| --- | --- |
| Git Bash | `source .venv/Scripts/activate` |
| PowerShell | `.venv\Scripts\activate` |
| macOS / Linux | `source .venv/bin/activate` |

Then, from a project folder:

```bash
cd PYR.ADP.DGIZ
dbt build --select fct_injury+          # one model and everything downstream
dbt build                               # the whole project
```

Check with `dbt --version` that you get dbt-core, not Fusion. Build the source products before the analytical
product: it reads their databases. After a `git pull`, run `python tools/sync_landing_times.py` before you build
a source product on its own (`run_all` does this for you).

## 7. Start over

To go back to the starting point, delete your databases; the next build copies them again from
`data/initial/`:

```bash
rm data/*.duckdb
bash run_all.sh
```

`--full-refresh` is not the same: it does not rebuild the snapshots, which hold the history.

## 8. When new data lands

During the hackathon a new extract is pushed to the repository. Pull it and build again:

```bash
git pull
bash run_all.sh
```

## Troubleshooting

| Message | Cause | Fix |
| --- | --- | --- |
| `[IoError (dbt1001)]: Failed to create symlink` | You typed `dbt` and got dbt Fusion | Activate the venv (step 6), or call `.venv/Scripts/dbt`; in Git Bash run `hash -r` after activating |
| `running scripts is disabled on this system` | PowerShell execution policy | `Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass` |
| `ModuleNotFoundError: No module named 'duckdb'` | The packages went to another Python | Install with the venv's Python (step 3) |
| `Could not set lock on file ... .duckdb` | The notebook, `query.py` or a SQL client still has the database open | Close it, build again |
| `IO Error: Trying to read a database file with version number ...` | Your DuckDB is older than the one that wrote `data/initial/` | `python -m pip install -r requirements.txt` again |
| `mashumaro.exceptions.UnserializableField: Field "schema" ...` | The venv uses Python 3.14 | Delete `.venv` and create it with Python 3.11 or 3.12 (step 3) |
| `$'\r': command not found` | `run_all.sh` got Windows line endings | `git config core.autocrlf input`, then `git rm --cached -r . && git reset --hard` |
| `No virtual environment found` | `.venv` missing or in another folder | Create it in the repository folder (step 3) |
| SSL or certificate errors during `pip install` or `dbt deps` | Company proxy | `pip-system-certs` (step 3) |
