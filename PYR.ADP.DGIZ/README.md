# PYR.ADP.DGIZ

Analytical data product for the Giza works: block deliveries, injuries, absences and rations, with the
dimensions workers, locations, divisions and days.

## How to run

```
dbt deps
dbt seed
dbt build
```

The SDP databases must be built first (see the root README).

## Models

- `dim_*`: dimensions
- `fct_*`: facts
- `hlp_*`: helpers
