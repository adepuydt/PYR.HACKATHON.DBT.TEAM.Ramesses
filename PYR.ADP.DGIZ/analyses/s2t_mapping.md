# Source to target (version 0.3, 14/02/2026)

| Target | Column | Source | Column |
| --- | --- | --- | --- |
| dim_worker | worker_id | SWRK PerPerson | personIdExternal |
| dim_worker | worker_name | SWRK PerPerson | firstName |
| dim_worker | gang | SWRK FODivision | cust_gangName |
| dim_location | pyramid | SMER SysLocationEntity | Name |
| fct_delivery | blocks | SMER BlockDelivery | BlockCount |
| fct_delivery | delivery_date | SMER BlockDelivery | DeliveredOn |
| fct_injury | ltir | SGRN Injury register | Days Lost |
