select
    silver.nb as nb_silver,
    gold.nb   as nb_gold
from (select count(*) as nb from {{ ref('yellow_trips') }}) as silver
cross join (select count(*) as nb from {{ ref('fct_trips') }}) as gold
where silver.nb != gold.nb