"""Restores the modification times of the landing zone files as they are on the storage account.

Git does not keep file times, and the landing macros rank files on them. The times come from
landing_file_times.json (exported from the storage account). Files that are not listed keep their time.
"""
import json
import os
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
times = json.loads((Path(__file__).parent / "landing_file_times.json").read_text())
n = 0
for rel, iso in times.items():
    p = ROOT / rel
    if p.exists():
        t = datetime.fromisoformat(iso).timestamp()
        os.utime(p, (t, t))
        n += 1
print(f"landing file times restored: {n} of {len(times)}")
