"""Query the data products: opens the analytical database and attaches the three source databases, read-only.

Examples (from the repository folder, with the Python of the virtual environment):

    python tools/query.py                                   # list every table and view, then a few examples
    python tools/query.py --list                            # only the list of tables and views
    python tools/query.py "select * from gold.fct_pyramid_progress"
    python tools/query.py "select * from pyr_sdp_smer.gold.sdp_location" --limit 50
    python tools/query.py --file my_query.sql               # SQL from a file
    python tools/query.py "select * from gold.dim_worker" --csv workers.csv
    python tools/query.py -i                                # interactive: type queries, end each with ;

Table names:
    gold.<model>, silver.<model>, bronze.<model>            the analytical product (PYR.ADP.DGIZ)
    pyr_sdp_smer.<schema>.<model>                           works register (PYR.SDP.SMER)
    pyr_sdp_swrk.<schema>.<model>                           workforce register (PYR.SDP.SWRK)
    pyr_sdp_sgrn.<schema>.<model>                           granary and House of Life (PYR.SDP.SGRN)

Close this script before you build again: DuckDB allows only one process at a time on a file that is written.
"""
import argparse
import sys
from pathlib import Path

import duckdb

DATA = Path(__file__).resolve().parent.parent / "data"
ADP = "pyr_adp_dgiz"
SDPS = ["pyr_sdp_smer", "pyr_sdp_swrk", "pyr_sdp_sgrn"]

EXAMPLES = [
    ("KPI values with their targets",
     "select * from gold.fct_all_kpi_values order by kpi_name, organisation_unit_code, period"),
    ("Progress per pyramid",
     "select * from gold.fct_pyramid_progress order by pyramid_code"),
    ("Blocks delivered per gang and season",
     "select * from gold.fct_blocks_by_season_pivot order by division_code"),
    ("Workers as the current user sees them (GIZA_USER at the last build)",
     "select worker_code, worker_name, gang_name, employee_manager_id from gold.dim_worker__secured order by worker_code"),
    ("Analytical product against its source: live deliveries per pyramid",
     """with fact as (
            select pyramid_location_key, count(*) as rows_in_fact, count(distinct block_delivery_key) as deliveries_in_fact
            from gold.fct_block_delivery
            group by pyramid_location_key
        ),
        sdp as (
            select pyramid_id as pyramid_location_key, count(*) as deliveries_in_sdp
            from pyr_sdp_smer.gold.sdp_block_delivery
            where row_valid_to is null and is_deleted_ind = 'False'
            group by pyramid_id
        )
        select coalesce(fact.pyramid_location_key, sdp.pyramid_location_key) as pyramid_location_key
          , fact.rows_in_fact, fact.deliveries_in_fact, sdp.deliveries_in_sdp
        from fact
        full join sdp on sdp.pyramid_location_key = fact.pyramid_location_key
        order by 1"""),
]


def connect():
    path = DATA / f"{ADP}.duckdb"
    if not path.exists():
        sys.exit(f"{path} not found. Build first: run_all.ps1 or run_all.sh")
    con = duckdb.connect(str(path), read_only=True)
    for db in SDPS:
        p = DATA / f"{db}.duckdb"
        if p.exists():
            con.sql(f"attach '{p.as_posix()}' as {db} (read_only)")
        else:
            print(f"note: {p.name} not found, {db} is not attached")
    return con


def show(con, sql, limit, title=None):
    if title:
        print(f"\n=== {title} ===")
    rel = con.sql(sql)
    if rel is None:                              # a statement without a result, such as attach or set
        print("ok")
        return
    rel.show(max_rows=limit, max_width=250)


def list_tables(con):
    show(con, """
        select database_name as database, schema_name as schema, table_name as name, 'table' as type
        from duckdb_tables()
        union all
        select database_name, schema_name, view_name, 'view'
        from duckdb_views()
        where not internal
        order by database, schema, name""", 1000, "Tables and views")


def interactive(con, limit):
    print("Type a query and end it with ; (empty line + Ctrl+Z/Ctrl+D or 'exit' to stop)")
    buffer = []
    while True:
        try:
            line = input("sql> " if not buffer else "...> ")
        except EOFError:
            break
        if not buffer and line.strip().lower() in ("exit", "quit"):
            break
        buffer.append(line)
        if line.rstrip().endswith(";"):
            sql = "\n".join(buffer).rstrip().rstrip(";")
            buffer = []
            try:
                show(con, sql, limit)
            except duckdb.Error as e:
                print(f"error: {e}")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sql", nargs="?", help="the query to run")
    ap.add_argument("--file", help="run the SQL in this file")
    ap.add_argument("--list", action="store_true", help="list every table and view")
    ap.add_argument("--limit", type=int, default=40, help="rows to print (default 40)")
    ap.add_argument("--csv", help="write the result of the query to this CSV file instead of printing it")
    ap.add_argument("-i", "--interactive", action="store_true", help="type queries one after the other")
    args = ap.parse_args()

    con = connect()
    sql = Path(args.file).read_text(encoding="utf-8") if args.file else args.sql

    if args.list:
        list_tables(con)
    elif args.interactive:
        interactive(con, args.limit)
    elif sql and args.csv:
        con.sql(sql).write_csv(args.csv)
        print(f"written to {args.csv}")
    elif sql:
        show(con, sql, args.limit)
    else:
        list_tables(con)
        for title, example in EXAMPLES:
            try:
                show(con, example, args.limit, title)
            except duckdb.Error as e:
                print(f"\n=== {title} ===\nerror: {e}")


if __name__ == "__main__":
    main()
