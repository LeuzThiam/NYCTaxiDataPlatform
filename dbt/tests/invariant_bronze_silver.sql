select
    bronze.nb as nb_bronze,
    silver.nb as nb_silver
from (select count(*) as nb from {{ source('bronze', 'yellow_trips') }}) as bronze
cross join (
    select
        (select count(*) from {{ ref('yellow_trips') }})
      + (select count(*) from {{ ref('yellow_trips_rejects') }}) as nb
) as silver
where bronze.nb != silver.nb