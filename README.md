# PYR.HACKATHON.DBT

The data products of the Royal Works, the organisation that builds the pyramids of the Old Kingdom.

| Folder | Data product | Source system |
| --- | --- | --- |
| `PYR.SDP.SMER` | Works register (source) | Works API: Parquet full extracts of block deliveries, boat trips, quarry tallies, locations, tomb inventory |
| `PYR.SDP.SWRK` | Workforce register (source) | HR API: Parquet extracts of persons, jobs, divisions, nomes |
| `PYR.SDP.SGRN` | Granary and House of Life (source) | Planning tool: CSV exports of rations, injuries, absences |
| `PYR.ADP.DGIZ` | Giza works (analytical) | The three source products |
| `packages/umicore_utils_mock` | Platform macros | Local version of `dbt-umi-utils` |

Each project follows the medallion layout: `bronze` (raw files and seeds), `silver` (snapshots, staging,
intermediate) and `gold` (the data product). Each project writes its own DuckDB database in `data/`; the
analytical product attaches the three source databases read-only, the way Databricks catalogs work.

## Setup and build

Tested with dbt-core 1.10.19.

New here? Follow [SETUP.md](SETUP.md): Python, the virtual environment, the build and troubleshooting.

In short (Git Bash):

```
python -m venv .venv
.venv/Scripts/python -m pip install -r requirements.txt
bash run_all.sh
```

## Look at the data

The notebook `tools/query.ipynb` has example queries for every data product; open it in VS Code (Python and
Jupyter extensions, kernel: the `.venv`) or in Jupyter (`python -m pip install notebook` for Jupyter in the
browser).
Run its last cell, which closes the connection, before you build again.

From the command line, `tools/query.py` opens the analytical database and attaches the three source databases, read-only. Run it
with the Python of the virtual environment, from this folder:

```
python tools/query.py                                    # all tables and views, then a few example queries
python tools/query.py "select * from gold.fct_pyramid_progress"
python tools/query.py "select * from pyr_sdp_smer.gold.sdp_location" --limit 50
python tools/query.py --file my_query.sql --csv result.csv
python tools/query.py -i                                 # type queries one after the other, end each with ;
```

Tables of the analytical product are `gold.<model>`, `silver.<model>` and `bronze.<model>`; tables of a source
product are prefixed with its database: `pyr_sdp_smer.gold.sdp_block_delivery`.

Any SQL client that reads DuckDB files (DBeaver, the DuckDB CLI, VS Code extensions) works too. Close it, and
`query.py`, before you build again: DuckDB allows one process at a time on a file that is written.
