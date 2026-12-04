# Hackathon Cairo: participant brief

## The situation

The Royal Works builds the pyramids of the Old Kingdom: one programme, several sites (Saqqara, Meidum, Dahshur,
Giza, Abu Rawash), a pyramid per pharaoh and pyramids for queens. In year 27 of Khufu, the Great Pyramid at Giza
and a queen's pyramid are under construction.

| Process | What happens | Recorded in |
| --- | --- | --- |
| Quarrying | Gangs cut blocks at Giza (core), Tura (fine casing limestone) and Aswan (granite) | `PYR.SDP.SMER` quarry tallies |
| Transport | Blocks go by sledge, or by boat on the Nile; inspectors log every trip | `PYR.SDP.SMER` boat trips |
| Construction | Blocks are delivered and placed course by course; chambers, temples, causeway and ramps are built | `PYR.SDP.SMER` block deliveries and locations |
| Workforce | Workers in crews, gangs, phyles and divisions; permanent craftsmen and conscripted farmers | `PYR.SDP.SWRK` |
| Provisioning | Rations of bread, beer and onions per ten-day week; skilled men get more | `PYR.SDP.SGRN` |
| Health and safety | Injuries treated by physicians; absences with a reason | `PYR.SDP.SGRN` |

The **Royal Works Ledger** (`PYR.ADP.DGIZ`) combines these into dimensions and facts for:

| Consumer | Questions | May see |
| --- | --- | --- |
| Vizier (programme management) | How far along is each pyramid, and where are we behind plan? | Everything |
| Gang overseers | How productive is my gang? Who was absent and why? | Own gang only |
| Granary | How many rations did we issue, and what does a block cost in bread? | All gangs, names masked |
| Physicians and safety | How many injuries per 1,000 worker-days, where, from what cause? | Names, causes and treatments masked |
| Architects | Is construction on schedule? Which chambers are there? | Secret chamber entrances masked |

Rules the data must respect:

- Workers' names, their father's name, their overseer and chamber entrances are masked for anyone without
  access.
- Overseers see only their own gang.
- A correction arrives as a new version of the same record (a delivery, a ration line, an injury) and must
  replace the earlier version, not add to it. A cancelled record must disappear from the figures.
- Workers move between divisions; their history is kept.
- Dates come in the Egyptian civil calendar: regnal year, three seasons (Akhet, Peret, Shemu) of four 30-day
  months, and five extra (epagomenal) days at the end of the year, written `Y27-AKHET-1-08` and `Y26-EPAG-3`.
- Every worker who ever worked on the site counts, including those who left or died.

## The repository

The products are in production, and the audits have graded them *Not Acceptable*. Your job is to find and fix
what the audits found. Everything builds and runs on your laptop; no Databricks connection is needed.

1. Follow `README.md` to set up and build. The first build is green: the problems show up as wrong numbers,
   missing controls and missing tests, not as errors.
2. Look at the results in `data/pyr_adp_dgiz.duckdb`. Start with `gold.fct_all_kpi_values` and
   `gold.fct_pyramid_progress`. Each source product has its own database in `data/` too.
3. Pick a track, fix, rebuild, and check that the numbers and controls are right.

Halfway through the day a new extract lands from the sources. Pull it, run the build again and see what changes.

### Seeing the data as someone else

Secured views (`<model>__secured`) show what a user may see. They are rebuilt when the model is built, for the
user in the environment variable `GIZA_USER` (default `W0002`, overseer in the *Friends of Khufu* gang).
`W0001` is the vizier's office and sees names unmasked.

```
$env:GIZA_USER = "W0001"               # PowerShell; export GIZA_USER=W0001 on macOS / Linux
cd PYR.ADP.DGIZ
dbt run --select int_masking+
```

### The platform package

`packages/umicore_utils_mock` stands in for `dbt-umi-utils`. It is platform code: use it, don't change it.
Its README explains what each macro does.

## Tracks

| Track | Theme | Look at |
| --- | --- | --- |
| S | Security: row-level security, masking, secrets | Who sees what, as which overseer |
| L | Loading: landing files, snapshots, incremental loads, corrections, deletions | Do the totals match the source? Does a second build change them? |
| Q | Quality: tests, contracts, unit tests | What would catch a wrong number before a consumer does? |
| D | Documentation: descriptions, sources, source-to-target mapping | Could a new consumer use the products without asking you? |
| C | Code: naming, SQL, layering, platform macros | Would you approve this in a pull request? |
| O | Onboarding: setup, dependencies, configuration | Can a newcomer get from clone to a green build with the README alone? |
